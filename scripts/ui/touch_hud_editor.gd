extends CanvasLayer

const I18n = preload("res://scripts/core/i18n.gd")
const TouchControls = preload("res://scripts/ui/touch_controls.gd")

class PreviewCanvas extends Control:
	var editor: CanvasLayer
	func _draw() -> void:
		if not is_instance_valid(editor) or not is_instance_valid(editor.game):
			return
		var vs := size
		var sc: float = editor.game.touch_controls.hud_scale()
		var op: float = editor.game.preferences.touch_opacity
		var font: Font = editor.game.font
		# Grade sutil de alinhamento para ajudar a posicionar os botoes
		for x in range(64, int(vs.x), 64):
			draw_line(Vector2(x, 0), Vector2(x, vs.y), Color(0.25, 0.45, 0.55, 0.14), 1.0)
		for y in range(64, int(vs.y), 64):
			draw_line(Vector2(0, y), Vector2(vs.x, y), Color(0.25, 0.45, 0.55, 0.14), 1.0)
		for key: String in TouchControls.CONTROL_ORDER:
			var pt: Vector2 = editor.positions.get(key, Vector2.ZERO)
			var is_stick := key in ["left_stick", "right_stick"]
			var rad: float = (68.0 if is_stick else 38.0) * sc
			var selected: bool = editor.dragging_key == key
			var col := Color(0.49, 0.95, 1.0, op) if selected else Color(0.44, 0.90, 0.82, 0.82 * op)
			if editor.conflicts.has(key): col = Color("ff786e")
			draw_circle(pt, rad, Color(0.06, 0.12, 0.20, (0.78 if selected else 0.58) * op))
			draw_arc(pt, rad, 0.0, TAU, 32, col, 3.0 if selected else 2.0)
			var lbl: String = I18n.t(TouchControls.CONTROL_LABELS.get(key, key))
			if font != null:
				var fsz := clampi(roundi(16.0 * sc), 12, 22)
				var w := font.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x
				draw_string(font, pt + Vector2(-w * 0.5, 6.0), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(1, 1, 1, op))

var game: Node2D
var canvas: PreviewCanvas
var positions: Dictionary = {}
var dragging_key := ""
var drag_offset := Vector2.ZERO
var conflicts := {}
var title: Label
var normal_title: String
var preset_select: OptionButton
var scale_slider: HSlider
var scale_value: Label
var opacity_slider: HSlider
var opacity_value: Label


static func open(target_game: Node2D) -> CanvasLayer:
	var existing := target_game.get_node_or_null("TouchHudEditor")
	if is_instance_valid(existing):
		existing.queue_free()
	var ed: CanvasLayer = load("res://scripts/ui/touch_hud_editor.gd").new()
	ed.name = "TouchHudEditor"
	ed.game = target_game
	target_game.add_child(ed)
	return ed


func _ready() -> void:
	layer = 12
	var root_ctrl := Control.new()
	root_ctrl.theme = preload("res://ui_theme.tres")
	root_ctrl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root_ctrl)

	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.02, 0.04, 0.08, 0.88)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_ctrl.add_child(bg)

	canvas = PreviewCanvas.new()
	canvas.editor = self
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	canvas.gui_input.connect(_on_canvas_input)
	root_ctrl.add_child(canvas)

	var top_bar := PanelContainer.new()
	top_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 18
	top_bar.offset_right = -18
	top_bar.offset_top = 12
	root_ctrl.add_child(top_bar)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	top_bar.add_child(row)

	title = Label.new()
	title.text = I18n.t("ARRASTE OS BOTÕES • HUD CELULAR")
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color("7ef2ff"))
	row.add_child(title)

	preset_select = OptionButton.new()
	for label_txt: String in ["LAYOUT: ERGONÔMICO", "LAYOUT: COMPACTO", "LAYOUT: CANHOTO", "LAYOUT: PERSONALIZADO"]:
		preset_select.add_item(I18n.t(label_txt))
	preset_select.select(clampi(game.preferences.touch_preset, 0, 3))
	preset_select.item_selected.connect(_on_preset_selected)
	row.add_child(preset_select)
	if game.preferences.access.one_hand:
		preset_select.hide()
		title.text = I18n.t("Esquerda" if game.preferences.access.one_hand == 1 else "Direita").to_upper()

	normal_title = title.text
	scale_value = Label.new()
	scale_value.text = I18n.t("TAM %d%%" % roundi(game.touch_controls.hud_scale() * 100.0))
	row.add_child(scale_value)
	scale_slider = HSlider.new()
	scale_slider.custom_minimum_size = Vector2(110, 28)
	scale_slider.min_value = 0.75
	scale_slider.max_value = 1.1 if game.preferences.access.one_hand else 1.45
	scale_slider.step = 0.05
	scale_slider.value = game.preferences.touch_scale
	scale_slider.value_changed.connect(_on_scale_changed)
	row.add_child(scale_slider)

	opacity_value = Label.new()
	opacity_value.text = I18n.t("OPAC %d%%" % roundi(game.preferences.touch_opacity * 100.0))
	row.add_child(opacity_value)
	opacity_slider = HSlider.new()
	opacity_slider.custom_minimum_size = Vector2(110, 28)
	opacity_slider.min_value = 0.30
	opacity_slider.max_value = 1.0
	opacity_slider.step = 0.05
	opacity_slider.value = game.preferences.touch_opacity
	opacity_slider.value_changed.connect(_on_opacity_changed)
	row.add_child(opacity_slider)

	var reset_btn := Button.new()
	reset_btn.text = I18n.t("PADRÃO")
	reset_btn.pressed.connect(_on_reset)
	row.add_child(reset_btn)

	var close_btn := Button.new()
	close_btn.text = I18n.t("SALVAR E FECHAR")
	close_btn.pressed.connect(save_and_close)
	row.add_child(close_btn)

	call_deferred("_load_positions")


func _load_positions() -> void:
	var vs := canvas.size if canvas.size.x > 10.0 else get_viewport().get_visible_rect().size
	positions = game.touch_controls.resolved_layout(vs)
	conflicts.clear()
	for i in TouchControls.CONTROL_ORDER.size():
		var first: String = TouchControls.CONTROL_ORDER[i]
		for j in range(i + 1, TouchControls.CONTROL_ORDER.size()):
			var second: String = TouchControls.CONTROL_ORDER[j]
			# Buttons take priority over the outer touch halo of a stick.
			if positions[first].distance_to(positions[second]) < _radius(first) + _radius(second):
				conflicts[first] = true
				conflicts[second] = true
	title.text = normal_title if conflicts.is_empty() else I18n.t("Controles sobrepostos")
	title.add_theme_color_override("font_color", Color("7ef2ff") if conflicts.is_empty() else Color("ff786e"))
	canvas.queue_redraw()


func _radius(key: String) -> float:
	if key in ["left_stick", "right_stick"]: return game.touch_controls.stick_radius()
	return game.touch_controls.button_radius() + 6.0


func _on_preset_selected(index: int) -> void:
	game.preferences.touch_preset = clampi(index, 0, 3)
	if index < 3:
		game.preferences.active_offsets().clear()
	_load_positions()


func _on_scale_changed(value: float) -> void:
	game.preferences.touch_scale = clampf(value, 0.75, 1.45)
	scale_value.text = I18n.t("TAM %d%%" % roundi(game.touch_controls.hud_scale() * 100.0))
	_load_positions()


func _on_opacity_changed(value: float) -> void:
	game.preferences.touch_opacity = clampf(value, 0.30, 1.0)
	opacity_value.text = I18n.t("OPAC %d%%" % roundi(game.preferences.touch_opacity * 100.0))
	canvas.queue_redraw()


func _on_reset() -> void:
	if not game.preferences.access.one_hand:
		game.preferences.touch_preset = 0
	game.preferences.touch_scale = 1.0
	game.preferences.touch_opacity = 0.85
	game.preferences.active_offsets().clear()
	preset_select.select(0)
	scale_slider.value = 1.0
	opacity_slider.value = 0.85
	_load_positions()


func save_and_close() -> void:
	var vs := canvas.size if canvas.size.x > 10.0 else get_viewport().get_visible_rect().size
	if not game.preferences.access.one_hand and game.preferences.touch_preset == 3 and vs.x > 0 and vs.y > 0:
		for key: String in TouchControls.CONTROL_ORDER:
			if positions.has(key):
				var pt: Vector2 = positions[key]
				game.preferences.touch_custom_offsets[key] = Vector2(pt.x / vs.x, pt.y / vs.y)
	if not game.smoke_mode:
		game.save_preferences()
	queue_free()


func _pick_control(point: Vector2) -> String:
	var sc: float = game.touch_controls.hud_scale()
	var best_key := ""
	var best_dist := INF
	for key: String in TouchControls.CONTROL_ORDER:
		var pt: Vector2 = positions.get(key, Vector2(-9999, -9999))
		var rad: float = (68.0 if key in ["left_stick", "right_stick"] else 42.0) * sc
		var d := point.distance_to(pt)
		if d <= rad and d < best_dist:
			best_dist = d
			best_key = key
	return best_key


func _on_canvas_input(event: InputEvent) -> void:
	var vs := canvas.size if canvas.size.x > 10.0 else Vector2(1152, 720)
	var pressed := false
	var released := false
	var dragging := false
	var pos := Vector2.ZERO
	if (event is InputEventMouseButton or event is InputEventMouseMotion) and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		pos = event.position
		pressed = event.pressed
		released = not event.pressed
	elif event is InputEventMouseMotion and not dragging_key.is_empty():
		pos = event.position
		dragging = true
	elif event is InputEventScreenTouch:
		pos = event.position
		pressed = event.pressed
		released = not event.pressed
	elif event is InputEventScreenDrag and not dragging_key.is_empty():
		pos = event.position
		dragging = true
	else:
		return

	if pressed:
		dragging_key = _pick_control(pos)
		if not dragging_key.is_empty():
			drag_offset = positions[dragging_key] - pos
			canvas.queue_redraw()
	elif released:
		dragging_key = ""
		canvas.queue_redraw()
	elif dragging and not dragging_key.is_empty():
		var next := (pos + drag_offset).clamp(Vector2(36, 84), vs - Vector2(36, 40))
		positions[dragging_key] = next
		if not game.preferences.access.one_hand:
			if game.preferences.touch_preset != 3:
				for key in positions:
					game.preferences.touch_custom_offsets[key] = positions[key] / vs
			game.preferences.touch_preset = 3
			preset_select.select(3)
		game.preferences.active_offsets()[dragging_key] = next / vs
		_load_positions()
