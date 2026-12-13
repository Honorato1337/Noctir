extends "res://scripts/world/arena_layout.gd"

const SEWER_PROPS := preload("res://assets/environment/expedition/sewer_props_32x32.png")
const BOUNDS := Rect2(0, 0, 1024, 2816)

# 7 camaras/galerias de esgoto conectadas (Sul -> Norte)
const ROOMS := [
	Rect2(96, 2320, 832, 432),   # 0: Entrada do esgoto / bueiro (Sul)
	Rect2(320, 2000, 384, 352),  # 1: Galeria inferior (variant 1 -> x=224, variant 2 -> x=448)
	Rect2(96, 1600, 832, 432),   # 2: Camara de drenagem
	Rect2(320, 1280, 384, 352),  # 3: Tunel intermediario (variant 2 -> x=128)
	Rect2(96, 880, 832, 432),    # 4: Camara alagada
	Rect2(320, 480, 384, 432),   # 5: Gargalo antes do guardiao
	Rect2(96, 64, 832, 448),     # 6: Covil do Guardiao (Norte)
]

const COVERS := [
	Rect2(208, 2448, 64, 64), Rect2(752, 2464, 64, 64),
	Rect2(208, 1744, 64, 64), Rect2(752, 1760, 64, 64),
	Rect2(208, 1024, 64, 64), Rect2(752, 1040, 64, 64),
	Rect2(240, 256, 64, 64), Rect2(720, 256, 64, 64),
]

var variant := 0
var rooms: Array = []


func _ready() -> void:
	layout_name = "ESGOTO SUBTERRÂNEO / SETOR %02d" % (variant + 1)
	organic_perimeter = false
	rooms = ROOMS.duplicate()
	if variant == 1:
		rooms[1] = Rect2(224, 2000, 384, 352)
		rooms[3] = Rect2(544, 1280, 320, 352)
		rooms[5] = Rect2(288, 480, 352, 432)
	elif variant == 2:
		rooms[1] = Rect2(448, 2000, 320, 352)
		rooms[3] = Rect2(128, 1280, 320, 352)
		rooms[5] = Rect2(384, 480, 352, 432)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for name_and_point in [["PlayerSpawn", Vector2(512, 2624)], ["Portal", Vector2(512, 2624)], ["BossSpawn", Vector2(512, 192)]]:
		var marker := Marker2D.new()
		marker.name = name_and_point[0]
		marker.position = name_and_point[1]
		add_child(marker)
	var gates := Node2D.new()
	gates.name = "SpawnGates"
	add_child(gates)
	for point: Vector2 in [
		Vector2(160, 2384), Vector2(864, 2384),
		Vector2(160, 1824), Vector2(864, 1824),
		Vector2(160, 1104), Vector2(864, 1104),
		Vector2(160, 352), Vector2(864, 352),
	]:
		var marker := Marker2D.new()
		marker.position = point
		gates.add_child(marker)


func contains(point: Vector2) -> bool:
	for room: Rect2 in rooms:
		if room.has_point(point):
			return true
	return false


func terrain_blocked(point: Vector2, radius: float) -> bool:
	if not contains(point):
		return true
	for index in 8:
		if not contains(point + Vector2.from_angle(index * TAU / 8) * radius):
			return true
	return false


func apply_to(game: Node2D) -> void:
	game.arena = BOUNDS
	game.obstacles.assign(COVERS)
	game.hazards.clear()
	game.portal = $Portal.position
	game.player.teleport_to($PlayerSpawn.position)
	build_navigation(game, navigation, 16)
	build_navigation(game, boss_navigation, 46)
	var old_light := get_node_or_null("ArenaLighting")
	if is_instance_valid(old_light):
		old_light.queue_free()
	var lighting := preload("res://scripts/world/arena_lighting.gd").new()
	lighting.name = "ArenaLighting"
	add_child(lighting)
	lighting.setup_dungeon(game, self)


func build_navigation(_game: Node2D, grid: AStarGrid2D, clearance: float) -> void:
	grid.region = Rect2i(0, 0, 32, 88)
	grid.cell_size = Vector2(32, 32)
	grid.offset = Vector2(16, 16)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for x in 32:
		for y in 88:
			var point := grid.get_point_position(Vector2i(x, y))
			var solid := terrain_blocked(point, clearance)
			for cover: Rect2 in COVERS:
				if cover.grow(clearance).has_point(point):
					solid = true
			grid.set_point_solid(Vector2i(x, y), solid)


func _prop_positions() -> Array[Dictionary]:
	var props: Array[Dictionary] = []
	for i in rooms.size():
		var r: Rect2 = rooms[i]
		# Lanternas enferrujadas nas laterais de cada câmara
		props.append({"pos": Vector2(r.position.x + 28, r.position.y + 44), "cell": Vector2i(0, 1), "lit": Color("ffb266"), "scale": 3.4})
		props.append({"pos": Vector2(r.end.x - 28, r.end.y - 44), "cell": Vector2i(0, 1), "lit": Color("ffb266"), "scale": 3.4})
		# Poças tóxicas, canos vazando, ossadas e grades dentro das câmaras
		if r.size.x >= 700:
			props.append({"pos": Vector2(r.position.x + 120, r.position.y + 84), "cell": Vector2i(2, 1), "lit": Color("64df7c"), "scale": 3.2})
			props.append({"pos": Vector2(r.end.x - 120, r.position.y + 84), "cell": Vector2i(3, 0), "lit": Color("64df7c"), "scale": 2.8})
			props.append({"pos": Vector2(r.position.x + 88, r.end.y - 76), "cell": Vector2i(1, 0), "lit": Color("64df7c"), "scale": 2.6})
			props.append({"pos": Vector2(r.end.x - 96, r.end.y - 72), "cell": Vector2i(4, 0), "lit": Color.TRANSPARENT, "scale": 0.0})
		else:
			props.append({"pos": Vector2(r.get_center().x, r.get_center().y), "cell": Vector2i(0, 0), "lit": Color.TRANSPARENT, "scale": 0.0})
			props.append({"pos": Vector2(r.position.x + 48, r.get_center().y - 40), "cell": Vector2i(1, 1), "lit": Color.TRANSPARENT, "scale": 0.0})
	return props


func light_points() -> Array:
	var result := []
	for p: Dictionary in _prop_positions():
		if p.scale > 0.0:
			result.append({"pos": p.pos, "color": Color(p.lit, 0.72), "scale": p.scale})
	return result


func _draw() -> void:
	draw_rect(BOUNDS.grow(256.0), Color("07080e"))
	for r: Rect2 in rooms:
		draw_rect(r.grow(14.0), Color("1f2638"))
		draw_rect(r.grow(5.0), Color("0b0d14"))
		for corner in [r.position, Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), r.end]:
			draw_circle(corner, 16.0, Color("1f2638"))
			draw_circle(corner, 8.0, Color("0b0d14"))
	var floor_cols := [Color("141822"), Color("181520"), Color("111b1e")]
	for r: Rect2 in rooms:
		draw_rect(r, floor_cols[variant])
		# Canaleta central de lodo com bordas orgânicas e bolhas
		var cx := r.get_center().x
		draw_line(Vector2(cx, r.position.y), Vector2(cx, r.end.y), Color("0c1514"), 44.0)
		draw_line(Vector2(cx, r.position.y), Vector2(cx, r.end.y), Color("163829"), 28.0)
		draw_line(Vector2(cx - 4.0, r.position.y), Vector2(cx - 4.0, r.end.y), Color("286240"), 3.0)
		for y in range(int(r.position.y) + 28, int(r.end.y) - 20, 44):
			draw_circle(Vector2(cx + float((y % 11) - 5), float(y)), 5.0, Color("286240"))
			draw_circle(Vector2(cx + float((y % 11) - 6), float(y - 1)), 2.2, Color("64df7c"))
		# Pedregulhos e desgaste orgânico (sem grade regular)
		for x in range(int(r.position.x) + 32, int(r.end.x) - 24, 68):
			for y in range(int(r.position.y) + 32, int(r.end.y) - 24, 64):
				var jx := float((x * 13 + y * 7) % 24 - 12)
				var jy := float((x * 5 + y * 19) % 24 - 12)
				draw_circle(Vector2(x + jx, y + jy), 4.5, Color("222b3a"))
	# Props decorativos do esgoto
	for p: Dictionary in _prop_positions():
		var c: Vector2i = p.cell
		draw_texture_rect_region(SEWER_PROPS, Rect2(p.pos - Vector2(20, 20), Vector2(40, 40)), Rect2(c.x * 32, c.y * 32, 32, 32))
	# Coberturas 2.5D de pilar úmido com sombra elíptica suave
	for cover: Rect2 in COVERS:
		var base := Vector2(cover.get_center().x, cover.end.y - 2.0)
		draw_circle(base, cover.size.x * 0.44, Color(0.03, 0.04, 0.08, 0.55))
		draw_texture_rect_region(SEWER_PROPS, cover, Rect2(3 * 32, 1 * 32, 32, 32))
	# Alçapão orgânico iluminado de retorno ao cânion no sul (Portal)
	var exit_pos := Vector2(512, 2624)
	draw_circle(exit_pos, 48.0, Color("0d0e1a"))
	draw_circle(exit_pos, 44.0, Color(0.39, 0.87, 0.49, 0.16))
	draw_texture_rect_region(SEWER_PROPS, Rect2(exit_pos - Vector2(36, 36), Vector2(72, 72)), Rect2(4 * 32, 1 * 32, 32, 32))
	draw_arc(exit_pos, 42.0, 0.0, TAU, 32, Color("64df7c"), 2.5)
