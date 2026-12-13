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
# Faded, walkable scrap on the painted floor. Solid wrecks live in MarsColony.
const MESA_RELICS := [
	Vector3i(1216, 5956, 2), Vector3i(1288, 5988, 5), Vector3i(1368, 5980, 0),
	Vector3i(1124, 4252, 3), Vector3i(1160, 4320, 6),
	Vector3i(1856, 3752, 1), Vector3i(1784, 3720, 4),
	Vector3i(1160, 2648, 7), Vector3i(1136, 2728, 2),
	Vector3i(2008, 872, 5), Vector3i(1920, 832, 0),
]
var tile: Texture2D
var colony: Node2D
# One seam per row. The map painter and the expedition use the same positions.
var ore_positions: Array[Vector2] = [
	# West wall
	Vector2(1220, 5520), Vector2(1308, 5584), Vector2(1180, 5596),
	Vector2(1296, 5300), Vector2(1292, 5204), Vector2(1388, 5296), Vector2(1296, 5396),
	Vector2(1184, 5000), Vector2(1164, 5084), Vector2(1092, 4980),
	Vector2(1284, 4428), Vector2(1376, 4412), Vector2(1316, 4516), Vector2(1200, 4468),
	Vector2(1220, 3832), Vector2(1136, 3864), Vector2(1180, 3748),
	Vector2(1316, 3564), Vector2(1356, 3472), Vector2(1416, 3588), Vector2(1296, 3656),
	Vector2(1192, 3312), Vector2(1292, 3304), Vector2(1208, 3396),
	Vector2(1204, 2928), Vector2(1116, 2884), Vector2(1240, 2840), Vector2(1300, 2964),
	Vector2(1324, 2656), Vector2(1428, 2644), Vector2(1344, 2760),
	Vector2(1176, 2420), Vector2(1212, 2500), Vector2(1100, 2460), Vector2(1132, 2328),
	Vector2(1256, 2120), Vector2(1220, 2216), Vector2(1160, 2084),
	Vector2(1168, 1564), Vector2(1204, 1652), Vector2(1088, 1596), Vector2(1136, 1484),
	Vector2(1360, 1280), Vector2(1420, 1208), Vector2(1432, 1348),
	# East wall
	Vector2(1896, 5840), Vector2(1864, 5756), Vector2(1984, 5792), Vector2(1948, 5932),
	Vector2(1840, 5400), Vector2(1816, 5296), Vector2(1928, 5372), Vector2(1872, 5476),
	Vector2(1920, 4612), Vector2(1992, 4552), Vector2(1988, 4676),
	Vector2(1844, 4352), Vector2(1884, 4448), Vector2(1768, 4388), Vector2(1784, 4272),
	Vector2(1968, 4128), Vector2(1956, 4232), Vector2(1864, 4124),
	Vector2(1912, 3424), Vector2(1916, 3320), Vector2(2020, 3420), Vector2(1908, 3512),
	Vector2(1824, 3100), Vector2(1884, 3160), Vector2(1768, 3176),
	Vector2(1972, 2632), Vector2(1868, 2664), Vector2(1944, 2528), Vector2(2040, 2580),
	Vector2(1808, 2456), Vector2(1776, 2376), Vector2(1904, 2408), Vector2(1832, 2540),
	Vector2(1872, 2060), Vector2(1948, 2120), Vector2(1820, 2132),
	Vector2(1972, 1632), Vector2(2048, 1564), Vector2(2032, 1696), Vector2(1908, 1700),
	Vector2(1888, 1308), Vector2(1816, 1352), Vector2(1840, 1224),
	# Shelter
	Vector2(408, 4564), Vector2(488, 4620), Vector2(360, 4632), Vector2(336, 4512),
	Vector2(724, 4732), Vector2(740, 4648), Vector2(820, 4744),
	Vector2(952, 4416), Vector2(1020, 4472), Vector2(900, 4488), Vector2(856, 4380),
	# Mine
	Vector2(2324, 3048), Vector2(2236, 3072), Vector2(2292, 2952),
	Vector2(2512, 3004), Vector2(2608, 3052), Vector2(2480, 3100), Vector2(2432, 2972),
	Vector2(2724, 3120), Vector2(2808, 3112), Vector2(2728, 3220),
	Vector2(2072, 2960), Vector2(2096, 3048), Vector2(1976, 2992), Vector2(2020, 2872),
	# Antenna
	Vector2(420, 1736), Vector2(488, 1812), Vector2(356, 1820),
	Vector2(772, 1992), Vector2(792, 1900), Vector2(864, 2016),
]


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

	# Keep floor clutter light and gentle (~60% less noise than the old canyon).
	for y in range(256, 6144, 160):
		for x in range(160, 3040, 160):
			var point := Vector2(x + posmod(x * 7 + y * 3, 91), y + posmod(x * 3 + y, 77))
			if contains(point) and posmod(x + y, 7) == 0:
				rubble.append(point.snapped(Vector2(4, 4)))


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


# Use the painted floor when it exists. The procedural outline still serves the map generator.
func terrain_blocked(point: Vector2, radius: float) -> bool:
	if uses_painted_floor():
		return painted_floor.floor_blocked(point, radius)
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
	for relic in MESA_RELICS:
		var prop = preload("res://scripts/expedition/canyon_remnant.gd").new()
		prop.position = Vector2(relic.x, relic.y)
		prop.kind = relic.z
		relic_parent.add_child(prop)


func navigation_cell_size() -> int:
	return 64


func apply_to(game: Node2D) -> void:
	super.apply_to(game)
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
	if has_dual or uses_painted_floor():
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
