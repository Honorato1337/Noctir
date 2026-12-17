extends ColorRect

const I18n = preload("res://scripts/core/i18n.gd")
const TOGGLE := ["Desligado", "Ligado"]
const GROUPS := {
	"Texto e imagem": {
		"text_size": ["Texto do menu e da pausa", ["100%", "125%", "150%", "200%"]],
		"echo_marker": ["Mostrar retorno do Eco", TOGGLE],
		"contrast": ["Destacar jogador e tiros hostis", TOGGLE],
		"reduce_flashes": ["Reduzir clarões de combate", TOGGLE],
		"steady_camera": ["Bloquear tremor da câmera", TOGGLE],
		"particle_level": ["Partículas de impacto", ["100%", "25%", "0%"]],
	},
	"Movimento e ataque": {
		"one_hand": ["Controles para uma mão", ["Desligado", "Esquerda", "Direita"]],
		"stick_mode": ["Direcional de toque", ["Fixo", "Flutuante", "8 direções"]],
		"auto_attack": ["Ataque automático em qualquer dispositivo", TOGGLE],
	},
	"Coleta": {
		"magnet": ["Dobrar atração de recursos e documentos", TOGGLE],
	},
}

var game: Node2D
var launcher: Button
var previous: String
var rows := {}
var list: VBoxContainer

static func attach(host: Node2D) -> void:
	var box := host.panel.find_child("Box", true, false) as VBoxContainer
	var button := Button.new()
	button.name = "AccessibilityButton"
	button.text = "ACESSIBILIDADE"
	button.custom_minimum_size.y = 56
	box.add_child(button)
	box.move_child(button, 2 if host.state == "menu" else 5)
	button.pressed.connect(func():
		var overlay := new()
		overlay.open(host, button)
	)
	apply_text(host)

static func apply_text(host: Node2D) -> void:
	var scale_factor: float = host.preferences.text_scale()
	var box := host.panel.find_child("Box", true, false) as VBoxContainer
	box.add_theme_constant_override("separation", 10 if host.state == "menu" else 6)
	for child in box.get_children():
		if child is Button:
			child.add_theme_font_size_override("font_size", roundi(22 * scale_factor))
			child.custom_minimum_size.y = maxf(child.custom_minimum_size.y, 56)
	if host.state == "menu":
		host.panel.arrange()

func open(host: Node2D, button: Button) -> void:
	game = host
	previous = game.state
	launcher = button
	game.state = "accessibility"
	game.panel.get_node("Center").hide()
	name = "Accessibility"
	color = Color("090e20")
	game.panel.add_child(self)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["top", "bottom", "right", "left"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	margin.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var heading := Label.new()
	heading.text = I18n.t("ACESSIBILIDADE")
	heading.size_flags_horizontal = SIZE_EXPAND_FILL
	heading.add_theme_color_override("font_color", Color("89f4dd"))
	heading.add_theme_font_size_override("font_size", 36)
	header.add_child(heading)
	var back := Button.new()
	back.name = "Back"
	back.text = I18n.t("VOLTAR")
	back.custom_minimum_size = Vector2(208, 62)
	back.pressed.connect(close)
	header.add_child(back)
	var scroll := ScrollContainer.new()
	scroll.name = "Options"
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	column.add_child(scroll)
	list = VBoxContainer.new()
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	scroll.add_child(list)
	for section in GROUPS:
		var label := Label.new()
		label.text = I18n.t(section)
		label.add_theme_color_override("font_color", Color("ffdb82"))
		label.custom_minimum_size.y = 48
		list.add_child(label)
		for key in GROUPS[section]:
			var row := Button.new()
			row.name = key
			row.alignment = HORIZONTAL_ALIGNMENT_LEFT
			row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			row.custom_minimum_size.y = 62
			row.pressed.connect(change.bind(key))
			rows[key] = row
			list.add_child(row)
	refresh()
	rows.text_size.grab_focus()

func change(key: String) -> void:
	var prefs = game.preferences
	prefs.access[key] = (prefs.access[key] + 1) % prefs.ACCESS_OPTIONS[key]
	game.play_sfx("ui_click")
	game.preferences_timer.start()
	refresh()

func refresh() -> void:
	var prefs = game.preferences
	for section in GROUPS.values():
		for key in section:
			var spec: Array = section[key]
			var row: Button = rows[key]
			var value := I18n.t(spec[1][prefs.access[key]])
			row.text = I18n.t(spec[0]) + "   ·   " + value
			row.accessibility_name = row.text
			row.add_theme_color_override("font_color", Color("8fffe1") if prefs.access[key] else Color.WHITE)
	for child in list.get_children():
		child.add_theme_font_size_override("font_size", roundi(24 * prefs.text_scale()))

func close() -> void:
	if game.state != "accessibility": return
	game.save_preferences()
	game.state = previous
	for bullet in game.bullets.get_children():
		bullet.queue_redraw()
	apply_text(game)
	game.panel.get_node("Center").show()
	launcher.grab_focus()
	game.panel.remove_child(self)
	queue_free()
