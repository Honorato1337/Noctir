extends Node2D
const THEME = preload("res://ui_theme.tres")
const FONT = preload("res://fonts/interface_readable.tres")
const NPC = preload("res://scripts/station/station_npc.gd")
const Dressing = preload("res://scripts/station/station_v2_decor.gd")
const BOUNDS := Rect2(0,0,1152,736)
const SPAWN := Vector2(576,464)
const PARTITIONS := [
	Rect2(400,240,16,144), Rect2(400,544,16,104),
	Rect2(752,320,16,72), Rect2(752,536,16,72),
	Rect2(88,504,172,24)
]
const SOLIDS := [
	Rect2(130,314,92,25), Rect2(274,354,92,24),
	Rect2(868,411,104,21), Rect2(528,145,96,74),
	Rect2(150,546,52,30), Rect2(88,542,46,26),
	Rect2(966,552,80,18), Rect2(996,385,44,16),
	Rect2(272,262,96,38)
] + PARTITIONS
const SERVICES := [
	{"id":"upgrades","title":"BANCADA","name":"ANDREZAM / OFICINA","at":Vector2(176,368),"robot":Vector2(176,296),"color":Color("78fae6"),"hint":"Diagramas, fabricação e melhorias"},
	{"id":"shop","title":"ARMEIRO","name":"M8 / ARMEIRO","at":Vector2(320,400),"robot":Vector2(320,341),"color":Color("b7a5dc"),"hint":"Equipar armas e armadura"},
	{"id":"bar","title":"ÚLTIMO TURNO","name":"ZEKA / BARTENDER","at":Vector2(920,472),"robot":Vector2(920,405),"color":Color("e6b577"),"hint":"Conversas, rumores e memórias da órbita"},
	{"id":"launch","title":"DOCA","name":"FOGUETE","at":Vector2(576,280),"robot":Vector2.ZERO,"color":Color("ffe58a"),"hint":"Destino e dificuldade da próxima run"},
	{"id":"archive","title":"ACERVO","name":"ACERVO DA EXPEDIÇÃO","at":Vector2(176,608),"robot":Vector2.ZERO,"color":Color("8db6c7"),"hint":"Minérios, diagramas, missões e documentos"}
]
const SIGNS := [Vector2(134,274),Vector2(282,248),Vector2(854,315),Vector2(552,86),Vector2(144,499)]

var game: Node2D
var ui: Control
var prompt: Label
var wallet: Label
var use_button: Button
var deck_outline: PackedVector2Array
var badge_clock := 0.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Chamfered octagonal Space Rig layout inspired by Deep Rock Galactic.
	deck_outline = PackedVector2Array([
		Vector2(456, 96), Vector2(696, 96), Vector2(720, 120), Vector2(720, 232),
		Vector2(760, 264), Vector2(768, 320), Vector2(1040, 320), Vector2(1068, 348),
		Vector2(1068, 584), Vector2(1040, 612), Vector2(768, 612), Vector2(740, 652),
		Vector2(412, 652), Vector2(384, 648), Vector2(112, 648), Vector2(84, 620),
		Vector2(84, 268), Vector2(112, 240), Vector2(432, 240), Vector2(432, 120)
	])
	for pair in [[0,0],[1,1],[2,2]]:
		var npc := NPC.new()
		npc.kind = pair[1]
		npc.game = game
		npc.position = SERVICES[pair[0]].robot
		add_child(npc)
	add_child(preload("res://scripts/station/station_counters.gd").new())
	var lighting := preload("res://scripts/world/arena_lighting.gd").new()
	lighting.name = "StationLighting"
	add_child(lighting)
	lighting.setup_station(game, self)
	build_ui()

func nearest_service() -> int:
	if not is_instance_valid(game) or not is_instance_valid(game.player): return -1
	var closest := -1
	var distance := 68.0
	for i in SERVICES.size():
		var next: float = game.player.position.distance_to(SERVICES[i].at)
		if next < distance:
			distance = next
			closest = i
	return closest

func interact() -> void:
	if game.state != "station": return
	var index := nearest_service()
	if index < 0: return
	if SERVICES[index].id == "shop": game.StationServices.armorer(game)
	else: game.open_station_service(SERVICES[index].id)

func blocked(point: Vector2,radius: float) -> bool:
	for offset in [Vector2.ZERO,Vector2.LEFT*radius,Vector2.RIGHT*radius,Vector2.UP*radius,Vector2.DOWN*radius]:
		if not Geometry2D.is_point_in_polygon(point+offset,deck_outline): return true
	return false

func _process(delta: float) -> void:
	ui.visible = game.state == "station"
	if game.state != "station": return
	if is_instance_valid(game.run_rewards) and (game.run_rewards.unseen_archive or game.run_rewards.unseen_workbench):
		badge_clock += delta
		if badge_clock >= 0.45:
			badge_clock = 0.0
			queue_redraw()
	wallet.text = "%s COINS / %s SC" % [game.progression.currency_text("coins"),game.progression.currency_text("space_coins")]
	var service := nearest_service()
	prompt.visible = service >= 0; use_button.visible = service >= 0; use_button.disabled = service < 0
	if service >= 0:
		prompt.text = "[%s] %s" % [game.controls.hint("interact"),SERVICES[service].name]
		prompt.tooltip_text = SERVICES[service].hint
		use_button.text = "ABRIR" if SERVICES[service].id in ["launch","upgrades","archive"] else "CONVERSAR"

func build_ui() -> void:
	var layer := CanvasLayer.new(); layer.layer = 3; add_child(layer)
	ui = Control.new(); ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.theme = THEME; layer.add_child(ui)
	var top := HBoxContainer.new(); top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); top.position = Vector2(20,16); top.offset_right = -20; ui.add_child(top)
	var title := Label.new(); title.text = "ESTAÇÃO / ÚLTIMA ÓRBITA"; title.add_theme_font_size_override("font_size",20); title.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(title)
	wallet = Label.new(); wallet.add_theme_font_size_override("font_size",18); top.add_child(wallet)
	var menu := Button.new(); menu.text = "MENU"; menu.pressed.connect(game.show_menu); top.add_child(menu)
	var footer := HBoxContainer.new()
	footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	footer.offset_top = -48
	footer.offset_bottom = -10
	footer.offset_left = 20
	footer.offset_right = -20
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(footer)
	prompt = Label.new(); prompt.add_theme_font_size_override("font_size",18); prompt.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS; prompt.size_flags_horizontal = Control.SIZE_EXPAND_FILL; footer.add_child(prompt)
	use_button = Button.new(); use_button.custom_minimum_size = Vector2(140,38); use_button.add_theme_font_size_override("font_size",18); use_button.pressed.connect(interact); footer.add_child(use_button)

func label_at(at: Vector2,text: String,color: Color,size: int = 20) -> void:
	draw_string(game.font if game.font != null else FONT,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw_grating(rect: Rect2, col_bg: Color, col_bar: Color) -> void:
	draw_rect(rect, Color("12173d"))
	draw_rect(rect.grow(-2), col_bg)
	for x in range(int(rect.position.x) + 4, int(rect.end.x) - 2, 8):
		draw_rect(Rect2(x, rect.position.y + 2, 3, rect.size.y - 4), col_bar)

func _draw_hazard_bar(at: Vector2, width: int, height: int = 6) -> void:
	draw_rect(Rect2(at, Vector2(width, height)), Color("12173d"))
	for x in range(0, width - 6, 14):
		draw_rect(Rect2(at + Vector2(x + 2, 1), Vector2(7, height - 2)), Color("e89a42"))

func _draw() -> void:
	# 1. Outer orbital backdrop: deep space, pixel stars, distant ringed planet & exterior trusses.
	for index in 64:
		var at := Vector2(posmod(index*113,1216)-32,posmod(index*281,800)-32)
		var star_col := Color("78fae6") if index % 11 == 0 else (Color("485880") if index % 4 == 0 else Color("232e4a"))
		draw_rect(Rect2(at, Vector2.ONE * (3 if index % 13 == 0 else 2)), star_col)
	# Distant planet top-right in deep space
	draw_circle(Vector2(960, 140), 54, Color("19162e"))
	draw_circle(Vector2(954, 134), 46, Color("4a2834"))
	draw_arc(Vector2(960, 140), 74, -0.35, PI + 0.35, 24, Color("76526a"), 3.0)
	# Heavy exterior Space Rig structural trusses & engine pods outside hull
	for strut: Rect2 in [
		Rect2(360, 142, 76, 26), Rect2(716, 142, 76, 26),
		Rect2(44, 340, 44, 160), Rect2(1064, 380, 44, 160),
		Rect2(440, 650, 72, 42), Rect2(640, 650, 72, 42)
	]:
		draw_rect(strut, Color("12173d"))
		draw_rect(strut.grow(-4), Color("283047"))
		draw_rect(Rect2(strut.position + Vector2(6, 6), Vector2(strut.size.x - 12, 4)), Color("4b557c"))
	# Glow nozzles on Space Rig rear thrusters
	for tx in [456, 488, 656, 688]:
		draw_rect(Rect2(tx, 688, 16, 8), Color("44cee3"))

	if deck_outline.is_empty(): return
	var rim := deck_outline.duplicate()
	rim.append(deck_outline[0])
	draw_polyline(rim, Color("12173d"), 28)
	draw_polyline(rim, Color("53608a"), 12)
	draw_colored_polygon(deck_outline, Color("242d42"))

	# 2. Functional Space Rig modules & floor zones
	# Forge & Armory bay (NW)
	draw_rect(Rect2(98, 264, 298, 228), Color("2b354d"))
	_draw_hazard_bar(Vector2(114, 296), 124, 6)
	# Archive bay (SW)
	draw_rect(Rect2(98, 532, 298, 102), Color("203748"))
	# Abyss Bar (E) — warm tavern deck & rug
	draw_rect(Rect2(776, 346, 274, 244), Color("3c2632"))
	draw_rect(Rect2(842, 434, 148, 72), Color("582c3a"))
	draw_rect(Rect2(848, 440, 136, 60), Color("703846"))
	# Drop-Pod / Rocket Launch Bay (N)
	draw_rect(Rect2(446, 122, 260, 114), Color("2d3448"))
	_draw_hazard_bar(Vector2(464, 128), 224, 6)

	# 3. Central Octagonal Space Rig Concourse & Metal Grating Walkways
	var oct := PackedVector2Array([
		Vector2(520, 346), Vector2(632, 346), Vector2(688, 402), Vector2(688, 526),
		Vector2(632, 582), Vector2(520, 582), Vector2(464, 526), Vector2(464, 402)
	])
	var oct_rim := oct.duplicate(); oct_rim.append(oct[0])
	draw_colored_polygon(oct, Color("2d3852"))
	draw_polyline(oct_rim, Color("4a5a7f"), 4.0)
	draw_circle(SPAWN, 48.0, Color("20283d"))
	draw_arc(SPAWN, 48.0, 0.0, TAU, 24, Color("e89a42"), 3.0)
	draw_arc(SPAWN, 34.0, 0.0, TAU, 16, Color("44cee3"), 2.0)

	# Industrial grating walkways linking hub to Launch Bay, Workshop & Abyss Bar
	_draw_grating(Rect2(536, 250, 80, 96), Color("1e2638"), Color("3c4868"))
	_draw_grating(Rect2(396, 434, 68, 60), Color("1e2638"), Color("3c4868"))
	_draw_grating(Rect2(688, 434, 88, 60), Color("1e2638"), Color("3c4868"))

	# Subtle floor plate seams
	for y in [310,438,566]:
		for x in [128,252,448,576,704]:
			if Geometry2D.is_point_in_polygon(Vector2(x+52,y),deck_outline):
				draw_rect(Rect2(x,y,42,2),Color("354362"))
	for wall_rect: Rect2 in PARTITIONS:
		if wall_rect.size.y > wall_rect.size.x:
			Dressing.partition(self,wall_rect)
	# Guide floor beacons from plaza toward Launch Bay
	for y in range(296, 396, 24):
		draw_rect(Rect2(572, y, 8, 8), Color("ffe58a") if (y / 24) % 2 == 0 else Color("44cee3"))
	# Airlock threshold sills into West Workshop and East Abyss Bar
	for x in [400,752]:
		draw_rect(Rect2(x,452,16,5),Color("e89a42"))
		draw_rect(Rect2(x,470,16,5),Color("e89a42"))
	Dressing.world(self)
	var unseen_wb: bool = is_instance_valid(game) and is_instance_valid(game.run_rewards) and game.run_rewards.unseen_workbench
	var unseen_arc: bool = is_instance_valid(game) and is_instance_valid(game.run_rewards) and game.run_rewards.unseen_archive
	var pulse_alt := int(Time.get_ticks_msec() / 450) % 2 == 0
	for index in SERVICES.size():
		var service: Dictionary = SERVICES[index]
		label_at(SIGNS[index],service.title,service.color,16)
		if (service.id == "upgrades" and unseen_wb) or (service.id == "archive" and unseen_arc):
			var pill := Rect2(SIGNS[index] + Vector2(88, -17), Vector2(68, 20))
			var badge_col := Color("ffe58a") if pulse_alt else Color("78fae6")
			draw_rect(pill, Color("10172b"))
			draw_rect(pill, badge_col, false, 2.0)
			label_at(pill.position + Vector2(6, 15), "! NOVO", badge_col, 13)
