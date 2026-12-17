extends Control

const I18n = preload("res://scripts/core/i18n.gd")
const Portrait = preload("res://scripts/station/station_robot_portrait.gd")
const ARMORER_REPORTS := [
	"RELATÓRIO MARTE: contaminação biológica classe IV. Parasitas e decompositores tomaram as colônias rochosas.",
	"RELATÓRIO JÚPITER: fusão carne-metal corrompida nas plataformas gasosas. Interferência alienígena confirmada.",
	"RELATÓRIO NETUNO: arquivos selados pelo governo de Urano. Hibridização genética produziu predadores boreais.",
	"RELATÓRIO NEXO: convergência de todas as frotas hostis. Mantenha munição e calibração em dia antes do salto."
]
var game: Node2D
var is_armorer := false
var report_index := 0

func _ready() -> void:
	theme = preload("res://ui_theme.tres")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)
	if is_instance_valid(game):
		game.play_sfx("voice_m8" if is_armorer else "voice_zeka")
	var accent := Color("9fced0") if is_armorer else Color("e6b577")
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(margin)
	for edge in ["left","right"]: margin.add_theme_constant_override("margin_"+edge,24)
	for edge in ["top","bottom"]: margin.add_theme_constant_override("margin_"+edge,18)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",12)
	margin.add_child(box)
	game.StationServices.label(box,I18n.t("ARMEIRO E FERREIRO" if is_armorer else "ZEKA / ÚLTIMO TURNO"),26,accent)
	var scene := HBoxContainer.new()
	scene.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scene.add_theme_constant_override("separation",28)
	box.add_child(scene)
	var portrait := Portrait.new()
	portrait.kind = 1 if is_armorer else 2
	portrait.counter_scene = true
	portrait.custom_minimum_size = Vector2(280,230)
	portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	portrait.size_flags_stretch_ratio = 1.45
	scene.add_child(portrait)
	var actions := VBoxContainer.new()
	actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation",8)
	scene.add_child(actions)
	var story: Label
	if is_armorer:
		game.StationServices.button(actions,I18n.t("ABRIR EQUIPAMENTOS"),func(): game.StationServices.arsenal(game),"OpenEquipmentButton").grab_focus()
		game.StationServices.button(actions,I18n.t("IR À BANCADA"),func(): game.StationServices.workshop(game),"OpenWorkbenchButton")
		game.StationServices.button(actions,I18n.t("RELATÓRIO TÁTICO"),func():
			game.play_sfx("voice_m8")
			report_index = (report_index + 1) % ARMORER_REPORTS.size()
			story.text = I18n.t(ARMORER_REPORTS[report_index]),"TacticalReportButton")
	else:
		for spec in [["PUXAR CONVERSA","talk"],["OUVIR UM RUMOR","rumor"],["FAZER UM BRINDE","toast"]]:
			game.StationServices.button(actions,I18n.t(spec[0]),game.bartender_story.bind(spec[1]),spec[1].capitalize()+"Button")
	var card: VBoxContainer = game.StationServices.card(box,accent)
	game.StationServices.label(card,I18n.t("FERREIRO") if is_armorer else "ZEKA",18,accent)
	var line := I18n.t("Põe a arma no balcão. O que voltou inteiro ainda dá serviço." if is_armorer else "Você voltou. Eu guardei seu copo — direto dos estoques antigos da Missão Horizonte.")
	if not is_armorer and game.last_story != "":
		line = I18n.t(game.last_story)
	if is_armorer:
		var weapon: String = game.progression.selected_weapon
		var recipes = preload("res://scripts/combat/echo_evolutions.gd")
		if recipes.MODULES.has(weapon):
			for module in game.Planets.UPGRADES:
				if module.key == recipes.MODULES[weapon]:
					line += "\n" + I18n.t(module.name) + " → " + I18n.t(recipes.TITLES[weapon])
	story = game.StationServices.label(card,line,22)
	story.name = "ArmorerLine" if is_armorer else "BarStory"
	story.custom_minimum_size.y = 90
	story.autowrap_mode = TextServer.AUTOWRAP_WORD
	game.StationServices.button(box,I18n.t("VOLTAR À ESTAÇÃO"),game.show_station,"BackButton")

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("111a22") if is_armorer else Color("21171b"))
