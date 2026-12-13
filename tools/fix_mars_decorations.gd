extends SceneTree

const OrganicArena = preload("res://scripts/world/organic_arena.gd")

const SCENES := [
	"res://scenes/world/mars_quarry.tscn",
	"res://scenes/world/mars_hangars.tscn",
	"res://scenes/world/mars_reactor.tscn",
	"res://scenes/world/mars_experimental.tscn",
]

const ATLAS1_CONVERT := {
	Vector2i(0, 0): "res://assets/assets-human/Cogumelo1.png",
	Vector2i(1, 0): "res://assets/assets-human/Cogumelo2.png",
	Vector2i(3, 0): "res://assets/assets-human/Lapide1.png",
	Vector2i(4, 0): "res://assets/assets-human/Lapide2.png",
	Vector2i(5, 0): "res://assets/assets-human/lapidecruz.png",
	Vector2i(1, 1): "res://assets/assets-human/troncoarvore.png",
	Vector2i(2, 1): "res://assets/assets-human/troncoarvorecortado.png",
	Vector2i(3, 1): "res://assets/assets-human/ursofodido.png",
	Vector2i(4, 1): "res://assets/assets-human/ursofodidodecapitado.png",
}

const PROP_SCALES := {
	"troncoarvore.png": Vector2(4.0, 4.0),
	"troncoarvorecortado.png": Vector2(4.0, 4.0),
	"Lapide1.png": Vector2(4.0, 4.0),
	"Lapide2.png": Vector2(4.0, 4.0),
	"lapidecruz.png": Vector2(3.5, 3.5),
	"lata(1).png": Vector2(2.0, 2.0),
	"latavazando.png": Vector2(2.0, 2.0),
	"pc_quebrado.png": Vector2(0.09375, 0.09375),
	"pedragay9_destroço.png": Vector2(0.1875, 0.1875),
	"pedragay1.png": Vector2(0.25, 0.25),
	"pedragay3.png": Vector2(0.25, 0.25),
	"pedragay7.png": Vector2(0.25, 0.25),
	"pedragay7(1).png": Vector2(0.25, 0.25),
	"pedragay2.png": Vector2(0.125, 0.125),
	"pedragay4.png": Vector2(0.125, 0.125),
	"pedragay5.png": Vector2(0.125, 0.125),
	"pedragay6.png": Vector2(0.125, 0.125),
	"pedragay8.png": Vector2(0.125, 0.125),
	"pedragay10.png": Vector2(0.125, 0.125),
	"pedra.png": Vector2(3.0, 3.0),
	"ursofodido.png": Vector2(2.0, 2.0),
	"ursofodidodecapitado.png": Vector2(2.0, 2.0),
	"Cogumelo1.png": Vector2(3.0, 3.0),
	"Cogumelo2.png": Vector2(3.0, 3.0),
	"espinhos.png": Vector2(2.0, 2.0),
	"Sagueecarne.png": Vector2(2.0, 2.0),
}


func _initialize() -> void:
	call_deferred("_run")


func _is_floor_tile_texture(fname: String) -> bool:
	return fname.begins_with("PedraMarte") or fname.begins_with("TerraMarte")


func _is_safe_pos(pos: Vector2, arena: Node2D, decor: TileMapLayer, logic: TileMapLayer, organic: Dictionary, obstacles: Array[Rect2], guards: Array[Vector2], placed: Array[Vector2]) -> bool:
	if is_instance_valid(decor) and decor.get_cell_source_id(decor.local_to_map(pos)) != -1:
		return false
	for obs: Rect2 in obstacles:
		if obs.grow(36.0).has_point(pos):
			return false
	for g: Vector2 in guards:
		if pos.distance_to(g) < 96.0:
			return false
	for p: Vector2 in placed:
		if pos.distance_to(p) < 42.0:
			return false
	if not organic.is_empty():
		if not OrganicArena.contains_circle(organic, pos, 64.0):
			return false
	elif is_instance_valid(logic):
		var lc := logic.local_to_map(logic.to_local(pos))
		for dx in range(-2, 3):
			for dy in range(-2, 3):
				if logic.get_cell_source_id(lc + Vector2i(dx, dy)) == -1:
					return false
	return true


func _find_safe_pos(start_pos: Vector2, arena: Node2D, decor: TileMapLayer, logic: TileMapLayer, organic: Dictionary, obstacles: Array[Rect2], guards: Array[Vector2], placed: Array[Vector2]) -> Vector2:
	if _is_safe_pos(start_pos, arena, decor, logic, organic, obstacles, guards, placed):
		return start_pos
	var base_cell := decor.local_to_map(start_pos)
	for radius in range(1, 18):
		for dx in range(-radius, radius + 1):
			for dy in range(-radius, radius + 1):
				if abs(dx) != radius and abs(dy) != radius:
					continue
				var candidate := decor.map_to_local(base_cell + Vector2i(dx, dy))
				if _is_safe_pos(candidate, arena, decor, logic, organic, obstacles, guards, placed):
					return candidate
	return start_pos


func _unique_name(props: Node2D, base: String) -> String:
	var clean := base.replace("(", "_").replace(")", "")
	if props.get_node_or_null(clean) == null:
		return clean
	var idx := 2
	while props.get_node_or_null("%s_%d" % [clean, idx]) != null:
		idx += 1
	return "%s_%d" % [clean, idx]


func _run() -> void:
	for scene_path: String in SCENES:
		var packed := load(scene_path) as PackedScene
		var arena := packed.instantiate()
		var decor := arena.get_node("TilesDecoracao") as TileMapLayer
		var logic := arena.get_node_or_null("MapaLogico") as TileMapLayer
		var props := arena.get_node("PropsManuais") as Node2D
		props.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		props.z_index = 0

		var floor_node := arena.get_node("Floor") as ColorRect
		var floor_rect := Rect2(floor_node.position, floor_node.size)
		var organic := OrganicArena.build_shape(arena, floor_rect) if bool(arena.get("organic_perimeter")) else {}

		var obstacles: Array[Rect2] = []
		var obs_root := arena.get_node_or_null("Obstacles")
		if is_instance_valid(obs_root):
			for c in obs_root.get_children():
				if c is ColorRect:
					obstacles.append(Rect2(c.position, c.size))

		var guards: Array[Vector2] = []
		for mname: String in ["PlayerSpawn", "Portal", "BossSpawn"]:
			var mn := arena.get_node_or_null(mname) as Node2D
			if is_instance_valid(mn):
				guards.append(mn.position)
		var sg := arena.get_node_or_null("SpawnGates")
		if is_instance_valid(sg):
			for ch in sg.get_children():
				if ch is Node2D:
					guards.append(ch.position)

		var removed := 0
		var converted := 0
		var added := 0
		var resized := 0
		var nudged := 0

		# 1. Remove opaque square floor tile sprites from PropsManuais
		for child in props.get_children():
			if child is Sprite2D and child.texture != null:
				var sp_rm := child as Sprite2D
				var fname := sp_rm.texture.resource_path.get_file()
				if _is_floor_tile_texture(fname):
					props.remove_child(sp_rm)
					sp_rm.queue_free()
					removed += 1

		# 2. Convert individual atlas1 cells in TilesDecoracao (mars_experimental) to scaled Sprite2Ds
		if scene_path.ends_with("mars_experimental.tscn"):
			for cell: Vector2i in decor.get_used_cells():
				if decor.get_cell_source_id(cell) != 46:
					continue
				var ac := decor.get_cell_atlas_coords(cell)
				if not ATLAS1_CONVERT.has(ac):
					continue
				var tex_path: String = ATLAS1_CONVERT[ac]
				decor.erase_cell(cell)
				var sp := Sprite2D.new()
				sp.name = _unique_name(props, tex_path.get_file().get_basename() + "_exp")
				sp.texture = load(tex_path)
				sp.position = decor.map_to_local(cell)
				sp.owner = null
				props.add_child(sp)
				sp.owner = arena
				converted += 1

		# 3. Balance mars_hangars composition after removing 5 floor squares
		if scene_path.ends_with("mars_hangars.tscn"):
			var extras := [
				{"path": "res://assets/assets-human/lata(1).png", "pos": Vector2(1264, 272)},
				{"path": "res://assets/assets-human/latavazando.png", "pos": Vector2(1360, 1072)},
				{"path": "res://assets/assets-human/troncoarvore.png", "pos": Vector2(592, 240)},
				{"path": "res://assets/assets-human/Lapide1.png", "pos": Vector2(1616, 1008)},
			]
			for item: Dictionary in extras:
				var sp := Sprite2D.new()
				sp.name = _unique_name(props, str(item.path).get_file().get_basename())
				sp.texture = load(str(item.path))
				sp.position = item.pos
				props.add_child(sp)
				sp.owner = arena
				added += 1

		# 4. Resize every prop and ensure safe free-cell placement
		var placed: Array[Vector2] = []
		for child in props.get_children():
			if not (child is Sprite2D):
				continue
			var sp := child as Sprite2D
			if sp.texture == null:
				continue
			sp.owner = arena
			var fname := sp.texture.resource_path.get_file()
			if PROP_SCALES.has(fname):
				var new_scale: Vector2 = PROP_SCALES[fname]
				if sp.scale != new_scale:
					sp.scale = new_scale
					resized += 1
			var old_pos := sp.position
			var safe_pos := _find_safe_pos(old_pos, arena, decor, logic, organic, obstacles, guards, placed)
			if safe_pos != old_pos:
				sp.position = safe_pos
				nudged += 1
			placed.append(sp.position)

		var out_pack := PackedScene.new()
		var pack_err := out_pack.pack(arena)
		assert(pack_err == OK)
		var save_err := ResourceSaver.save(out_pack, scene_path)
		assert(save_err == OK)
		print("%s -> removed=%d converted=%d added=%d resized=%d nudged=%d total_props=%d" % [
			scene_path.get_file(), removed, converted, added, resized, nudged, props.get_child_count()
		])
		arena.free()
	quit(0)
