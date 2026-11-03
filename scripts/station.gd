extends Node2D

const THEME = preload("res://ui_theme.tres")
const FONT = preload("res://fonts/w95fa/W95F.otf")
const RobotArt = preload("res://scripts/station_robot_art.gd")
const Vehicles = preload("res://scripts/expedition_vehicles.gd")
const Decor = preload("res://scripts/station_visuals.gd")
const BOUNDS := Rect2(0,0,1280,960)
const SPAWN := Vector2(640,500)
const ROOMS := [Rect2(128,144,432,304),Rect2(720,144,432,304),Rect2(96,608,464,304),Rect2(720,608,464,304),Rect2(400,352,480,320),Rect2(480,256,320,112),Rect2(480,656,320,112)]
const SOLIDS := [Rect2(248,280,192,40),Rect2(840,280,192,40),Rect2(208,740,224,40),Rect2(896,652,144,144),Rect2(596,404,88,40)]
const SERVICES := [
	{"id":"upgrades","title":"01 / OFICINA","name":"ANDR-É / FERREIRO","at":Vector2(344,384),"robot":Vector2(344,246),"color":Color("8dc7ad"),"hint":"Personagem e equipamentos"},
	{"id":"shop","title":"02 / ARSENAL","name":"M-8 / INTENDENTE","at":Vector2(936,384),"robot":Vector2(936,246),"color":Color("b7a5dc"),"hint":"Classes, armas e passivas"},
	{"id":"bar","title":"03 / ÚLTIMO TURNO","name":"ZÉ-K / BARTENDER","at":Vector2(320,832),"robot":Vector2(320,704),"color":Color("e6b577"),"hint":"Histórias, rumores e um brinde"},
	{"id":"launch","title":"04 / DOCA","name":"FOGUETE","at":Vector2(968,848),"robot":Vector2(968,724),"color":Color("85c9db"),"hint":"Destino, depois dificuldade"}
]
var game: Node2D
var ui: Control
var prompt: Label
var wallet: Label
var use_button: Button
var clock := 0.0
var redraw_clock := 0.0
var floor_polygons: Array[PackedVector2Array] = []

func _ready() -> void:
	for room: Rect2 in ROOMS: floor_polygons.append(outline(room))
	build_ui()

static func outline(rect: Rect2, inset: float = 0) -> PackedVector2Array:
	var r := rect.grow(inset)
	var c := 28.0
	return PackedVector2Array([r.position+Vector2(c,0),Vector2(r.end.x-c,r.position.y),Vector2(r.end.x,r.position.y+c),r.end-Vector2(0,c),r.end-Vector2(c,0),Vector2(r.position.x+c,r.end.y),Vector2(r.position.x,r.end.y-c),r.position+Vector2(0,c)])

func nearest_service() -> int:
	if not is_instance_valid(game) or not is_instance_valid(game.player): return -1
	for i in SERVICES.size():
		if game.player.position.distance_to(SERVICES[i].at) < 118: return i
	return -1

func interact() -> void:
	if game.state != "station": return
	var index := nearest_service()
	if index >= 0: game.open_station_service(SERVICES[index].id)

func blocked(point: Vector2, radius: float) -> bool:
	for offset in [Vector2.ZERO,Vector2.LEFT*radius,Vector2.RIGHT*radius,Vector2.UP*radius,Vector2.DOWN*radius]:
		var on_floor := false
		for polygon: PackedVector2Array in floor_polygons:
			if Geometry2D.is_point_in_polygon(point+offset,polygon): on_floor = true; break
		if not on_floor: return true
	return false

func _process(delta: float) -> void:
	if not is_instance_valid(game): return
	ui.visible = game.state == "station"
	if game.state != "station": return
	clock += delta
	redraw_clock += delta
	if redraw_clock > 0.1: redraw_clock = 0; queue_redraw()
	wallet.text = "%s COINS  /  %s SC" % [game.progression.currency_text("coins"),game.progression.currency_text("space_coins")]
	var service := nearest_service()
	use_button.disabled = service < 0
	prompt.visible = service >= 0
	use_button.visible = service >= 0
	prompt.text = ""
	if service >= 0:
		prompt.text = "[%s] %s" % [game.controls.hint("interact"),SERVICES[service].name]
		prompt.tooltip_text = SERVICES[service].hint
		use_button.text = "DESTINOS" if SERVICES[service].id == "launch" else "CONVERSAR"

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
	var chrome := StyleBoxFlat.new()
	chrome.bg_color = Color("0a111c")
	chrome.border_color = Color("3e5967")
	chrome.set_border_width_all(2)
	chrome.content_margin_left = 18
	chrome.content_margin_right = 18
	chrome.content_margin_top = 8
	chrome.content_margin_bottom = 8
	top.add_theme_stylebox_override("panel",chrome)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_bottom = 54
	ui.add_child(top)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",20)
	top.add_child(row)
	var title := Label.new()
	title.text = "ESTAÇÃO ORBITAL"
	title.add_theme_font_size_override("font_size",20)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)
	wallet = Label.new()
	wallet.add_theme_font_size_override("font_size",20)
	row.add_child(wallet)
	var menu := Button.new()
	menu.text = "MENU"
	menu.pressed.connect(game.show_menu)
	row.add_child(menu)
	var bottom := PanelContainer.new()
	bottom.add_theme_stylebox_override("panel",chrome)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -100
	ui.add_child(bottom)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",8)
	bottom.add_child(box)
	var shortcuts := HBoxContainer.new()
	shortcuts.add_theme_constant_override("separation",8)
	box.add_child(shortcuts)
	for spec in [["F1  DOCA","launch"],["F2  ARSENAL","shop"],["F3  OFICINA","upgrades"],["F4  BAR","bar"]]:
		var button := Button.new()
		button.text = spec[0]
		button.icon = Decor.icon(spec[1])
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width",32)
		button.add_theme_font_size_override("font_size",18)
		button.custom_minimum_size.y = 38
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(game.open_station_service.bind(spec[1]))
		shortcuts.add_child(button)
	var footer := HBoxContainer.new()
	box.add_child(footer)
	prompt = Label.new()
	prompt.add_theme_font_size_override("font_size",18)
	prompt.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	prompt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(prompt)
	use_button = Button.new()
	use_button.custom_minimum_size = Vector2(160,38)
	use_button.add_theme_font_size_override("font_size",18)
	use_button.pressed.connect(interact)
	footer.add_child(use_button)

func label_at(at: Vector2, text: String, color: Color, size: int = 20) -> void:
	var font: Font = game.font if is_instance_valid(game) and game.font != null else FONT
	draw_string(font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func slab(rect: Rect2, color: Color) -> void:
	draw_rect(rect.grow(3),Color("151b29"))
	draw_rect(rect,color)
	draw_rect(Rect2(rect.position,Vector2(rect.size.x,4)),color.lightened(0.25))

func _draw() -> void:
	# Layered pixel geometry; no lights, shaders or per-frame particle systems.
	for i in 72:
		var at := Vector2(posmod(i*277,1280),posmod(i*151,960))
		draw_rect(Rect2(at,Vector2(2,2)),Color("465568"))
	Decor.backdrop(self)
	for room: Rect2 in ROOMS:
		draw_colored_polygon(outline(Rect2(room.position+Vector2(0,20),room.size),22),Color("0c121e"))
		draw_colored_polygon(outline(room,18),Color("262c3b"))
		draw_colored_polygon(outline(room,10),Color("82869b"))
		draw_colored_polygon(outline(room,5),Color("343b50"))
	for index in ROOMS.size():
		var room: Rect2 = ROOMS[index]
		var floor_color := Color("303b49")
		if index < 4: floor_color = SERVICES[index].color.darkened(0.76)
		draw_colored_polygon(outline(room),floor_color)
		for y in range(int(room.position.y)+64,int(room.end.y)-24,64):
			for x in range(int(room.position.x)+64,int(room.end.x)-24,64):
				draw_rect(Rect2(x,y,56,1),floor_color.lightened(0.045))
				draw_rect(Rect2(x,y,1,56),floor_color.darkened(0.08))
		draw_line(room.position+Vector2(42,10),Vector2(room.end.x-42,room.position.y+10),Color("171f2c"),8)
		if index < 4:
			var accent: Color = SERVICES[index].color
			draw_rect(Rect2(room.position+Vector2(44,12),Vector2(room.size.x-88,4)),accent)
			draw_rect(Rect2(room.position+Vector2(44,17),Vector2(room.size.x-88,5)),Color(accent,0.12))
			Decor.sign(self,room.position+Vector2(56,52),SERVICES[index].id,accent)
			label_at(room.position+Vector2(96,58),["OFICINA","ARSENAL","BAR","DOCA"][index],accent,20)
	Decor.viewports(self)
	for at in [Vector2(440,400),Vector2(744,400),Vector2(440,612),Vector2(744,612)]:
		draw_rect(Rect2(at,Vector2(96,48)),Color("141e2a"))
		for step in 6:
			draw_rect(Rect2(at+Vector2(0,step*8),Vector2(96,5)),Color("535d70"))
			draw_rect(Rect2(at+Vector2(6,step*8+1),Vector2(84,1)),Color("8a93a1"))
		for side in [0,92]: draw_rect(Rect2(at+Vector2(side,0),Vector2(4,48)),Color("d6ab68"))
	slab(Rect2(512,270,256,62),Color("182c40"))
	draw_circle(Vector2(643,301),23,Color("617987"))
	draw_arc(Vector2(643,301),27,0.2,2.6,16,Color("8dbfc2"),2)
	for x in range(524,760,48): draw_rect(Rect2(x,270,4,62),Color("667b8d"))
	Decor.hub(self)
	for service: Dictionary in SERVICES:
		var direction := Vector2(640,520).direction_to(service.at)
		for i in 3:
			var at := Vector2(640,520)+direction*(122+i*22)
			draw_rect(Rect2(at.snapped(Vector2(2,2)),Vector2(5,5)),service.color.darkened(0.15))
	for rect in [Rect2(148,356,48,52),Rect2(1084,336,40,60),Rect2(128,820,64,34),Rect2(1100,820,48,46)]:
		slab(rect,Color("535c71"))
		for i in 3: draw_rect(Rect2(rect.position+Vector2(8,12+i*8),Vector2(rect.size.x-16,2)),Color("303c4d"))
	for solid: Rect2 in SOLIDS:
		slab(solid,Color("65667c"))
		draw_rect(Rect2(solid.position+Vector2(6,10),solid.size-Vector2(12,14)),Color("293443"))
	# Furnace and tools; cargo rack; bottles, stools, rug and a little radio.
	slab(Rect2(168,246,48,70),Color("4d5c65"))
	draw_rect(Rect2(178,254,28,28),Color("d18b60"))
	draw_rect(Rect2(184,258,16,18),Color("ffd69a"))
	for i in 5: draw_line(Vector2(450+i*13,242),Vector2(450+i*13,274+i%2*8),Color("abb5c5"),3)
	draw_colored_polygon(PackedVector2Array([Vector2(306,289),Vector2(380,289),Vector2(364,302),Vector2(350,302),Vector2(350,314),Vector2(334,314),Vector2(334,302),Vector2(314,302)]),Color("9196a6"))
	for i in 4:
		var at := Vector2(1056,246+i*20)
		draw_rect(Rect2(at,Vector2(60,3)),Color("111b2a"))
		draw_rect(Rect2(at+Vector2(4,-8),Vector2(28+i*5,5)),Color("a3acc4"))
		draw_rect(Rect2(at+Vector2(12,-4),Vector2(4,9)),Color("88799f"))
	draw_rect(Rect2(220,798,210,78),Color("5e4647"))
	draw_rect(Rect2(228,806,194,62),Color("795b51"),false,2)
	for i in 7:
		var at := Vector2(140+i*20,682)
		draw_rect(Rect2(at,Vector2(9,20)),Color("64897e") if i%2 else Color("b18a66"))
		draw_rect(Rect2(at+Vector2(3,-6),Vector2(3,7)),Color("c0c2b8"))
	for x in [240,320,400]: slab(Rect2(x-12,786,24,18),Color("9d7862"))
	slab(Rect2(456,686,52,32),Color("6b5a5c"))
	for i in 5: draw_rect(Rect2(462+i*6,694,3,12),Color("292f3d"))
	for at in [Vector2(184,420),Vector2(1100,402),Vector2(168,878),Vector2(1100,878)]:
		draw_rect(Rect2(at,Vector2(28,12)),Color("69534e"))
		for x in [3,22]: draw_rect(Rect2(at+Vector2(x,3),Vector2(3,3)),Color("b09c83"))
	for i in 3: draw_robot(SERVICES[i].robot,i,SERVICES[i].color)
	Decor.lived_in(self)
	Decor.dock(self)
	for i in 9: draw_rect(Rect2(872+i*22,802,12,5),Color("b79c68"))
	Vehicles.draw_vehicle(self,"rocket",Vector2(968,714),Vector2(192,192),0)
	for at in [Vector2(410,472),Vector2(866,472),Vector2(410,574),Vector2(866,574)]:
		draw_rect(Rect2(at-Vector2(4,4),Vector2(12,12)),Color("293345"))
		draw_rect(Rect2(at,Vector2(4,4)),Color("e3c48e"))

func draw_robot(at: Vector2, kind: int, accent: Color) -> void:
	RobotArt.draw(self,at,kind,accent,clock)
