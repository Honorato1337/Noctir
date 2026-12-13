@tool
extends Node2D

const OrganicArena = preload("res://scripts/world/organic_arena.gd")
const DualGrid = preload("res://scripts/world/dual_grid_layer.gd")

const SOLID_DECOR_CELLS: Array[Vector2i] = [
	Vector2i(3, 0), # cogumelo gigante
	Vector2i(1, 1), # tubo de vapor
	Vector2i(2, 1), # obelisco
	Vector2i(3, 1), # pilar quebrado
	Vector2i(4, 1), # poste de lanterna
	Vector2i(0, 2), # caixa de suprimentos
	Vector2i(3, 2), # cristal alto
	Vector2i(0, 3), # braseiro
	Vector2i(1, 3), # baliza
	Vector2i(3, 3), # terminal
]

const SOLID_MANUAL_PROPS := {
	"lata(1).png": {"size": Vector2(18.0, 16.0), "offset": Vector2(0.0, 5.0)},
	"latavazando.png": {"size": Vector2(18.0, 16.0), "offset": Vector2(0.0, 5.0)},
	"Lapide1.png": {"size": Vector2(10.0, 8.0), "offset": Vector2(0.0, 3.0)},
	"Lapide2.png": {"size": Vector2(10.0, 8.0), "offset": Vector2(0.0, 3.0)},
	"lapidecruz.png": {"size": Vector2(10.0, 8.0), "offset": Vector2(0.0, 4.0)},
}

@export var layout_name := "MARTE / COLONIA FERRUGEM"
@export_range(0, 4) var sector_index := 0
@export var organic_perimeter := true
var navigation := AStarGrid2D.new()
var boss_navigation := AStarGrid2D.new()
var organic_shape: Dictionary = {}
var decor_obstacles: Array[Rect2] = []

@onready var painted_floor := get_node_or_null("TilesDualGrid") as DualGrid

func uses_painted_floor() -> bool:
	return is_instance_valid(painted_floor) and painted_floor.has_floor_collision()

func navigation_cell_size() -> int:
	return 32

func arena_bounds() -> Rect2:
	var bounds: Rect2 = $Floor.get_global_rect()
	if not uses_painted_floor():
		return bounds
	var cells := painted_floor.get_used_rect()
	if not cells.has_area():
		return bounds
	var margin := Vector2(painted_floor.tile_set.tile_size) * 0.5
	var first := painted_floor.to_global(painted_floor.map_to_local(cells.position) - margin)
	var last := painted_floor.to_global(painted_floor.map_to_local(cells.end - Vector2i.ONE) + margin)
	# Expand in whole navigation cells, preserving the existing grid alignment.
	var step := float(navigation_cell_size())
	var start := bounds.position + ((first - bounds.position) / step).floor() * step
	var end := bounds.end + ((last - bounds.end) / step).ceil() * step
	return bounds.expand(start).expand(end)

# Geometry is authored in arena.tscn and shared by visuals and collision.
func apply_to(game: Node2D) -> void:
	game.arena = arena_bounds()
	organic_shape = OrganicArena.build_shape(self, $Floor.get_global_rect()) if organic_perimeter else {}
	game.obstacles.clear()
	decor_obstacles.clear()
	for cover in $Obstacles.get_children():
		game.obstacles.append(cover.get_global_rect())
		cover.color = Color.TRANSPARENT
		cover.queue_redraw()
	var primary_obstacles: Array[Rect2] = game.obstacles.duplicate()
	var destructible_specs: Array[Dictionary] = []
	var decor := get_node_or_null("TilesDecoracao") as TileMapLayer
	var prev_dest := get_node_or_null("Destructibles")
	if is_instance_valid(prev_dest):
		if prev_dest.has_method("restore_erased"):
			prev_dest.restore_erased()
		remove_child(prev_dest)
		prev_dest.queue_free()
	var guard_points: Array[Vector2] = []
	for m_name: String in ["PlayerSpawn", "Portal", "BossSpawn"]:
		var m_node := get_node_or_null(m_name) as Node2D
		if is_instance_valid(m_node):
			guard_points.append(m_node.global_position)
	for g_name: String in ["SpawnGates", "Hazards"]:
		var g_node := get_node_or_null(g_name)
		if is_instance_valid(g_node):
			var margin := 104.0 if sector_index >= 3 else 64.0
			for ch in g_node.get_children():
				if ch is Node2D:
					var g_pos: Vector2 = ch.global_position
					guard_points.append(g_pos)
					if g_name == "SpawnGates" and organic_perimeter and not organic_shape.is_empty():
						guard_points.append(OrganicArena.clamp_inside(organic_shape, g_pos, margin))
	if is_instance_valid(decor):
		for cell: Vector2i in decor.get_used_cells():
			# Only the shared props atlas defines solid cells. Mars decals reuse its coordinates.
			if decor.get_cell_source_id(cell) != 1 or decor.get_cell_atlas_coords(cell) not in SOLID_DECOR_CELLS:
				continue
			var center := decor.to_global(decor.map_to_local(cell))
			var rect := Rect2(center - Vector2(11, 11), Vector2(22, 22))
			var safe := true
			for pt: Vector2 in guard_points:
				if center.distance_to(pt) < 84.0:
					safe = false
					break
			if safe:
				for obs: Rect2 in primary_obstacles:
					if obs.grow(16.0).intersects(rect):
						safe = false
						break
			if safe:
				decor_obstacles.append(rect)
				destructible_specs.append({"cell": cell, "atlas": decor.get_cell_atlas_coords(cell), "pos": center, "rect": rect})
	var props_node := get_node_or_null("PropsManuais")
	if is_instance_valid(props_node):
		for child in props_node.get_children():
			if not (child is Sprite2D):
				continue
			var sp := child as Sprite2D
			if not sp.visible or sp.texture == null:
				continue
			var fname := sp.texture.resource_path.get_file()
			if not SOLID_MANUAL_PROPS.has(fname):
				continue
			var spec: Dictionary = SOLID_MANUAL_PROPS[fname]
			var sc := sp.global_scale.abs()
			var box_size := Vector2(spec.size.x * sc.x, spec.size.y * sc.y)
			var center := sp.global_position + Vector2(spec.offset.x * sc.x, spec.offset.y * sc.y)
			var rect := Rect2(center - box_size * 0.5, box_size)
			var safe := true
			for pt: Vector2 in guard_points:
				if center.distance_to(pt) < 84.0:
					safe = false
					break
			if safe:
				decor_obstacles.append(rect)
	game.hazards.clear()
	if game.planet().kind == game.Planets.NEPTUNE.kind:
		for marker in $Hazards.get_children():
			game.hazards.append(marker.global_position)
	var portal_pos: Vector2 = $Portal.global_position.clamp(game.arena.position + Vector2.ONE*112, game.arena.end - Vector2.ONE*112)
	game.portal = OrganicArena.clamp_inside(organic_shape, portal_pos, 48.0) if organic_perimeter else portal_pos
	game.player.teleport_to($PlayerSpawn.global_position)
	var dual := get_node_or_null("TilesDualGrid") as TileMapLayer
	var has_dual := organic_perimeter and (uses_painted_floor() or (is_instance_valid(dual) and not dual.get_used_cells().is_empty()))
	$Floor.color = Color("0b0d17") if has_dual else game.planet().floor
	$Border.visible = false
	$FloorDetails.queue_redraw()
	$Border.default_color = Color(game.planet().accent, 0.6)
	var rect: Rect2 = $Floor.get_rect()
	$Border.points = PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y), rect.position])
	build_navigation(game, navigation, 16)
	build_navigation(game, boss_navigation, 90 if sector_index >= 3 else 46)
	if perimeter_blocked(game.player.position, 16.0):
		game.player.teleport_to(navigation.get_point_position(nearest_open(game.player.position, navigation)))
	if perimeter_blocked(game.portal, 16.0):
		game.portal = navigation.get_point_position(nearest_open(game.portal, navigation))
	var old_light := get_node_or_null("ArenaLighting")
	if is_instance_valid(old_light):
		old_light.queue_free()
	var lighting := preload("res://scripts/world/arena_lighting.gd").new()
	lighting.name = "ArenaLighting"
	add_child(lighting)
	lighting.setup(game, self, sector_index)
	if not destructible_specs.is_empty():
		var dest := preload("res://scripts/world/arena_destructibles.gd").new()
		dest.name = "Destructibles"
		add_child(dest)
		dest.setup(game, self, decor, destructible_specs)

func damage_prop_at(point: Vector2, radius: float, amount: float, hostile: bool = false) -> bool:
	var dest := get_node_or_null("Destructibles")
	return is_instance_valid(dest) and dest.damage_at(point, radius, amount, hostile)

func damage_props_in_arc(origin: Vector2, direction: Vector2, max_range: float, amount: float) -> int:
	var dest := get_node_or_null("Destructibles")
	return dest.damage_in_arc(origin, direction, max_range, amount) if is_instance_valid(dest) else 0

func damage_props_in_radius(origin: Vector2, radius: float, amount: float) -> int:
	var dest := get_node_or_null("Destructibles")
	return dest.damage_in_radius(origin, radius, amount) if is_instance_valid(dest) else 0

func damage_props_along_segment(from_pos: Vector2, to_pos: Vector2, radius: float, amount: float, hostile: bool = false) -> int:
	var dest := get_node_or_null("Destructibles")
	return dest.damage_along_segment(from_pos, to_pos, radius, amount, hostile) if is_instance_valid(dest) else 0

func perimeter_blocked(point: Vector2, radius: float) -> bool:
	if not organic_perimeter:
		return false
	if uses_painted_floor():
		return painted_floor.floor_blocked(point, radius)
	return not organic_shape.is_empty() and not OrganicArena.contains_circle(organic_shape, point, radius)

func spawn_gates() -> Array[Vector2]:
	var result: Array[Vector2] = []
	var origin_node := get_node_or_null("PlayerSpawn") as Node2D
	var origin: Vector2 = origin_node.global_position if is_instance_valid(origin_node) else ($Floor.get_global_rect().get_center())
	var margin := 104.0 if sector_index >= 3 else 64.0
	for marker in $SpawnGates.get_children():
		var pos: Vector2 = marker.global_position
		if organic_perimeter and not organic_shape.is_empty():
			pos = OrganicArena.clamp_inside(organic_shape, pos, margin)
			if boss_navigation.region.size != Vector2i.ZERO:
				for _step in 14:
					var obs_hit := false
					for d_obs: Rect2 in decor_obstacles:
						if d_obs.grow(18.0).has_point(pos):
							obs_hit = true
							break
					if not obs_hit:
						for cover in $Obstacles.get_children():
							if cover is Control and (cover as Control).get_global_rect().grow(20.0).has_point(pos):
								obs_hit = true
								break
					if not obs_hit and not perimeter_blocked(pos, 16.0) and not route(origin, pos, 46.0).is_empty() and not route(origin, pos, 14.0).is_empty():
						break
					pos = pos.move_toward(origin, 48.0)
		result.append(pos)
	return result

func build_navigation(game: Node2D, grid: AStarGrid2D, clearance: float) -> void:
	grid.region = Rect2i(0, 0, int(game.arena.size.x / 32), int(game.arena.size.y / 32))
	grid.cell_size = Vector2(32, 32)
	grid.offset = game.arena.position + Vector2(16, 16)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for x in grid.region.size.x:
		for y in grid.region.size.y:
			var cell := Vector2i(x, y)
			var point := grid.get_point_position(cell)
			var solid: bool = not game.arena.grow(-clearance).has_point(point) or perimeter_blocked(point, clearance)
			for obstacle in game.obstacles:
				if obstacle.grow(clearance + 8).has_point(point):
					solid = true
			for d_obs: Rect2 in decor_obstacles:
				var d_pad := clearance * 0.5 if clearance >= 46 else clearance + 4
				if d_obs.grow(d_pad).has_point(point):
					solid = true
			grid.set_point_solid(cell, solid)

func nearest_open(point: Vector2, grid: AStarGrid2D) -> Vector2i:
	var cell := Vector2i(((point - grid.offset) / grid.cell_size).round())
	cell = cell.clamp(grid.region.position, grid.region.end - Vector2i.ONE)
	if not grid.is_point_solid(cell):
		return cell
	var nearest := cell
	var nearest_distance := INF
	for x in grid.region.size.x:
		for y in grid.region.size.y:
			var candidate := Vector2i(x, y)
			var distance := grid.get_point_position(candidate).distance_squared_to(point)
			if distance < nearest_distance and not grid.is_point_solid(candidate):
				nearest = candidate
				nearest_distance = distance
	return nearest

func route(origin: Vector2, target: Vector2, radius: float = 14.0) -> PackedVector2Array:
	var grid := boss_navigation if radius > 20 else navigation
	return grid.get_point_path(nearest_open(origin, grid), nearest_open(target, grid))
