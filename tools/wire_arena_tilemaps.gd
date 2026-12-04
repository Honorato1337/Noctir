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

const PLANET_PROPS := {
	"mars": [
		Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), # cogumelos azuis/cobre
		Vector2i(0, 1), Vector2i(1, 1), Vector2i(3, 1), # engrenagem, tubo vapor, pilar quebrado
		Vector2i(0, 2), Vector2i(4, 2),                 # caixa suprimentos, laje rúnica
		Vector2i(0, 3), Vector2i(2, 3), Vector2i(4, 3), # braseiro, capacete antigo, lanterna
	],
	"jupiter": [
		Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(4, 1), # engrenagem, vapor, obelisco, poste
		Vector2i(0, 2), Vector2i(1, 2), Vector2i(3, 2),                 # caixa, grade, cristal
		Vector2i(0, 3), Vector2i(1, 3), Vector2i(3, 3),                 # braseiro, baliza, terminal
	],
	"neptune": [
		Vector2i(0, 0), Vector2i(2, 0), Vector2i(3, 0), # cogumelos bioluminescentes e gigante
		Vector2i(4, 1), Vector2i(2, 1),                 # poste lanterna, obelisco
		Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2), # musgo, cristais, laje
		Vector2i(1, 3), Vector2i(4, 3),                 # baliza, lanterna de solo
	],
	"nexo": [
		Vector2i(4, 0), Vector2i(3, 0),                 # cogumelo cristalino e gigante
		Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1), # obelisco, pilar quebrado, poste
		Vector2i(3, 2), Vector2i(4, 2), Vector2i(1, 2), # cristal, laje rúnica, grade
		Vector2i(0, 3), Vector2i(2, 3), Vector2i(3, 3), # braseiro, relíquia, terminal
	],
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


func _cell_safe_for_decor(arena_root: Node2D, world_pos: Vector2) -> bool:
	for marker_name: String in ["PlayerSpawn", "Portal", "BossSpawn"]:
		var node := arena_root.get_node_or_null(marker_name) as Node2D
		if is_instance_valid(node) and node.position.distance_to(world_pos) < 88.0:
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
			if cover is Control:
				if cover.get_rect().grow(36.0).has_point(world_pos):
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


func _populate_organic_arena(root: Node2D, planet: String, logic: TileMapLayer, dual: TileMapLayer, terreno: TileMapLayer, decor: TileMapLayer) -> void:
	var floor_node := root.get_node_or_null("Floor") as ColorRect
	if not is_instance_valid(floor_node):
		return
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

	# 1. Preenche MapaLogico apenas dentro da circunferencia organica suave
	var inside_cells: Array[Vector2i] = []
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			var wp := Vector2(cx * 32 + 16, cy * 32 + 16)
			if OrganicArena.contains_point(shape, wp, 0.0):
				var cell := Vector2i(cx, cy)
				logic.set_cell(cell, 0, Vector2i(0, 0))
				inside_cells.append(cell)
	dual.rebuild_from_logic()

	# 2. Pinta ruinas / calçamento antigo com Terrains nativo do Godot 4
	var ruin_set := {}
	_add_plaza_cells(ruin_set, shape, center, 3, 2)
	var pspawn := root.get_node_or_null("PlayerSpawn") as Node2D
	var portal := root.get_node_or_null("Portal") as Node2D
	if is_instance_valid(pspawn):
		_add_plaza_cells(ruin_set, shape, pspawn.position, 2, 2)
		_add_corridor_cells(ruin_set, shape, pspawn.position, center, 1)
	if is_instance_valid(portal):
		_add_plaza_cells(ruin_set, shape, portal.position, 2, 2)
		_add_corridor_cells(ruin_set, shape, center, portal.position, 1)

	# 2b. Pequenas ilhas de lajes antigas proximas aos cantos/obstaculos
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

	# 3. Decoracao organica Gungeon ao longo da borda interna e ruinas
	var props: Array = PLANET_PROPS.get(planet, PLANET_PROPS["mars"])
	var seed_val := hash(str(root.scene_file_path) + planet)
	var placed := 0
	var last_decor_positions: Array[Vector2] = []
	for cell: Vector2i in inside_cells:
		var wp := Vector2(cell) * 32.0 + Vector2(16, 16)
		var rel := wp - center
		var max_r := OrganicArena.radius_at(shape, rel.angle())
		var dist := rel.length()
		var rim_dist := max_r - dist
		# Foca decoracoes perto da margem natural (40..135 px da borda)
		if rim_dist < 42.0 or rim_dist > 142.0:
			continue
		var h: int = absi(hash(Vector2i(cell.x * 73856093 + seed_val, cell.y * 19349663))) % 100
		if h > 16:
			continue
		if not _cell_safe_for_decor(root, wp):
			continue
		var too_close := false
		for prev: Vector2 in last_decor_positions:
			if prev.distance_to(wp) < 88.0:
				too_close = true
				break
		if too_close:
			continue
		var prop: Vector2i = props[posmod(cell.x * 7 + cell.y * 13 + seed_val, props.size())]
		decor.set_cell(cell, 1, prop)
		last_decor_positions.append(wp)
		placed += 1
		if placed >= 34:
			break


func _populate_mars_experimental(terreno: TileMapLayer, decor: TileMapLayer) -> void:
	terreno.clear()
	var ruin_set := {}
	_add_plaza_cells(ruin_set, {}, Vector2(1600, 5880), 4, 3)
	_add_plaza_cells(ruin_set, {}, Vector2(1200, 4600), 3, 2)
	_add_plaza_cells(ruin_set, {}, Vector2(2000, 3200), 3, 2)
	_add_plaza_cells(ruin_set, {}, Vector2(1200, 1850), 3, 2)
	_add_corridor_cells(ruin_set, {}, Vector2(1600, 5880), Vector2(1600, 5400), 1)
	var ruin_cells: Array[Vector2i] = []
	for k: Vector2i in ruin_set.keys():
		ruin_cells.append(k)
	if not ruin_cells.is_empty():
		terreno.set_cells_terrain_connect(ruin_cells, 0, 0, false)

	decor.clear()
	var samples := [
		[Vector2i(43, 179), Vector2i(4, 1)],
		[Vector2i(56, 179), Vector2i(4, 1)],
		[Vector2i(42, 182), Vector2i(0, 1)],
		[Vector2i(57, 183), Vector2i(2, 1)],
		[Vector2i(44, 186), Vector2i(0, 0)],
		[Vector2i(55, 187), Vector2i(2, 0)],
		[Vector2i(45, 176), Vector2i(3, 2)],
		[Vector2i(54, 176), Vector2i(1, 1)],
		[Vector2i(47, 181), Vector2i(0, 3)],
		[Vector2i(52, 181), Vector2i(0, 3)],
		# Bifurcacao 1
		[Vector2i(36, 141), Vector2i(1, 3)],
		[Vector2i(35, 145), Vector2i(3, 0)],
		[Vector2i(33, 142), Vector2i(4, 2)],
		# Bifurcacao 2
		[Vector2i(63, 98), Vector2i(1, 3)],
		[Vector2i(64, 102), Vector2i(0, 1)],
		[Vector2i(65, 99), Vector2i(1, 0)],
		# Bifurcacao 3
		[Vector2i(36, 55), Vector2i(4, 1)],
		[Vector2i(35, 59), Vector2i(3, 2)],
		[Vector2i(34, 57), Vector2i(3, 1)],
	]
	for entry: Array in samples:
		decor.set_cell(entry[0], 1, entry[1])


func run() -> void:
	var logic_ts := load("res://assets/environment/planet_tiles/dual_grid_logic_tileset.tres") as TileSet
	var dg_script := load("res://scripts/world/dual_grid_layer.gd")

	for path: String in SCENE_TILESETS.keys():
		var planet: String = SCENE_TILESETS[path]
		var ts := load("res://assets/environment/planet_tiles/%s_tileset.tres" % planet) as TileSet
		var packed := load(path) as PackedScene
		var root := packed.instantiate() as Node2D
		var anchor: Node = root.get_node_or_null("FloorDetails")
		if anchor == null:
			anchor = root.get_node_or_null("Floor")

		var logic := _ensure_node(root, anchor, "MapaLogico", func(): return TileMapLayer.new()) as TileMapLayer
		logic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		logic.tile_set = logic_ts
		logic.modulate = Color(1, 1, 1, 0.35)

		var dual := _ensure_node(root, logic, "TilesDualGrid", func(): return TileMapLayer.new()) as TileMapLayer
		dual.set_script(dg_script)
		dual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		dual.position = Vector2(-16, -16)
		dual.tile_set = ts

		var terreno := _ensure_node(root, dual, "TilesTerreno", func(): return TileMapLayer.new()) as TileMapLayer
		terreno.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		terreno.tile_set = ts

		var decor := _ensure_node(root, terreno, "TilesDecoracao", func(): return TileMapLayer.new()) as TileMapLayer
		decor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		decor.tile_set = ts

		var props := _ensure_node(root, decor, "PropsManuais", func(): return Node2D.new()) as Node2D
		props.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		# Garante ordem consistente de renderizacao (de baixo para cima)
		var base_idx: int = anchor.get_index()
		root.move_child(logic, base_idx + 1)
		root.move_child(dual, base_idx + 2)
		root.move_child(terreno, base_idx + 3)
		root.move_child(decor, base_idx + 4)
		root.move_child(props, base_idx + 5)

		if path == "res://scenes/world/mars_experimental.tscn":
			root.set("organic_perimeter", false)
			_populate_mars_experimental(terreno, decor)
		else:
			_populate_organic_arena(root, planet, logic, dual, terreno, decor)

		var out_packed := PackedScene.new()
		out_packed.pack(root)
		var err := ResourceSaver.save(out_packed, path)
		if err != OK:
			push_error("Failed saving %s: %d" % [path, err])
			quit(1)
			return
		var msg := "WIRED + TERRENO + ORGANICO: %s (dual=%d terreno=%d decor=%d)" % [path, dual.get_used_cells().size(), terreno.get_used_cells().size(), decor.get_used_cells().size()]
		root.queue_free()
		print(msg)

	quit(0)
