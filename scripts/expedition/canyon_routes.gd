@tool
extends "res://scripts/world/arena_layout.gd"

const Terrain = preload("res://scripts/world/planet_terrain.gd")
const Colony = preload("res://scripts/expedition/mars_colony.gd")
const DrawChunk = preload("res://scripts/expedition/canyon_draw_chunk.gd")

# Linear South->North Vampire-Survivors corridor with 3 short dungeon branches.
var PATHS: Array = []
const ROOMS = [
	Rect2(1050, 5500, 1100, 760), # Landing pad (South)
	Rect2(980, 90, 1240, 860),    # Boss extraction arena (North)
	Rect2(310, 4320, 620, 560),   # Dungeon 1 forecourt (SW)
	Rect2(2270, 2920, 620, 560),  # Dungeon 2 forecourt (Mid-E)
	Rect2(310, 1570, 620, 560),   # Dungeon 3 forecourt (NW)
]

var areas: Array[PackedVector2Array] = []
var area_bounds: Array[Rect2] = []
var strata_shelves: Array[Dictionary] = []
const AREA_CELL_SIZE := 512.0
var area_cells: Dictionary = {}
const COLLISION_CELL_SIZE := 32.0
var boundary_cells: Dictionary = {}
var interior_cells: Dictionary = {}
var edges: Array[Vector2] = []
var rubble: Array[Vector2] = []
var mesa_relics: Array[Dictionary] = []
var tile: Texture2D
var colony: Node2D
var ore_positions: Array[Vector2] = []


func curved(points: Array) -> Array:
	var result: Array = []
	for segment in range(0, points.size() - 1, 3):
		var a: Vector2 = points[segment]
		var b: Vector2 = points[segment + 1]
		var c: Vector2 = points[segment + 2]
		var d: Vector2 = points[segment + 3]
		var samples := maxi(10, ceili((a.distance_to(b) + b.distance_to(c) + c.distance_to(d)) / 56))
		for step in samples:
			var t := float(step) / samples
			result.append(a.bezier_interpolate(b, c, d, t).snapped(Vector2(4, 4)))
	result.append(points.back())
	return result


func add_area(polygon: PackedVector2Array) -> void:
	interior_cells.clear()
	areas.append(polygon)
	var bounds := Rect2(polygon[0], Vector2.ZERO)
	for point in polygon:
		bounds = bounds.expand(point)
	area_bounds.append(bounds)
	var first := Vector2i((bounds.position / AREA_CELL_SIZE).floor())
	var last := Vector2i((bounds.end / AREA_CELL_SIZE).floor())
	for x in range(first.x, last.x + 1):
		for y in range(first.y, last.y + 1):
			var key := Vector2i(x, y)
			if not area_cells.has(key):
				area_cells[key] = []
			area_cells[key].append(areas.size() - 1)
	for index in polygon.size():
		var edge_bounds := Rect2(polygon[index], Vector2.ZERO).expand(polygon[(index + 1) % polygon.size()]).grow(0.01)
		var edge_first := Vector2i((edge_bounds.position / COLLISION_CELL_SIZE).floor())
		var edge_last := Vector2i((edge_bounds.end / COLLISION_CELL_SIZE).floor())
		for x in range(edge_first.x, edge_last.x + 1):
			for y in range(edge_first.y, edge_last.y + 1):
				boundary_cells[Vector2i(x, y)] = true


func _init() -> void:
	PATHS = [
		# Main straight-ish South -> North highway (wide 1040px lane)
		curved([
			Vector2(1600, 5950), Vector2(1600, 5200), Vector2(1620, 4400), Vector2(1600, 3600),
			Vector2(1580, 2700), Vector2(1600, 1800), Vector2(1600, 520),
		]),
		# Short branch 1 (SW Left -> HAB-03 Subsolo)
		[Vector2(1320, 4600), Vector2(620, 4600)],
		# Short branch 2 (Mid-E Right -> Mina Secundária)
		[Vector2(1880, 3200), Vector2(2580, 3200)],
		# Short branch 3 (NW Left -> Laboratório do Sinal)
		[Vector2(1320, 1850), Vector2(620, 1850)],
	]
	var widths := [520.0, 240.0, 240.0, 240.0]
	for index in PATHS.size():
		for polygon in Geometry2D.offset_polyline(PackedVector2Array(PATHS[index]), widths[index], Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND):
			add_area(polygon)
	for room: Rect2 in ROOMS:
		var polygon := PackedVector2Array()
		for index in 48:
			var angle := index * TAU / 48
			var variation := 1.0 + 0.02 * sin(index * 1.5 + room.position.x)
			polygon.append((room.get_center() + Vector2(cos(angle), sin(angle)) * room.size * 0.5 * variation).snapped(Vector2(4, 4)))
		add_area(polygon)

	# Precompute soft outer terrain shelves once (never inside _draw()).
	for spec in [{"distance": 420.0, "color": Color("2b1829")}, {"distance": 180.0, "color": Color("3d1e2e")}]:
		var polys: Array[PackedVector2Array] = []
		for polygon in areas:
			for shelf in Geometry2D.offset_polygon(polygon, spec.distance, Geometry2D.JOIN_ROUND):
				polys.append(shelf)
		strata_shelves.append({"color": spec.color, "polygons": polys})

	for polygon in areas:
		for index in polygon.size():
			var a := polygon[index]
			var b := polygon[(index + 1) % polygon.size()]
			var count := maxi(1, ceili(a.distance_to(b) / 24))
			for step in count:
				var first := a.lerp(b, float(step) / count)
				var last := a.lerp(b, float(step + 1) / count)
				var normal := (last - first).normalized().orthogonal()
				var midpoint := (first + last) * 0.5
				if contains(midpoint + normal * 6) != contains(midpoint - normal * 6):
					edges.append(first.snapped(Vector2(2, 2)))
					edges.append(last.snapped(Vector2(2, 2)))

	build_mesa_relics()

	# Keep floor clutter light and gentle (~60% less noise than the old canyon).
	for y in range(256, 6144, 160):
		for x in range(160, 3040, 160):
			var point := Vector2(x + posmod(x * 7 + y * 3, 91), y + posmod(x * 3 + y, 77))
			if contains(point) and posmod(x + y, 7) == 0:
				rubble.append(point.snapped(Vector2(4, 4)))

	# Distribute ore deposits along the corridor shoulders and near dungeon forecourts.
	for index in range(0, edges.size(), 10):
		var midpoint := (edges[index] + edges[index + 1]) * 0.5
		var normal := (edges[index + 1] - edges[index]).normalized().orthogonal()
		for side in [-1, 1]:
			var point: Vector2 = (midpoint + normal * 96 * side).snapped(Vector2(4, 4))
			if point.y > 1060 and point.y < 5720 and not terrain_blocked(point, 28):
				var crowded := false
				for existing in ore_positions:
					if existing.distance_to(point) < 95:
						crowded = true
						break
				if not crowded:
					ore_positions.append(point)

	for center in [Vector2(620, 4600), Vector2(2580, 3200), Vector2(620, 1850)]:
		for index in 8:
			var point: Vector2 = (center + Vector2.from_angle(index * TAU / 8) * Vector2(140, 130)).snapped(Vector2(4, 4))
			if not terrain_blocked(point, 28):
				ore_positions.append(point)


func contains(point: Vector2) -> bool:
	var key := Vector2i((point / COLLISION_CELL_SIZE).floor())
	if boundary_cells.has(key):
		return contains_exact(point)
	if not interior_cells.has(key):
		interior_cells[key] = contains_exact((Vector2(key) + Vector2.ONE * 0.5) * COLLISION_CELL_SIZE)
	return interior_cells[key]


func contains_exact(point: Vector2) -> bool:
	for index: int in area_cells.get(Vector2i((point / AREA_CELL_SIZE).floor()), []):
		if area_bounds[index].has_point(point) and Geometry2D.is_point_in_polygon(point, areas[index]):
			return true
	return false


func build_mesa_relics() -> void:
	# Popula a parte de fora do mapa com silos, galpões, refinarias, rochas e destroços (estilo print).
	var spacing := maxi(2, edges.size() / 160)
	for edge_index in range(0, edges.size(), spacing):
		var first: Vector2 = edges[edge_index]
		var last: Vector2 = edges[edge_index + 1]
		var tangent := (last - first).normalized()
		if tangent.is_zero_approx():
			continue
		var normal := tangent.orthogonal()
		var midpoint := (first + last) * 0.5
		var outward := normal if not contains(midpoint + normal * 12) else -normal
		var building := mesa_relics.size() % 3 != 2
		var offset_dist := 148.0 if building else 108.0
		var at := (midpoint + outward * offset_dist).snapped(Vector2(4, 4))
		if not Rect2(-120, -120, 3440, 6640).has_point(at) or contains(at):
			continue
		var min_gap := 240.0 if building else 150.0
		var crowded := false
		for relic in mesa_relics:
			if relic.position.distance_squared_to(at) < min_gap * min_gap:
				crowded = true
				break
		if crowded:
			continue
		mesa_relics.append({
			"position": at,
			"kind": posmod(mesa_relics.size(), 4 if building else 8),
			"angle": 0.0,
			"is_building": building,
			"scale": 1.15 if building else 1.0,
		})
		if mesa_relics.size() >= 34:
			return


func terrain_blocked(point: Vector2, radius: float) -> bool:
	if not contains(point):
		return true
	if radius >= 0 and radius <= 24 and clear_interior_box(point, radius):
		return false
	for index in 8:
		if not contains(point + Vector2.from_angle(index * TAU / 8) * radius):
			return true
	return false


func clear_interior_box(point: Vector2, radius: float) -> bool:
	var first := Vector2i(((point - Vector2.ONE * radius) / COLLISION_CELL_SIZE).floor())
	var last := Vector2i(((point + Vector2.ONE * radius) / COLLISION_CELL_SIZE).floor())
	for x in range(first.x, last.x + 1):
		for y in range(first.y, last.y + 1):
			var key := Vector2i(x, y)
			if boundary_cells.has(key):
				return false
			if not interior_cells.has(key):
				interior_cells[key] = contains_exact((Vector2(key) + Vector2.ONE * 0.5) * COLLISION_CELL_SIZE)
			if not interior_cells[key]:
				return false
	return true


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var mars_sheet: Texture2D = Terrain.TILESETS[0]
	if mars_sheet != null:
		tile = ImageTexture.create_from_image(mars_sheet.get_image().get_region(Rect2i(Terrain.BASE_TILE)))
	$Floor.hide()
	build_draw_chunks()
	colony = Colony.new()
	add_child(colony)
	for rect: Rect2 in colony.solid_rects():
		var core := ColorRect.new()
		core.position = rect.position
		core.size = rect.size
		core.mouse_filter = Control.MOUSE_FILTER_IGNORE
		core.color = Color.TRANSPARENT
		$Obstacles.add_child(core)
	queue_redraw()


func build_draw_chunks() -> void:
	var dual := get_node_or_null("TilesDualGrid") as TileMapLayer
	var has_dual := is_instance_valid(dual) and not dual.get_used_cells().is_empty()
	var walls := {}
	if not has_dual:
		var wall_parent := Node2D.new()
		wall_parent.name = "WallChunks"
		add_child(wall_parent)
		for index in range(0, edges.size(), 2):
			var key := Vector2i((((edges[index] + edges[index + 1]) * 0.5) / 512).floor())
			if not walls.has(key):
				var chunk := DrawChunk.new()
				chunk.position = Vector2(key) * 512
				wall_parent.add_child(chunk)
				walls[key] = chunk
			walls[key].segments.append(edges[index] - walls[key].position)
			walls[key].segments.append(edges[index + 1] - walls[key].position)
	var debris_parent := Node2D.new()
	debris_parent.name = "RubbleChunks"
	add_child(debris_parent)
	var batches := {}
	for index in rubble.size():
		var key := Vector2i((rubble[index] / 512).floor())
		if not batches.has(key):
			var chunk := DrawChunk.new()
			chunk.position = Vector2(key) * 512
			debris_parent.add_child(chunk)
			batches[key] = chunk
		batches[key].debris.append({"pos": rubble[index] - batches[key].position, "index": index})
	for chunk in walls.values() + batches.values():
		chunk.finalize()
	var relic_parent := Node2D.new()
	relic_parent.name = "MesaRemains"
	relic_parent.modulate = Color(0.64, 0.52, 0.62, 0.88)
	add_child(relic_parent)
	for relic in mesa_relics:
		var prop = preload("res://scripts/expedition/canyon_remnant.gd").new()
		prop.position = relic.position
		prop.rotation = float(relic.get("angle", 0.0))
		prop.kind = int(relic.kind)
		prop.is_building = bool(relic.get("is_building", false))
		prop.visual_scale = float(relic.get("scale", 1.0))
		relic_parent.add_child(prop)


func apply_to(game: Node2D) -> void:
	super.apply_to(game)
	colony.font = game.font
	colony.queue_redraw()
	$Floor.hide()


func build_navigation(game: Node2D, grid: AStarGrid2D, clearance: float) -> void:
	grid.region = Rect2i(0, 0, int(game.arena.size.x / 64), int(game.arena.size.y / 64))
	grid.cell_size = Vector2(64, 64)
	grid.offset = game.arena.position + Vector2(32, 32)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for x in grid.region.size.x:
		for y in grid.region.size.y:
			var cell := Vector2i(x, y)
			var point := grid.get_point_position(cell)
			var solid := terrain_blocked(point, clearance + 12)
			for obstacle in game.obstacles:
				if obstacle.grow(clearance + 12).has_point(point):
					solid = true
			for d_obs: Rect2 in decor_obstacles:
				if d_obs.grow(clearance + 12).has_point(point):
					solid = true
			grid.set_point_solid(cell, solid)


func nearest_open(point: Vector2, grid: AStarGrid2D) -> Vector2i:
	var cell := Vector2i(((point - grid.offset) / grid.cell_size).round()).clamp(grid.region.position, grid.region.end - Vector2i.ONE)
	for distance in 10:
		for x in range(-distance, distance + 1):
			for y in range(-distance, distance + 1):
				var candidate := cell + Vector2i(x, y)
				if grid.region.has_point(candidate) and not grid.is_point_solid(candidate):
					return candidate
	return super.nearest_open(point, grid)


func _draw() -> void:
	var dual := get_node_or_null("TilesDualGrid") as TileMapLayer
	var has_dual := is_instance_valid(dual) and not dual.get_used_cells().is_empty()
	var abyss := Color("130d18")
	draw_rect(Rect2(-1200, -1200, 5600, 8800), abyss)
	# Faixas geologicas e pedregulhos no abismo no mesmo estilo de Marte Classico (arena_decor.gd)
	for band_y in range(-600, 7000, 260):
		draw_rect(Rect2(-800, band_y, 4800, 14), Color(0.28, 0.10, 0.08, 0.22))
	var pebble := abyss.lightened(0.08)
	for gy in range(-4, 104):
		for gx in range(-4, 54):
			if ((gx * 73856093) ^ (gy * 19349663) ^ 42191) & 15 == 0:
				var px := float(gx) * 64.0 + float((gx * 13 + gy * 7) % 24)
				var py := float(gy) * 64.0 + float((gx * 5 + gy * 19) % 24)
				draw_rect(Rect2(px, py, 16, 8), pebble)
	if has_dual:
		# Sombra de penhasco 2.5D sutil atras do piso Dual-Grid
		draw_set_transform(Vector2(0, 14))
		for polygon in areas:
			draw_colored_polygon(polygon, Color("09050f"))
		draw_set_transform(Vector2.ZERO)
		return
	for layer: Dictionary in strata_shelves:
		for shelf: PackedVector2Array in layer.polygons:
			draw_colored_polygon(shelf, layer.color)
	for polygon in areas:
		draw_colored_polygon(polygon, Color("3b1e29"))
		if tile != null:
			var uv := PackedVector2Array()
			for point in polygon:
				uv.append(point / 64.0)
			draw_polygon(polygon, PackedColorArray([Color(0.32, 0.21, 0.25, 0.40)]), uv, tile)
