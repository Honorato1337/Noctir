extends Node2D
const I18n = preload("res://scripts/core/i18n.gd")
const THEME = preload("res://ui_theme.tres")
const FONT = preload("res://fonts/interface_readable.tres")
const NPC = preload("res://scripts/station/station_npc.gd")
const Vehicles = preload("res://scripts/world/expedition_vehicles.gd")
const HUB_ART := preload("res://assets/station/station_hub_art.png")
const BOUNDS := Rect2(0,0,1152,736)
const SPAWN := Vector2(576,464)
const PARTITIONS := [
	Rect2(400,240,16,144), Rect2(400,544,16,104),
	Rect2(752,320,16,72), Rect2(752,536,16,72),
	Rect2(88,504,172,24)
]
const SOLIDS := [
	Rect2(148,332,196,26),
	Rect2(868,411,104,21), Rect2(528,145,96,74),
	Rect2(150,546,52,30), Rect2(88,542,46,26),
	Rect2(966,552,80,18), Rect2(996,385,44,16),
	Rect2(152,250,188,36)
] + PARTITIONS
const SERVICES := [
	{"id":"upgrades","title":"BANCADA","name":"ANDREZAM / OFICINA","at":Vector2(204,386),"robot":Vector2(204,316),"color":Color("78fae6"),"hint":"Diagramas, fabricação e melhorias"},
	{"id":"shop","title":"ARMEIRO","name":"M8 / ARMEIRO","at":Vector2(288,386),"robot":Vector2(288,316),"color":Color("b7a5dc"),"hint":"Equipar armas e armadura"},
	{"id":"bar","title":"ÚLTIMO TURNO","name":"ZEKA / BARTENDER","at":Vector2(920,472),"robot":Vector2(920,405),"color":Color("e6b577"),"hint":"Conversas, rumores e memórias da órbita"},
	{"id":"launch","title":"DOCA","name":"FOGUETE","at":Vector2(576,280),"robot":Vector2.ZERO,"color":Color("ffe58a"),"hint":"Destino e dificuldade da próxima run"},
	{"id":"archive","title":"ACERVO","name":"ACERVO DA EXPEDIÇÃO","at":Vector2(176,608),"robot":Vector2.ZERO,"color":Color("8db6c7"),"hint":"Minérios, diagramas, missões e documentos"}
]
const SIGNS := [Vector2(168,266),Vector2(252,266),Vector2(854,315),Vector2(552,86),Vector2(144,499)]

var game: Node2D
var ui: Control
var prompt: Label
var wallet: Label
var use_button: Button
var title_label: Label
var menu_button: Button
var _last_lang := ""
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
	var lang_now := I18n.current()
	if _last_lang != lang_now:
		_last_lang = lang_now
		if is_instance_valid(title_label):
			title_label.text = I18n.t("ESTAÇÃO / ÚLTIMA ÓRBITA")
		if is_instance_valid(menu_button):
			menu_button.text = I18n.t("MENU")
	wallet.text = "%s COINS / %s SC" % [game.progression.currency_text("coins"),game.progression.currency_text("space_coins")]
	var service := nearest_service()
	prompt.visible = service >= 0; use_button.visible = service >= 0; use_button.disabled = service < 0
	if service >= 0:
		prompt.text = "[%s]" % game.controls.hint("interact")
		prompt.tooltip_text = I18n.t(SERVICES[service].hint)
		use_button.text = I18n.t("ABRIR" if SERVICES[service].id in ["launch","upgrades","archive"] else "CONVERSAR")

func build_ui() -> void:
	var layer := CanvasLayer.new(); layer.layer = 3; add_child(layer)
	ui = Control.new(); ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.theme = THEME; layer.add_child(ui)
	var top := HBoxContainer.new(); top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); top.position = Vector2(20,16); top.offset_right = -20; ui.add_child(top)
	title_label = Label.new(); title_label.text = I18n.t("ESTAÇÃO / ÚLTIMA ÓRBITA"); title_label.add_theme_font_size_override("font_size",20); title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(title_label)
	wallet = Label.new(); wallet.add_theme_font_size_override("font_size",18); top.add_child(wallet)
	menu_button = Button.new(); menu_button.text = I18n.t("MENU"); menu_button.pressed.connect(game.show_menu); top.add_child(menu_button)
	_last_lang = I18n.current()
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
	draw_texture_rect(HUB_ART, Rect2(Vector2.ZERO, BOUNDS.size), false)
	var rocket := Vehicles.region("rocket", 0)
	rocket.size.y = 24
	draw_texture_rect_region(Vehicles.texture("rocket"), Rect2(512, 118, 128, 96), rocket)

	var unseen_wb: bool = is_instance_valid(game) and is_instance_valid(game.run_rewards) and game.run_rewards.unseen_workbench
	var unseen_arc: bool = is_instance_valid(game) and is_instance_valid(game.run_rewards) and game.run_rewards.unseen_archive
	var pulse_alt := int(Time.get_ticks_msec() / 450) % 2 == 0
	for index in SERVICES.size():
		var service: Dictionary = SERVICES[index]
		if (service.id == "upgrades" and unseen_wb) or (service.id == "archive" and unseen_arc):
			var at: Vector2 = SIGNS[index] + Vector2(36, -12)
			var badge_col := Color("ffe58a") if pulse_alt else Color("78fae6")
			var diamond := PackedVector2Array([at + Vector2(0, -10), at + Vector2(9, 0), at + Vector2(0, 10), at + Vector2(-9, 0)])
			draw_colored_polygon(diamond, Color("10172b"))
			draw_polyline(diamond + PackedVector2Array([diamond[0]]), badge_col, 2.0)
			draw_rect(Rect2(at + Vector2(-1, -5), Vector2(2, 6)), badge_col)
			draw_rect(Rect2(at + Vector2(-1, 3), Vector2(2, 2)), badge_col)
