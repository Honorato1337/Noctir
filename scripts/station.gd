extends Node2D

const THEME = preload("res://ui_theme.tres")
const FONT = preload("res://fonts/w95fa/W95F.otf")
const BOUNDS := Rect2(64, 96, 1792, 1216)
const SPAWN := Vector2(960, 688)
const ROOMS := [Rect2(128,192,448,352), Rect2(1344,192,448,352), Rect2(128,912,544,320), Rect2(1152,912,640,320), Rect2(640,448,640,416), Rect2(512,448,896,96), Rect2(896,832,128,256), Rect2(576,1008,704,96)]
const SOLIDS := [Rect2(240,344,224,48), Rect2(1472,344,224,48), Rect2(240,1064,288,48), Rect2(1432,936,160,128), Rect2(688,580,64,96), Rect2(1168,700,64,96)]
const SERVICES := [
	{"id":"upgrades", "title":"OFICINA", "name":"SOLDA / K-04", "at":Vector2(352,432), "robot":Vector2(352,310), "color":Color("81cabd"), "hint":"Atributos e habilidades"},
	{"id":"shop", "title":"SUPRIMENTOS", "name":"ESTOQUE / M-8", "at":Vector2(1576,432), "robot":Vector2(1576,310), "color":Color("b9a5df"), "hint":"Armas e equipamentos"},
	{"id":"bar", "title":"BAR DO ULTIMO TURNO", "name":"DOSADOR / B-AR", "at":Vector2(384,1168), "robot":Vector2(384,1030), "color":Color("e7b572"), "hint":"Uma conversa antes de partir"},
	{"id":"launch", "title":"DOCA DE EXPEDICAO", "name":"FOGUETE", "at":Vector2(1512,1152), "robot":Vector2(1512,996), "color":Color("80bfda"), "hint":"Escolher dificuldade e embarcar"}
]
var game: Node2D
var ui: Control
var prompt: Label
var wallet: Label
var use_button: Button
var clock := 0.0
var redraw_clock := 0.0

func _ready() -> void:
	build_ui()

func nearest_service() -> int:
	if not is_instance_valid(game) or not is_instance_valid(game.player): return -1
	for i in SERVICES.size():
		if game.player.position.distance_to(SERVICES[i].at) < 125: return i
	return -1

func interact() -> void:
	if game.state != "station": return
	var index := nearest_service()
	if index >= 0: game.open_station_service(SERVICES[index].id)

func blocked(point: Vector2, radius: float) -> bool:
	for offset in [Vector2.ZERO, Vector2.LEFT*radius, Vector2.RIGHT*radius, Vector2.UP*radius, Vector2.DOWN*radius]:
		var on_floor := false
		for room: Rect2 in ROOMS:
			if room.has_point(point + offset): on_floor = true; break
		if not on_floor: return true
	return false

func _process(delta: float) -> void:
	if not is_instance_valid(game): return
	ui.visible = game.state == "station"
	if game.state != "station": return
	clock += delta
	redraw_clock += delta
	if redraw_clock > 0.15:
		redraw_clock = 0
		queue_redraw()
	wallet.text = "COINS %d   /   SPACECOIN %d" % [game.progression.coins, game.progression.space_coins]
	var service := nearest_service()
	use_button.disabled = service < 0
	if service >= 0:
		prompt.text = "[%s] %s / %s" % [game.controls.hint("interact"), SERVICES[service].name, SERVICES[service].hint]
		use_button.text = "EMBARCAR" if SERVICES[service].id == "launch" else "CONVERSAR"
	else:
		prompt.text = "OFICINA e SUPRIMENTOS: norte  /  BAR e FOGUETE: sul"
		use_button.text = "APROXIME-SE"

func build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 3
	add_child(layer)
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.theme = THEME
	layer.add_child(ui)
	var top := PanelContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_bottom = 76
	ui.add_child(top)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	top.add_child(row)
	var title := Label.new()
	title.text = "ESTACAO / ULTIMA ORBITA\nSETOR HABITAVEL / ENERGIA DE EMERGENCIA"
	title.add_theme_font_size_override("font_size", 20)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)
	wallet = Label.new()
	wallet.add_theme_font_size_override("font_size", 20)
	row.add_child(wallet)
	var menu := Button.new()
	menu.text = "MENU"
	menu.pressed.connect(game.show_menu)
	row.add_child(menu)
	var bottom := PanelContainer.new()
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -78
	ui.add_child(bottom)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 18)
	bottom.add_child(footer)
	prompt = Label.new()
	prompt.add_theme_font_size_override("font_size", 20)
	prompt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	footer.add_child(prompt)
	use_button = Button.new()
	use_button.custom_minimum_size = Vector2(180, 48)
	use_button.pressed.connect(interact)
	footer.add_child(use_button)

func label_at(at: Vector2, text: String, color: Color, size: int = 22) -> void:
	draw_string(FONT, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func _draw() -> void:
	# The structure is deliberately code-native pixel art: original character
	# sprites and font remain untouched, and no high-resolution bitmap is stretched.
	for i in 180:
		var at := Vector2(posmod(i*277, 2048), posmod(i*151, 1440))
		draw_rect(Rect2(at, Vector2(2,2)), Color("384052"))
	for room: Rect2 in ROOMS:
		draw_rect(room.grow(18), Color("141420"))
		draw_rect(room.grow(12), Color("393344"))
		draw_rect(room.grow(6), Color("646075"))
	for room: Rect2 in ROOMS:
		draw_rect(room, Color("343847"))
		for y in range(int(room.position.y), int(room.end.y), 32):
			for x in range(int(room.position.x), int(room.end.x), 32):
				var cell := Rect2(x+2,y+2,28,28)
				draw_rect(cell, Color("3c4050") if posmod(x*7+y*3,5) < 3 else Color("383b49"))
				if posmod(x*11+y*7,13) == 0:
					draw_rect(Rect2(x+8,y+12,12,2),Color("69616a"))
				if posmod(x*3+y*11,19) == 0:
					draw_rect(Rect2(x+6,y+6,16,10),Color("4d3d43"))
	# Broken conduits, bolts, puddles and cables are decoration, not extra hazards.
	for at in [Vector2(172,236), Vector2(1380,240), Vector2(174,944)]:
		draw_rect(Rect2(at,Vector2(120,8)),Color("73627b"))
		draw_rect(Rect2(at+Vector2(48,0),Vector2(12,8)),Color("252530"))
		draw_line(at+Vector2(54,8),at+Vector2(68,32),Color("b88969"),2)
	for i in 24:
		var at := Vector2(800+posmod(i*127,368), 560+posmod(i*83,224))
		if i % 3 == 0: draw_rect(Rect2(at,Vector2(8,4)),Color("655558"))
	# Salvaged rooms: floor cracks, missing wall panels, oil and exposed wiring.
	for at in [Vector2(158,470),Vector2(1700,470),Vector2(164,1148),Vector2(1720,1160),Vector2(1060,808)]:
		draw_colored_polygon(PackedVector2Array([at,at+Vector2(36,-8),at+Vector2(62,4),at+Vector2(46,20),at+Vector2(10,24)]),Color("292d39"))
		draw_polyline(PackedVector2Array([at+Vector2(-12,-32),at+Vector2(6,-20),at+Vector2(0,-8),at+Vector2(18,4)]),Color("22232e"),3)
		for j in 4:
			draw_rect(Rect2(at+Vector2(j*12-8,32+posmod(j*7,16)),Vector2(6,4)),Color("76646b"))
	for at in [Vector2(464,202),Vector2(1370,202),Vector2(592,922)]:
		draw_rect(Rect2(at,Vector2(64,22)),Color("191b29"))
		for j in 4:
			var origin: Vector2 = at+Vector2(12+j*10,6)
			draw_polyline(PackedVector2Array([origin,origin+Vector2(0,22+j*3),origin+Vector2(12,32+j*3)]),Color("87645d"),2)
	# Room-specific fittings: tool board, stock shelves and bottle silhouettes.
	draw_rect(Rect2(160,272,48,96),Color("242735"))
	for i in 3:
		draw_line(Vector2(174+i*10,282),Vector2(174+i*10,320+i*8),Color("9ca9bf"),4)
	for i in 3:
		var shelf := Vector2(1712,284+i*50)
		draw_rect(Rect2(shelf,Vector2(48,6)),Color("848397"))
		draw_rect(Rect2(shelf-Vector2(0,22),Vector2(18,20)),Color("67617b"))
		draw_rect(Rect2(shelf+Vector2(24,-18),Vector2(18,16)),Color("657f86"))
	for i in 7:
		var bottle := Vector2(160+i*18,970)
		draw_rect(Rect2(bottle,Vector2(8,20)),Color("687b7b"))
		draw_rect(Rect2(bottle+Vector2(2,-6),Vector2(4,6)),Color("9ca3aa"))
	label_at(Vector2(160,1198),"CAFE: FORA DE SERVICO",Color("ae8960"),16)
	label_at(Vector2(772,614), "ULTIMA ORBITA", Color("8b8496"), 30)
	label_at(Vector2(822,648), "NINGUEM FICOU. NOS FICAMOS.", Color("797c88"), 16)
	# Distant observation window and a damaged shutter.
	draw_rect(Rect2(824,452,272,44),Color("171e31"))
	for x in range(832,1090,64): draw_rect(Rect2(x,452,4,44),Color("7e7990"))
	draw_rect(Rect2(1016,452,76,40),Color("484554"))
	for solid: Rect2 in SOLIDS:
		draw_rect(solid.grow(4),Color("171522"))
		draw_rect(solid,Color("565567"))
		draw_rect(Rect2(solid.position+Vector2(4,4),Vector2(solid.size.x-8,8)),Color("9697b4"))
		draw_rect(Rect2(solid.position+Vector2(8,18),Vector2(solid.size.x-16,solid.size.y-24)),Color("30313f"))
	for i in 3:
		var service: Dictionary = SERVICES[i]
		label_at(service.robot+Vector2(-184,-76),service.title,service.color)
		label_at(service.robot+Vector2(-104,-48),service.name,Color("a3a3b9"),18)
		draw_robot(service.robot, i, service.color)
		var counter: Rect2 = SOLIDS[i]
		for j in 3:
			draw_rect(Rect2(counter.position+Vector2(22+j*48,12),Vector2(26,14)),service.color.darkened(0.35))
		# Local ceiling lights: occasional dimming, no full-screen flashing.
		var light: Color = service.color.darkened(0.4 if int(clock*2+i)%7 == 0 else 0.12)
		draw_rect(Rect2(service.robot+Vector2(-76,-126),Vector2(152,4)),light)
	label_at(Vector2(1232,952),"DOCA / EXPEDICAO",Color("80bfda"))
	draw_rocket(Vector2(1512,1008))
	label_at(Vector2(1360,1200),"[E] PREPARAR EMBARQUE",Color("b7cad6"),20)
	for at in [Vector2(600,476), Vector2(1296,476), Vector2(944,960)]:
		for i in 6: draw_rect(Rect2(at+Vector2(i*8,0),Vector2(4,24)),Color("ae8960"))

func draw_robot(at: Vector2, kind: int, accent: Color) -> void:
	draw_set_transform(at,0,Vector2(2,2))
	draw_rect(Rect2(-16,-10,32,24),Color("151824"))
	draw_rect(Rect2(-14,-8,28,20),Color("aeb5d9"))
	draw_rect(Rect2(-11,-6,22,12),Color("292940"))
	draw_rect(Rect2(-9,-4,18,7),accent)
	draw_rect(Rect2(-10,14,20,20),Color("161b2c"))
	draw_rect(Rect2(-8,14,16,16),Color("aeb5d9"))
	draw_rect(Rect2(-4,18,8,6),accent.darkened(0.25))
	if kind == 0:
		# Repair unit: square head, mismatched eye, welding arm and tread base.
		draw_rect(Rect2(-9,-4,6,7),Color("e9bc7a"))
		draw_rect(Rect2(-16,30,32,7),Color("24253a"))
		draw_line(Vector2(-10,18),Vector2(-22,28),Color("c1c9e6"),4)
		draw_line(Vector2(-22,28),Vector2(-22,16),accent,3)
		draw_rect(Rect2(-2,-18,4,8),Color("838bae"))
	elif kind == 1:
		# Merchant: tall antenna, wide visor, inventory crate and one wheel.
		draw_rect(Rect2(-2,30,7,10),Color("25253d"))
		draw_line(Vector2(0,-10),Vector2(0,-22),Color("aeb5d9"),2)
		draw_rect(Rect2(-3,-24,6,4),accent)
		draw_rect(Rect2(14,16,12,16),Color("64637c"))
		draw_rect(Rect2(16,18,8,4),accent)
	else:
		# Bartender: single round eye, bow tie, extra serving arm and cup.
		draw_rect(Rect2(-7,-4,14,7),Color("161c2c"))
		draw_rect(Rect2(-3,-4,6,6),accent)
		draw_rect(Rect2(-6,14,12,4),Color("cc8180"))
		for side in [-1,1]:
			draw_line(Vector2(side*8,20),Vector2(side*24,14),Color("bac4df"),3)
			draw_rect(Rect2(side*24-3,6,6,8),accent)
		draw_rect(Rect2(-12,30,8,5),Color("25253d"))
		draw_rect(Rect2(4,30,8,5),Color("25253d"))
	draw_set_transform(Vector2.ZERO)

func draw_rocket(at: Vector2) -> void:
	draw_set_transform(at,0,Vector2(2,2))
	draw_colored_polygon(PackedVector2Array([Vector2(0,-52),Vector2(24,-22),Vector2(24,24),Vector2(36,42),Vector2(16,42),Vector2(12,32),Vector2(-12,32),Vector2(-16,42),Vector2(-36,42),Vector2(-24,24),Vector2(-24,-22)]),Color("1b1c2c"))
	draw_rect(Rect2(-20,-20,40,50),Color("aeb8d6"))
	draw_colored_polygon(PackedVector2Array([Vector2(0,-46),Vector2(20,-20),Vector2(-20,-20)]),Color("c1cbe1"))
	draw_rect(Rect2(-12,-12,24,22),Color("383c5d"))
	draw_rect(Rect2(-9,-9,18,16),Color("5696a9"))
	draw_rect(Rect2(-20,18,40,8),Color("716688"))
	draw_rect(Rect2(-10,32,20,8),Color("665467"))
	draw_set_transform(Vector2.ZERO)
