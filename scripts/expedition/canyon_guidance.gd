extends CanvasLayer
const I18n = preload("res://scripts/core/i18n.gd")
const Preview = preload("res://scripts/ui/ui_pixel_preview.gd")
var game: Node2D
var card: PanelContainer
var text: Label
var image: Control
var topic := 0
var dismissed := 0
var clock := 0.0
func _ready() -> void:
	layer = 7
	card = PanelContainer.new()
	card.theme = preload("res://ui_theme.tres")
	card.custom_minimum_size.x = 350
	card.add_theme_stylebox_override("panel",game.get_node("UI/HUD").visual_hud.panel_style())
	add_child(card)
	var rows := VBoxContainer.new()
	card.add_child(rows)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation",12)
	rows.add_child(line)
	image = Preview.new()
	image.custom_minimum_size = Vector2(56,56)
	line.add_child(image)
	text = Label.new()
	text.custom_minimum_size.x = 260
	text.autowrap_mode = TextServer.AUTOWRAP_WORD
	text.add_theme_font_size_override("font_size",18)
	line.add_child(text)
	var hide_button := Button.new()
	hide_button.text = I18n.t("OCULTAR DICA")
	hide_button.add_theme_font_size_override("font_size",16)
	hide_button.pressed.connect(func(): dismissed |= topic; card.hide())
	rows.add_child(hide_button)
	card.hide()
func record_tip(bit: int) -> void:
	if (game.preferences.canyon_tips_completed & bit) != 0: return
	game.preferences.canyon_tips_completed |= bit
	game.save_preferences()
	if topic == bit: card.hide(); topic = 0
func _process(delta: float) -> void:
	if not is_instance_valid(game.expedition) or game.state != "playing": card.hide(); return
	clock += delta
	if clock < .25: return
	clock = 0
	var expedition = game.expedition
	if expedition.in_dungeon(): card.hide(); return
	if expedition.minerals > 0: record_tip(1)
	if expedition.destroyed_nests > 0: record_tip(2)
	if expedition.radio.menu_open: card.hide(); return
	var learned: int = game.preferences.canyon_tips_completed | dismissed
	var next := 0
	if (learned & 1) == 0:
		for prop in expedition.targets.get_children():
			if prop.kind == "ore" and game.player.position.distance_squared_to(prop.position) < 200*200: next = 1; break
	if next == 0 and (learned & 2) == 0:
		for nest in expedition.nests:
			if is_instance_valid(nest) and game.player.position.distance_squared_to(nest.position) < 260*260: next = 2; break
	if next == 0 and (learned & 4) == 0 and game.elapsed > 8: next = 4
	if next == 0: card.hide(); return
	if topic != next:
		topic = next
		match topic:
			1:
				image.texture = game.player.Weapons.icon("original")
				text.text = I18n.t("MINÉRIOS\nAtire nos cristais e recolha os recursos.")
			2:
				image.texture = game.player.Weapons.icon("original")
				text.text = I18n.t("NINHOS\nDestrua os 7 principais para abrir a passagem.")
			4:
				image.texture = game.loot.ICONS.medkit
				text.text = I18n.tf("[%s] COMUNICADOR\nPeça um item e aguarde a entrega no chão.", [game.controls.hint("radio")])
	card.position = Vector2(20,maxf(240,get_viewport().get_visible_rect().size.y-255))
	card.show()
