extends SceneTree

const OrganicArena = preload("res://scripts/world/organic_arena.gd")

const SCENE_TILESETS := {
	"res://scenes/world/arena.tscn": "mars",
	"res://scenes/world/mars_hangars.tscn": "mars",
	"res://scenes/world/mars_quarry.tscn": "mars",
	"res://scenes/world/mars_reactor.tscn": "mars",
	"res://scenes/world/mars_experimental.tscn": "mars",
	"res://scenes/world/jupiter_docks.tscn": "jupiter",
	"res://scenes/world/jupiter_eye.tscn": "jupiter",
	"res://scenes/world/jupiter_heart.tscn": "jupiter",
	"res://scenes/world/jupiter_relays.tscn": "jupiter",
	"res://scenes/world/neptune_frostfields.tscn": "neptune",
	"res://scenes/world/neptune_outpost.tscn": "neptune",
	"res://scenes/world/neptune_storm_core.tscn": "neptune",
	"res://scenes/world/neptune_windways.tscn": "neptune",
	"res://scenes/world/endless_arena.tscn": "neptune",
	"res://scenes/world/pluto_survival.tscn": "neptune",
	"res://scenes/world/alien_throne.tscn": "nexo",
}

const ARENA_SPECS := {
	"res://scenes/world/arena.tscn": {"size": Vector2(1920, 1152), "pattern": "plaza", "props": [Vector2i(0, 2), Vector2i(0, 3), Vector2i(4, 3), Vector2i(3, 1), Vector2i(2, 3), Vector2i(0, 1)], "target_props": 42},
	"res://scenes/world/mars_hangars.tscn": {"size": Vector2(2048, 1152), "pattern": "hangar_lanes", "props": [Vector2i(0, 2), Vector2i(1, 1), Vector2i(4, 1), Vector2i(0, 1), Vector2i(4, 2)], "target_props": 44},
	"res://scenes/world/mars_quarry.tscn": {"size": Vector2(1984, 1216), "pattern": "quarry_steps", "props": [Vector2i(3, 1), Vector2i(0, 3), Vector2i(3, 2), Vector2i(0, 0), Vector2i(2, 0)], "target_props": 44},
	"res://scenes/world/mars_reactor.tscn": {"size": Vector2(2112, 1216), "pattern": "reactor_ring", "props": [Vector2i(1, 1), Vector2i(3, 3), Vector2i(1, 3), Vector2i(3, 2), Vector2i(0, 3)], "target_props": 46},
	"res://scenes/world/jupiter_docks.tscn": {"size": Vector2(2048, 1152), "pattern": "dock_cross", "props": [Vector2i(0, 2), Vector2i(1, 3), Vector2i(4, 1), Vector2i(0, 1), Vector2i(2, 1)], "target_props": 44},
	"res://scenes/world/jupiter_eye.tscn": {"size": Vector2(1984, 1280), "pattern": "vortex_ring", "props": [Vector2i(3, 2), Vector2i(4, 1), Vector2i(1, 3), Vector2i(0, 3), Vector2i(1, 2)], "target_props": 46},
	"res://scenes/world/jupiter_heart.tscn": {"size": Vector2(2048, 1216), "pattern": "diamond_core", "props": [Vector2i(2, 1), Vector2i(0, 3), Vector2i(3, 3), Vector2i(3, 2), Vector2i(0, 2)], "target_props": 46},
	"res://scenes/world/jupiter_relays.tscn": {"size": Vector2(2176, 1152), "pattern": "relay_twin", "props": [Vector2i(1, 3), Vector2i(1, 1), Vector2i(4, 1), Vector2i(0, 2), Vector2i(3, 3)], "target_props": 46},
	"res://scenes/world/neptune_frostfields.tscn": {"size": Vector2(1984, 1216), "pattern": "frost_islands", "props": [Vector2i(0, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(3, 2), Vector2i(4, 2)], "target_props": 44},
	"res://scenes/world/neptune_outpost.tscn": {"size": Vector2(2048, 1152), "pattern": "outpost_courtyard", "props": [Vector2i(0, 2), Vector2i(1, 3), Vector2i(4, 3), Vector2i(4, 1), Vector2i(2, 2)], "target_props": 44},
	"res://scenes/world/neptune_windways.tscn": {"size": Vector2(2176, 1216), "pattern": "wind_s_curve", "props": [Vector2i(3, 0), Vector2i(2, 1), Vector2i(3, 2), Vector2i(4, 1), Vector2i(2, 0)], "target_props": 46},
	"res://scenes/world/neptune_storm_core.tscn": {"size": Vector2(2112, 1280), "pattern": "star_sanctuary", "props": [Vector2i(3, 2), Vector2i(2, 1), Vector2i(4, 1), Vector2i(3, 0), Vector2i(1, 3)], "target_props": 48},
	"res://scenes/world/alien_throne.tscn": {"size": Vector2(2048, 1344), "pattern": "throne_nave", "props": [Vector2i(2, 1), Vector2i(3, 1), Vector2i(3, 2), Vector2i(0, 3), Vector2i(3, 3), Vector2i(4, 0)], "target_props": 48},
}

const PLANET_PROPS := {
	"mars": [Vector2i(0, 2), Vector2i(0, 3), Vector2i(4, 3), Vector2i(3, 1), Vector2i(0, 1), Vector2i(1, 1)],
	"jupiter": [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(4, 1), Vector2i(0, 2), Vector2i(3, 2), Vector2i(1, 3), Vector2i(3, 3)],
	"neptune": [Vector2i(0, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 1), Vector2i(2, 1), Vector2i(3, 2), Vector2i(1, 3), Vector2i(4, 3)],
	"nexo": [Vector2i(4, 0), Vector2i(3, 0), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1), Vector2i(3, 2), Vector2i(0, 3), Vector2i(3, 3)],
}


func _initialize() -> void:
	call_deferred("run")


func _ensure_node(root: Node, after_node: Node, node_name: String, ctor: Callable) -> Node:
	var existing := root.get_node_or_null(node_name)
	if existing != null:
		return existing
	var created: Node = ctor.call()
	created.name = node_name
	root.add_child(created)
	created.owner = root
	if is_instance_valid(after_node):
		root.move_child(created, after_node.get_index() + 1)
	return created


func _resize_arena_geometry(root: Node2D, target_size: Vector2) -> void:
	var floor_node := root.get_node_or_null("Floor") as ColorRect
	if not is_instance_valid(floor_node):
		return
	var cur := floor_node.get_rect()
	if is_equal_approx(cur.size.x, target_size.x) and is_equal_approx(cur.size.y, target_size.y):
		return
	var origin := cur.position
	var sx := target_size.x / maxf(1.0, cur.size.x)
	var sy := target_size.y / maxf(1.0, cur.size.y)
	floor_node.offset_right = origin.x + target_size.x
	floor_node.offset_bottom = origin.y + target_size.y

	var obs := root.get_node_or_null("Obstacles")
	if is_instance_valid(obs):
		for cover in obs.get_children():
			if cover is Control:
				var ctrl := cover as Control
				var r: Rect2 = ctrl.get_rect()
				ctrl.offset_left = roundf(origin.x + (r.position.x - origin.x) * sx)
				ctrl.offset_top = roundf(origin.y + (r.position.y - origin.y) * sy)
				ctrl.offset_right = roundf(origin.x + (r.end.x - origin.x) * sx)
				ctrl.offset_bottom = roundf(origin.y + (r.end.y - origin.y) * sy)

	for m_name: String in ["PlayerSpawn", "Portal", "BossSpawn"]:
		var node := root.get_node_or_null(m_name) as Node2D
		if is_instance_valid(node):
			var pos := Vector2(origin.x + (node.position.x - origin.x) * sx, origin.y + (node.position.y - origin.y) * sy)
			pos = pos.clamp(origin + Vector2(120, 120), origin + target_size - Vector2(120, 120))
			node.position = pos.round()

	for g_name: String in ["SpawnGates", "Hazards"]:
		var grp := root.get_node_or_null(g_name)
		if is_instance_valid(grp):
			for child in grp.get_children():
				if child is Node2D:
					var pos := Vector2(origin.x + (child.position.x - origin.x) * sx, origin.y + (child.position.y - origin.y) * sy)
					pos = pos.clamp(origin + Vector2(88, 88), origin + target_size - Vector2(88, 88))
					child.position = pos.round()

	var border := root.get_node_or_null("Border") as Line2D
	if is_instance_valid(border):
		var br: Rect2 = floor_node.get_rect()
		border.points = PackedVector2Array([br.position, Vector2(br.end.x, br.position.y), br.end, Vector2(br.position.x, br.end.y), br.position])


func _cell_safe_for_decor(arena_root: Node2D, world_pos: Vector2) -> bool:
	for marker_name: String in ["PlayerSpawn", "Portal", "BossSpawn"]:
		var node := arena_root.get_node_or_null(marker_name) as Node2D
		var min_dist := 196.0 if marker_name in ["PlayerSpawn", "Portal"] else 96.0
		if is_instance_valid(node) and node.position.distance_to(world_pos) < min_dist:
			return false
	for group_name: String in ["SpawnGates", "Hazards"]:
		var grp := arena_root.get_node_or_null(group_name)
		if is_instance_valid(grp):
			for child in grp.get_children():
				if child is Node2D and child.position.distance_to(world_pos) < 84.0:
					return false
	var obstacles := arena_root.get_node_or_null("Obstacles")
	if is_instance_valid(obstacles):
		for cover in obstacles.get_children():
			if cover is Control and cover.get_rect().grow(96.0).has_point(world_pos):
				return false
	return true


func _add_plaza_cells(cells_set: Dictionary, shape: Dictionary, center: Vector2, rx: int, ry: int) -> void:
	var cc := Vector2i((center / 32.0).floor())
	for dy in range(-ry, ry + 1):
		for dx in range(-rx, rx + 1):
			var nx := float(dx) / maxf(1.0, float(rx))
			var ny := float(dy) / maxf(1.0, float(ry))
			if nx * nx + ny * ny <= 1.1:
				var cell := cc + Vector2i(dx, dy)
				var wp := Vector2(cell) * 32.0 + Vector2(16, 16)
				if shape.is_empty() or OrganicArena.contains_point(shape, wp, 38.0):
					cells_set[cell] = true


func _add_corridor_cells(cells_set: Dictionary, shape: Dictionary, from_pos: Vector2, to_pos: Vector2, half_width: int) -> void:
	var steps := maxi(4, int(from_pos.distance_to(to_pos) / 28.0))
	for s in range(steps + 1):
		var t := float(s) / float(steps)
		var pt := from_pos.lerp(to_pos, t)
		var cc := Vector2i((pt / 32.0).floor())
		for dy in range(-half_width, half_width + 1):
			for dx in range(-half_width, half_width + 1):
				var cell := cc + Vector2i(dx, dy)
				var wp := Vector2(cell) * 32.0 + Vector2(16, 16)
				if shape.is_empty() or OrganicArena.contains_point(shape, wp, 36.0):
					cells_set[cell] = true


func _paint_pattern_ruins(ruin_set: Dictionary, shape: Dictionary, bounds: Rect2, pattern: String) -> void:
	var center := bounds.get_center()
	var qx := bounds.size.x * 0.24
	var qy := bounds.size.y * 0.24
	match pattern:
		"hangar_lanes":
			_add_corridor_cells(ruin_set, shape, Vector2(bounds.position.x + 140, center.y - qy), Vector2(bounds.end.x - 140, center.y - qy), 1)
			_add_corridor_cells(ruin_set, shape, Vector2(bounds.position.x + 140, center.y + qy), Vector2(bounds.end.x - 140, center.y + qy), 1)
			_add_plaza_cells(ruin_set, shape, center, 4, 3)
		"quarry_steps":
			for i in range(-2, 3):
				_add_plaza_cells(ruin_set, shape, center + Vector2(float(i) * qx * 0.55, float((i % 2) * 2 - 1) * qy * 0.45), 3, 2)
		"reactor_ring":
			_add_plaza_cells(ruin_set, shape, center, 4, 4)
			for i in 6:
				var a := float(i) * TAU / 6.0
				_add_plaza_cells(ruin_set, shape, center + Vector2(cos(a) * qx * 1.1, sin(a) * qy * 1.0), 2, 2)
		"dock_cross":
			_add_corridor_cells(ruin_set, shape, Vector2(center.x, bounds.position.y + 120), Vector2(center.x, bounds.end.y - 120), 2)
			_add_corridor_cells(ruin_set, shape, Vector2(bounds.position.x + 140, center.y), Vector2(bounds.end.x - 140, center.y), 2)
		"vortex_ring":
			for i in 10:
				var a := float(i) * TAU / 10.0
				_add_plaza_cells(ruin_set, shape, center + Vector2(cos(a) * qx * 1.15, sin(a) * qy * 1.05), 2, 2)
		"diamond_core":
			_add_plaza_cells(ruin_set, shape, center, 4, 3)
			_add_corridor_cells(ruin_set, shape, center + Vector2(-qx, 0), center + Vector2(0, -qy), 1)
			_add_corridor_cells(ruin_set, shape, center + Vector2(0, -qy), center + Vector2(qx, 0), 1)
			_add_corridor_cells(ruin_set, shape, center + Vector2(qx, 0), center + Vector2(0, qy), 1)
			_add_corridor_cells(ruin_set, shape, center + Vector2(0, qy), center + Vector2(-qx, 0), 1)
		"relay_twin":
			_add_plaza_cells(ruin_set, shape, center + Vector2(-qx * 0.95, 0), 4, 3)
			_add_plaza_cells(ruin_set, shape, center + Vector2(qx * 0.95, 0), 4, 3)
			_add_corridor_cells(ruin_set, shape, center + Vector2(-qx * 0.95, 0), center + Vector2(qx * 0.95, 0), 2)
		"frost_islands":
			for off: Vector2 in [Vector2(-qx, -qy * 0.7), Vector2(qx, -qy * 0.7), Vector2(-qx, qy * 0.7), Vector2(qx, qy * 0.7), Vector2.ZERO]:
				_add_plaza_cells(ruin_set, shape, center + off, 3, 2)
		"outpost_courtyard":
			_add_plaza_cells(ruin_set, shape, center, 5, 4)
		"wind_s_curve":
			_add_corridor_cells(ruin_set, shape, center + Vector2(-qx * 1.2, -qy * 0.6), center, 2)
			_add_corridor_cells(ruin_set, shape, center, center + Vector2(qx * 1.2, qy * 0.6), 2)
		"star_sanctuary":
			_add_plaza_cells(ruin_set, shape, center, 4, 4)
			for i in 6:
				var a := float(i) * TAU / 6.0
				_add_corridor_cells(ruin_set, shape, center, center + Vector2(cos(a) * qx * 1.2, sin(a) * qy * 1.1), 1)
		"throne_nave":
			_add_corridor_cells(ruin_set, shape, Vector2(bounds.position.x + 160, center.y), Vector2(bounds.end.x - 160, center.y), 2)
			_add_plaza_cells(ruin_set, shape, center, 4, 4)
		_:
			_add_plaza_cells(ruin_set, shape, center, 4, 3)


func _populate_organic_arena(root: Node2D, path: String, planet: String, logic: TileMapLayer, dual: TileMapLayer, terreno: TileMapLayer, decor: TileMapLayer) -> void:
	var floor_node := root.get_node_or_null("Floor") as ColorRect
	if not is_instance_valid(floor_node):
		return
	var spec: Dictionary = ARENA_SPECS.get(path, {})
	var floor_rect: Rect2 = floor_node.get_rect()
	root.set("organic_perimeter", true)
	var shape := OrganicArena.build_shape(root, floor_rect)

	logic.clear()
	dual.clear()
	terreno.clear()
	decor.clear()

	var c0 := Vector2i((floor_rect.position / 32.0).floor())
	var c1 := Vector2i((floor_rect.end / 32.0).ceil())
	var center := floor_rect.get_center()

	var inside_cells: Array[Vector2i] = []
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			var wp := Vector2(cx * 32 + 16, cy * 32 + 16)
			if OrganicArena.contains_point(shape, wp, 0.0):
				var cell := Vector2i(cx, cy)
				logic.set_cell(cell, 0, Vector2i(0, 0))
				inside_cells.append(cell)
	dual.rebuild_from_logic()

	var ruin_set := {}
	_paint_pattern_ruins(ruin_set, shape, floor_rect, str(spec.get("pattern", "plaza")))
	var pspawn := root.get_node_or_null("PlayerSpawn") as Node2D
	var portal := root.get_node_or_null("Portal") as Node2D
	if is_instance_valid(pspawn):
		_add_plaza_cells(ruin_set, shape, pspawn.position, 2, 2)
		_add_corridor_cells(ruin_set, shape, pspawn.position, center, 1)
	if is_instance_valid(portal):
		_add_plaza_cells(ruin_set, shape, portal.position, 2, 2)
		_add_corridor_cells(ruin_set, shape, center, portal.position, 1)

	var obs := root.get_node_or_null("Obstacles")
	if is_instance_valid(obs):
		for cover in obs.get_children():
			if cover is Control:
				_add_plaza_cells(ruin_set, shape, cover.get_rect().get_center(), 2, 2)

	var ruin_cells: Array[Vector2i] = []
	for k: Vector2i in ruin_set.keys():
		ruin_cells.append(k)
	if not ruin_cells.is_empty():
		terreno.set_cells_terrain_connect(ruin_cells, 0, 0, false)

	var props: Array = spec.get("props", PLANET_PROPS.get(planet, PLANET_PROPS["mars"]))
	var target_props := int(spec.get("target_props", 42))
	var seed_val := hash(str(root.scene_file_path) + planet + str(spec.get("pattern", "")))
	var placed := 0
	var last_decor_positions: Array[Vector2] = []
	for cell: Vector2i in inside_cells:
		var wp := Vector2(cell) * 32.0 + Vector2(16, 16)
		var rel := wp - center
		var max_r := OrganicArena.radius_at(shape, rel.angle())
		var dist := rel.length()
		var rim_dist := max_r - dist
		# Mistura props destrutíveis na borda interna e flancos superiores/inferiores (corredor central sempre livre)
		var in_rim := rim_dist >= 44.0 and rim_dist <= 165.0
		var in_mid := rim_dist > 165.0 and absf(wp.y - center.y) > 180.0 and ((cell.x + cell.y) % 3 == 0)
		if not (in_rim or in_mid):
			continue
		var h: int = absi(hash(Vector2i(cell.x * 73856093 + seed_val, cell.y * 19349663))) % 100
		if h > (18 if in_rim else 9):
			continue
		if not _cell_safe_for_decor(root, wp):
			continue
		var too_close := false
		for prev: Vector2 in last_decor_positions:
			if prev.distance_to(wp) < 92.0:
				too_close = true
				break
		if too_close:
			continue
		var prop: Vector2i = props[posmod(cell.x * 7 + cell.y * 13 + seed_val, props.size())]
		decor.set_cell(cell, 1, prop)
		last_decor_positions.append(wp)
		placed += 1
		if placed >= target_props:
			break


func _populate_mars_experimental(root: Node2D, logic: TileMapLayer, dual: TileMapLayer, terreno: TileMapLayer, decor: TileMapLayer) -> void:
	logic.clear()
	dual.clear()
	terreno.clear()
	decor.clear()

	# 1. Preenche toda a área navegável (3200x6400 -> 100x200 células de 32px) no Dual-Grid de Marte Clássico
	for cy in range(0, 200):
		for cx in range(0, 100):
			var wp := Vector2(cx * 32.0 + 16.0, cy * 32.0 + 16.0)
			if root.call("contains", wp):
				logic.set_cell(Vector2i(cx, cy), 0, Vector2i(0, 0))
	dual.call("rebuild_from_logic")

	# 2. Placas coloniais/ruínas (TilesTerreno) na praça inicial, arena norte, estrada, bifurcações e sítios
	var ruin_set := {}
	var _add_clipped_plaza := func(center: Vector2, rx: int, ry: int) -> void:
		var cc := Vector2i((center / 32.0).floor())
		for dy in range(-ry, ry + 1):
			for dx in range(-rx, rx + 1):
				var nx := float(dx) / maxf(1.0, float(rx))
				var ny := float(dy) / maxf(1.0, float(ry))
				if nx * nx + ny * ny <= 1.08:
					var cell := cc + Vector2i(dx, dy)
					var wp := Vector2(cell) * 32.0 + Vector2(16, 16)
					if not root.call("terrain_blocked", wp, 36.0):
						ruin_set[cell] = true
	var _add_clipped_strip := func(from_pos: Vector2, to_pos: Vector2, half_w: int, weathered: bool) -> void:
		var steps := maxi(4, int(from_pos.distance_to(to_pos) / 28.0))
		for s in range(steps + 1):
			if weathered and posmod(s, 9) in [5, 6]:
				continue
			var pt := from_pos.lerp(to_pos, float(s) / float(steps))
			var cc := Vector2i((pt / 32.0).floor())
			for dy in range(-half_w, half_w + 1):
				for dx in range(-half_w, half_w + 1):
					var cell := cc + Vector2i(dx, dy)
					var wp := Vector2(cell) * 32.0 + Vector2(16, 16)
					if not root.call("terrain_blocked", wp, 36.0):
						ruin_set[cell] = true

	_add_clipped_plaza.call(Vector2(1600, 5880), 8, 5)
	_add_clipped_plaza.call(Vector2(1600, 520), 9, 6)
	_add_clipped_strip.call(Vector2(1600, 5800), Vector2(1600, 620), 2, true)
	_add_clipped_strip.call(Vector2(1340, 4600), Vector2(620, 4600), 1, true)
	_add_clipped_strip.call(Vector2(1860, 3200), Vector2(2580, 3200), 1, true)
	_add_clipped_strip.call(Vector2(1340, 1850), Vector2(620, 1850), 1, true)

	var colony_script := preload("res://scripts/expedition/mars_colony.gd")
	var exp_script := preload("res://scripts/expedition/open_expedition.gd")
	var dung_script := preload("res://scripts/expedition/optional_dungeons.gd")
	for st: Dictionary in colony_script.SITES:
		_add_clipped_plaza.call(st.center, 4, 3)

	var ruin_cells: Array[Vector2i] = []
	for k: Vector2i in ruin_set.keys():
		ruin_cells.append(k)
	if not ruin_cells.is_empty():
		terreno.set_cells_terrain_connect(ruin_cells, 0, 0, false)

	# 3. Props destrutíveis & luminosos estilo Marte Clássico nas bordas, bifurcações e sítios
	var colony_tmp: Node2D = colony_script.new()
	var colony_rects: Array[Rect2] = colony_tmp.solid_rects()
	colony_tmp.free()

	var guard_pts: Array[Vector2] = [
		Vector2(1600, 5880), Vector2(1600, 520), exp_script.EXIT, exp_script.CACHE,
		Vector2(1600, 4600), Vector2(720, 4600), Vector2(2480, 3200), Vector2(720, 1850),
	]
	for p: Vector2 in exp_script.REQUIRED + exp_script.OPTIONAL + exp_script.FORKS:
		guard_pts.append(p)
	for st: Dictionary in colony_script.SITES:
		guard_pts.append(st.center)
	var gates_node := root.get_node_or_null("SpawnGates")
	if is_instance_valid(gates_node):
		for ch in gates_node.get_children():
			if ch is Node2D:
				guard_pts.append(ch.position)

	var ore_pts: Array = root.get("ore_positions") if root.get("ore_positions") != null else []
	var gate_guard: Rect2 = exp_script.GATE.grow(96.0)
	var solid_mars_props := [
		Vector2i(0, 2), Vector2i(0, 3), Vector2i(4, 3), Vector2i(3, 1),
		Vector2i(4, 1), Vector2i(1, 3), Vector2i(3, 2), Vector2i(1, 1),
	]
	var flat_mars_props := [Vector2i(0, 1), Vector2i(2, 3), Vector2i(0, 0), Vector2i(2, 0)]
	var placed_pts: Array[Vector2] = []
	var placed := 0
	var seed_val := 90421

	for cy in range(6, 194, 2):
		for cx in range(6, 94):
			var cell := Vector2i(cx, cy)
			var wp := Vector2(cx * 32.0 + 16.0, cy * 32.0 + 16.0)
			if root.call("terrain_blocked", wp, 48.0):
				continue
			# Mantém corredor central livre para combate e boss_navigation (clearance 46px)
			if wp.y > 960.0 and wp.y < 5620.0 and absf(wp.x - 1600.0) < 185.0:
				continue
			if gate_guard.has_point(wp):
				continue
			var blocked_pt := false
			for m_pt: Vector2 in [Vector2(1600, 5880), Vector2(1600, 520)]:
				if wp.distance_to(m_pt) < 196.0:
					blocked_pt = true
					break
			if blocked_pt:
				continue
			for g_pt: Vector2 in guard_pts:
				if wp.distance_to(g_pt) < 120.0:
					blocked_pt = true
					break
			if blocked_pt:
				continue
			for d_pt: Vector2 in dung_script.ENTRIES:
				if wp.distance_to(d_pt) < 144.0:
					blocked_pt = true
					break
			if blocked_pt:
				continue
			for o_pt: Vector2 in ore_pts:
				if wp.distance_to(o_pt) < 72.0:
					blocked_pt = true
					break
			if blocked_pt:
				continue
			for c_rect: Rect2 in colony_rects:
				if c_rect.grow(64.0).has_point(wp):
					blocked_pt = true
					break
			if blocked_pt:
				continue
			for prev: Vector2 in placed_pts:
				if prev.distance_to(wp) < 124.0:
					blocked_pt = true
					break
			if blocked_pt:
				continue

			# Preferir ombros da estrada, bordas de cânion e adjacências de placas coloniais
			var near_wall := bool(root.call("terrain_blocked", wp, 148.0))
			var on_ruin := ruin_set.has(cell)
			var h: int = absi(hash(Vector2i(cx * 73856093 + seed_val, cy * 19349663))) % 100
			if not near_wall and not on_ruin and h > 7:
				continue
			if (near_wall or on_ruin) and h > 22:
				continue

			var use_flat := (placed % 5 == 4)
			var pool: Array = flat_mars_props if use_flat else solid_mars_props
			var atlas: Vector2i = pool[posmod(cx * 7 + cy * 13 + placed, pool.size())]
			decor.set_cell(cell, 1, atlas)
			placed_pts.append(wp)
			placed += 1
			if placed >= 150:
				return


func run() -> void:
	var logic_ts := load("res://assets/environment/planet_tiles/dual_grid_logic_tileset.tres") as TileSet
	var dg_script := load("res://scripts/world/dual_grid_layer.gd")

	for path: String in SCENE_TILESETS.keys():
		var planet: String = SCENE_TILESETS[path]
		var ts := load("res://assets/environment/planet_tiles/%s_tileset.tres" % planet) as TileSet
		var packed := load(path) as PackedScene
		var root := packed.instantiate() as Node2D
		if ARENA_SPECS.has(path):
			_resize_arena_geometry(root, ARENA_SPECS[path].size)
		var anchor: Node = root.get_node_or_null("FloorDetails")
		if anchor == null:
			anchor = root.get_node_or_null("Floor")

		var logic := _ensure_node(root, anchor, "MapaLogico", func(): return TileMapLayer.new()) as TileMapLayer
		logic.hide()
		logic.position = Vector2(-32, -32)
		logic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		logic.tile_set = logic_ts
		logic.modulate = Color(1, 1, 1, 0.35)

		var dual := _ensure_node(root, logic, "TilesDualGrid", func(): return TileMapLayer.new()) as TileMapLayer
		dual.set_script(dg_script)
		dual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		dual.position = Vector2(-16, -16)
		dual.set("rebuild_on_load", true)
		dual.tile_set = ts

		var terreno := _ensure_node(root, dual, "TilesTerreno", func(): return TileMapLayer.new()) as TileMapLayer
		terreno.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		terreno.tile_set = ts

		var decor := _ensure_node(root, terreno, "TilesDecoracao", func(): return TileMapLayer.new()) as TileMapLayer
		decor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		decor.tile_set = ts

		var props := _ensure_node(root, decor, "PropsManuais", func(): return Node2D.new()) as Node2D
		props.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		var base_idx: int = anchor.get_index()
		root.move_child(logic, base_idx + 1)
		root.move_child(dual, base_idx + 2)
		root.move_child(terreno, base_idx + 3)
		root.move_child(decor, base_idx + 4)
		root.move_child(props, base_idx + 5)

		if path == "res://scenes/world/mars_experimental.tscn":
			root.set("organic_perimeter", false)
			_populate_mars_experimental(root, logic, dual, terreno, decor)
		else:
			_populate_organic_arena(root, path, planet, logic, dual, terreno, decor)

		var out_packed := PackedScene.new()
		out_packed.pack(root)
		var err := ResourceSaver.save(out_packed, path)
		if err != OK:
			push_error("Failed saving %s: %d" % [path, err])
			quit(1)
			return
		var floor_node := root.get_node_or_null("Floor") as ColorRect
		var fsize := floor_node.get_rect().size if is_instance_valid(floor_node) else Vector2.ZERO
		var msg := "WIRED + ORGANICO: %s (%.0fx%.0f dual=%d terreno=%d decor=%d)" % [path, fsize.x, fsize.y, dual.get_used_cells().size(), terreno.get_used_cells().size(), decor.get_used_cells().size()]
		root.queue_free()
		print(msg)

	quit(0)
