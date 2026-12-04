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
	{"id":"upgrades","title":"BANCADA","name":"BANCADA DE FABRICAÇÃO","at":Vector2(176,368),"robot":Vector2.ZERO,"color":Color("a5c7c7"),"hint":"Diagramas, fabricação e melhorias"},
	{"id":"shop","title":"ARMEIRO","name":"M-8 / ARMEIRO","at":Vector2(320,400),"robot":Vector2(320,341),"color":Color("b7a5dc"),"hint":"Equipar armas e armadura"},
	{"id":"bar","title":"ÚLTIMO TURNO","name":"ZÉ-K / BARTENDER","at":Vector2(920,472),"robot":Vector2(920,405),"color":Color("e6b577"),"hint":"Conversas, rumores e memórias da órbita"},
	{"id":"launch","title":"DOCA","name":"FOGUETE","at":Vector2(576,280),"robot":Vector2.ZERO,"color":Color("85c9db"),"hint":"Destino e dificuldade da próxima run"},
	{"id":"archive","title":"ACERVO","name":"ACERVO DA EXPEDIÇÃO","at":Vector2(176,608),"robot":Vector2.ZERO,"color":Color("8db6c7"),"hint":"Minérios, diagramas, missões e documentos"}
]
const SIGNS := [Vector2(134,279),Vector2(282,248),Vector2(854,315),Vector2(552,88),Vector2(144,499)]

var game: Node2D
var ui: Control
var prompt: Label
var wallet: Label
var use_button: Button
var deck_outline: PackedVector2Array

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	deck_outline = PackedVector2Array([
		Vector2(456,96),Vector2(696,96),Vector2(712,112),Vector2(712,240),
		Vector2(752,240),Vector2(768,256),Vector2(768,320),Vector2(1048,320),
		Vector2(1064,336),Vector2(1064,592),Vector2(1048,608),Vector2(768,608),
		Vector2(768,632),Vector2(752,648),Vector2(104,648),Vector2(88,632),
		Vector2(88,256),Vector2(104,240),Vector2(440,240),Vector2(440,112)
	])
	for pair in [[1,1],[2,2]]:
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

func _process(_delta: float) -> void:
	ui.visible = game.state == "station"
	if game.state != "station": return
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
func _draw() -> void:
	for index in 48:
		var at := Vector2(posmod(index*113,1216)-32,posmod(index*281,800)-32)
		draw_rect(Rect2(at,Vector2.ONE*2),Color("35415f") if index%5 == 0 else Color("202b43"))
	if deck_outline.is_empty(): return
	var rim := deck_outline.duplicate()
	rim.append(deck_outline[0])
	draw_polyline(rim,Color("12173d"),24)
	draw_polyline(rim,Color("4b557c"),12)
	draw_colored_polygon(deck_outline,Color("28334c"))
	draw_rect(Rect2(100,269,296,224),Color("2d374e"))
	draw_rect(Rect2(100,534,296,98),Color("263c4c"))
	draw_rect(Rect2(778,352,268,234),Color("432d3b"))
	draw_rect(Rect2(860,443,120,55),Color("563646"))
	draw_rect(Rect2(450,128,252,104),Color("343b50"))
	# Small plate seams leave the concourse open and readable.
	for y in [310,438,566]:
		for x in [128,252,448,576,704]:
			if Geometry2D.is_point_in_polygon(Vector2(x+52,y),deck_outline):
				draw_rect(Rect2(x,y,42,2),Color("364461"))
	for wall_rect: Rect2 in PARTITIONS:
		if wall_rect.size.y > wall_rect.size.x:
			Dressing.partition(self,wall_rect)
	for y in range(311,427,24):
		draw_rect(Rect2(572,y,8,8),Color("4e667a"))
	for x in [400,752]:
		draw_rect(Rect2(x,454,16,4),Color("9b7654"))
		draw_rect(Rect2(x,470,16,4),Color("9b7654"))
	Dressing.world(self)
	for index in SERVICES.size():
		var service: Dictionary = SERVICES[index]
		label_at(SIGNS[index],service.title,service.color,16)
