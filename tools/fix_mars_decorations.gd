extends SceneTree

const OrganicArena = preload("res://scripts/world/organic_arena.gd")

const SCENES := [
	"res://scenes/world/mars_quarry.tscn",
	"res://scenes/world/mars_hangars.tscn",
	"res://scenes/world/mars_reactor.tscn",
	"res://scenes/world/mars_experimental.tscn",
]

const SOLID_PROP_FILES := [
	"lata(1).png",
	"latavazando.png",
	"Lapide1.png",
	"Lapide2.png",
	"lapidecruz.png",
]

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

const SCENE_PLANS := {
	"mars_quarry.tscn": [
		# Memorial pocket (North clearing)
		{"file": "Lapide1.png", "pos": Vector2(820, 255)},
		{"file": "lapidecruz.png", "pos": Vector2(950, 245)},
		{"file": "Lapide2.png", "pos": Vector2(1080, 255)},
		# Fuel & waste barrel depot (South clearing)
		{"file": "lata(1).png", "pos": Vector2(1150, 1110)},
		{"file": "latavazando.png", "pos": Vector2(1270, 1115)},
		{"file": "lata(1).png", "pos": Vector2(860, 1125)},
		# Broken gear & timber around quarry edges
		{"file": "pc_quebrado.png", "pos": Vector2(1420, 245)},
		{"file": "troncoarvore.png", "pos": Vector2(410, 260)},
		{"file": "troncoarvorecortado.png", "pos": Vector2(1690, 265)},
		# Perimeter rocks framing quarry walls
		{"file": "pedra.png", "pos": Vector2(340, 420)},
		{"file": "pedragay1.png", "pos": Vector2(430, 1130)},
		{"file": "pedragay2.png", "pos": Vector2(690, 245)},
		{"file": "pedragay3.png", "pos": Vector2(1220, 245)},
		{"file": "pedragay4.png", "pos": Vector2(1740, 430)},
		{"file": "pedragay5.png", "pos": Vector2(1640, 1120)},
		{"file": "pedragay6.png", "pos": Vector2(540, 1130)},
		{"file": "pedragay7.png", "pos": Vector2(1480, 1125)},
		{"file": "pedragay7(1).png", "pos": Vector2(350, 990)},
		{"file": "pedragay8.png", "pos": Vector2(1760, 990)},
		{"file": "pedragay9_destroço.png", "pos": Vector2(1010, 1130)},
		{"file": "pedragay10.png", "pos": Vector2(1560, 255)},
	],
	"mars_hangars.tscn": [
		# North hangar supply bay
		{"file": "lata(1).png", "pos": Vector2(780, 225)},
		{"file": "latavazando.png", "pos": Vector2(900, 225)},
		{"file": "pc_quebrado.png", "pos": Vector2(1040, 225)},
		# North-East quiet memorial corner
		{"file": "Lapide1.png", "pos": Vector2(1500, 235)},
		{"file": "Lapide2.png", "pos": Vector2(1615, 235)},
		{"file": "lapidecruz.png", "pos": Vector2(1385, 240)},
		# South hangar bay & debris
		{"file": "lata(1).png", "pos": Vector2(1180, 1110)},
		{"file": "latavazando.png", "pos": Vector2(1300, 1110)},
		{"file": "troncoarvore.png", "pos": Vector2(560, 235)},
		{"file": "pedra.png", "pos": Vector2(440, 1085)},
		{"file": "ursofodido.png", "pos": Vector2(880, 1105)},
		{"file": "ursofodidodecapitado.png", "pos": Vector2(970, 1110)},
		{"file": "Sagueecarne.png", "pos": Vector2(1650, 1085)},
	],
	"mars_reactor.tscn": [
		# Industrial service bay (North-East)
		{"file": "latavazando.png", "pos": Vector2(1480, 260)},
		{"file": "lata(1).png", "pos": Vector2(1600, 260)},
		{"file": "pc_quebrado.png", "pos": Vector2(1720, 265)},
		# Quiet memorial pocket (South-Center alcove)
		{"file": "Lapide1.png", "pos": Vector2(860, 1120)},
		{"file": "lapidecruz.png", "pos": Vector2(980, 1125)},
		{"file": "Lapide2.png", "pos": Vector2(1100, 1120)},
		# Secondary industrial barrels (North-West)
		{"file": "lata(1).png", "pos": Vector2(680, 250)},
		{"file": "latavazando.png", "pos": Vector2(800, 250)},
		# Outer flora & remains framing reactor perimeter
		{"file": "troncoarvore.png", "pos": Vector2(450, 1080)},
		{"file": "troncoarvorecortado.png", "pos": Vector2(1320, 1125)},
		{"file": "Cogumelo1.png", "pos": Vector2(1060, 255)},
		{"file": "Cogumelo2.png", "pos": Vector2(1160, 265)},
		{"file": "espinhos.png", "pos": Vector2(520, 960)},
		{"file": "Sagueecarne.png", "pos": Vector2(1430, 1080)},
	],
	"mars_experimental.tscn": [
		# Pouso
		{"file": "lata(1).png", "pos": Vector2(1200, 5816)},
		{"file": "latavazando.png", "pos": Vector2(1276, 5840)},
		{"file": "troncoarvore.png", "pos": Vector2(1944, 5640)},
		{"file": "troncoarvorecortado.png", "pos": Vector2(2004, 5552)},
		{"file": "pedra.png", "pos": Vector2(1876, 5620)},
		{"file": "Cogumelo1.png", "pos": Vector2(1924, 5572)},
		{"file": "Cogumelo2.png", "pos": Vector2(2004, 5636)},
		# Memorial do abrigo
		{"file": "Lapide1.png", "pos": Vector2(1148, 4824)},
		{"file": "lapidecruz.png", "pos": Vector2(1224, 4808)},
		{"file": "Lapide2.png", "pos": Vector2(1300, 4832)},
		{"file": "ursofodido.png", "pos": Vector2(1204, 4868)},
		# Depósito do pátio
		{"file": "lata(1).png", "pos": Vector2(1200, 4100)},
		{"file": "latavazando.png", "pos": Vector2(1280, 4128)},
		{"file": "pc_quebrado.png", "pos": Vector2(1156, 4032)},
		{"file": "pedragay5.png", "pos": Vector2(1148, 4144)},
		# Estufa
		{"file": "Cogumelo1.png", "pos": Vector2(1912, 3616)},
		{"file": "Cogumelo2.png", "pos": Vector2(1956, 3640)},
		{"file": "troncoarvorecortado.png", "pos": Vector2(1972, 3576)},
		# Memorial da mina
		{"file": "Lapide1.png", "pos": Vector2(2448, 3368)},
		{"file": "lapidecruz.png", "pos": Vector2(2524, 3344)},
		{"file": "Lapide2.png", "pos": Vector2(2600, 3360)},
		{"file": "espinhos.png", "pos": Vector2(2384, 3352)},
		# Frente de lavra
		{"file": "lata(1).png", "pos": Vector2(1932, 5024)},
		{"file": "latavazando.png", "pos": Vector2(2004, 5056)},
		{"file": "troncoarvore.png", "pos": Vector2(1936, 5100)},
		# Jardim da colônia
		{"file": "Cogumelo1.png", "pos": Vector2(1888, 2260)},
		{"file": "Cogumelo2.png", "pos": Vector2(1956, 2284)},
		{"file": "pedragay10.png", "pos": Vector2(1996, 2232)},
		# Memorial do sinal
		{"file": "Lapide1.png", "pos": Vector2(444, 1948)},
		{"file": "Lapide2.png", "pos": Vector2(520, 1972)},
		{"file": "ursofodidodecapitado.png", "pos": Vector2(464, 2000)},
		# Posto de comunicação
		{"file": "lata(1).png", "pos": Vector2(772, 1660)},
		{"file": "latavazando.png", "pos": Vector2(864, 1724)},
		# Vegetação junto à comporta
		{"file": "troncoarvorecortado.png", "pos": Vector2(1160, 1224)},
		{"file": "Cogumelo1.png", "pos": Vector2(1228, 1236)},
		{"file": "Cogumelo2.png", "pos": Vector2(1196, 1280)},
		# Evacuação
		{"file": "troncoarvorecortado.png", "pos": Vector2(1980, 708)},
		{"file": "pedra.png", "pos": Vector2(1916, 736)},
		{"file": "lata(1).png", "pos": Vector2(1180, 648)},
		{"file": "latavazando.png", "pos": Vector2(1256, 672)},
	],
}


func _initialize() -> void:
	call_deferred("_run")


func _is_safe_pos(pos: Vector2, is_solid: bool, decor: TileMapLayer, logic: TileMapLayer, organic: Dictionary, obstacles: Array[Rect2], guards: Array[Vector2], placed: Array[Dictionary]) -> bool:
	if is_instance_valid(decor) and decor.get_cell_source_id(decor.local_to_map(pos)) != -1:
		return false
	var obs_pad := 72.0 if is_solid else 52.0
	for obs: Rect2 in obstacles:
		if obs.grow(obs_pad).has_point(pos):
			return false
	var guard_dist := 140.0 if is_solid else 110.0
	for g: Vector2 in guards:
		if pos.distance_to(g) < guard_dist:
			return false
	for prev: Dictionary in placed:
		var min_sep := 108.0 if (is_solid and bool(prev.solid)) else (84.0 if (is_solid or bool(prev.solid)) else 64.0)
		if pos.distance_to(prev.pos) < min_sep:
			return false
	if not organic.is_empty():
		if not OrganicArena.contains_circle(organic, pos, 88.0 if is_solid else 72.0):
			return false
	elif is_instance_valid(logic):
		var lc := logic.local_to_map(logic.to_local(pos))
		for dx in range(-2, 3):
			for dy in range(-2, 3):
				if logic.get_cell_source_id(lc + Vector2i(dx, dy)) == -1:
					return false
	return true


func _find_safe_pos(start_pos: Vector2, is_solid: bool, decor: TileMapLayer, logic: TileMapLayer, organic: Dictionary, obstacles: Array[Rect2], guards: Array[Vector2], placed: Array[Dictionary]) -> Vector2:
	if _is_safe_pos(start_pos, is_solid, decor, logic, organic, obstacles, guards, placed):
		return start_pos
	var base_cell := decor.local_to_map(start_pos)
	for radius in range(1, 24):
		for dx in range(-radius, radius + 1):
			for dy in range(-radius, radius + 1):
				if abs(dx) != radius and abs(dy) != radius:
					continue
				var candidate := decor.map_to_local(base_cell + Vector2i(dx, dy))
				if _is_safe_pos(candidate, is_solid, decor, logic, organic, obstacles, guards, placed):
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
		var scene_name := scene_path.get_file()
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
			var sg_margin := 104.0 if int(arena.get("sector_index")) >= 3 else 64.0
			for ch in sg.get_children():
				if ch is Node2D:
					guards.append(ch.position)
					if not organic.is_empty():
						guards.append(OrganicArena.clamp_inside(organic, ch.position, sg_margin))

		for child in props.get_children():
			props.remove_child(child)
			child.queue_free()

		var placed: Array[Dictionary] = []
		var solid_count := 0
		var nudged := 0
		for spec: Dictionary in SCENE_PLANS[scene_name]:
			var fname: String = spec.file
			var target_pos: Vector2 = spec.pos
			var is_solid := fname in SOLID_PROP_FILES
			# Experimental clusters are authored against the painted floor and validated by mars_colony.
			var safe_pos := target_pos if scene_name == "mars_experimental.tscn" else _find_safe_pos(target_pos, is_solid, decor, logic, organic, obstacles, guards, placed)
			if safe_pos != target_pos:
				nudged += 1
			var sp := Sprite2D.new()
			sp.name = _unique_name(props, fname.get_basename())
			sp.texture = load("res://assets/assets-human/" + fname)
			sp.scale = PROP_SCALES.get(fname, Vector2.ONE)
			sp.position = safe_pos
			props.add_child(sp)
			sp.owner = arena
			placed.append({"pos": safe_pos, "solid": is_solid})
			if is_solid:
				solid_count += 1

		var out_pack := PackedScene.new()
		var pack_err := out_pack.pack(arena)
		assert(pack_err == OK)
		var save_err := ResourceSaver.save(out_pack, scene_path)
		assert(save_err == OK)
		print("%s -> curated=%d solid=%d nudged=%d" % [scene_name, placed.size(), solid_count, nudged])
		arena.free()
	quit(0)
