extends CanvasLayer

## Tela de abertura oficial:
## Fase 0 -> Símbolo da Lua Fragmentada (boot_symbol.png)
## Fase 1 -> Aviso de Fotossensibilidade em Português

const SYMBOL_TEX := preload("res://assets/branding/boot_symbol.png")
const SYMBOL_DURATION := 2.0
const WARNING_DURATION := 4.5
const FADE_DURATION := 0.35

var game: Node2D
var phase := 0
var phase_clock := 0.0
var closing := false
var backdrop: ColorRect
var symbol_wrap: CenterContainer
var symbol_rect: TextureRect
var warning_wrap: CenterContainer
var warning_box: PanelContainer
var warning_title: Label
var warning_body: Label
var skip_hint: Label


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	var theme_res := preload("res://ui_theme.tres")

	backdrop = ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color.BLACK
	backdrop.theme = theme_res
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(backdrop)

	# Fase 0: Símbolo inicial
	symbol_wrap = CenterContainer.new()
	symbol_wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	symbol_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop.add_child(symbol_wrap)

	symbol_rect = TextureRect.new()
	symbol_rect.texture = SYMBOL_TEX
	symbol_rect.custom_minimum_size = Vector2(260, 260)
	symbol_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	symbol_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	symbol_rect.modulate = Color(1, 1, 1, 0)
	symbol_wrap.add_child(symbol_rect)

	# Fase 1: Aviso de Fotossensibilidade
	warning_wrap = CenterContainer.new()
	warning_wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	warning_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	warning_wrap.modulate = Color(1, 1, 1, 0)
	warning_wrap.visible = false
	backdrop.add_child(warning_wrap)

	warning_box = PanelContainer.new()
	warning_box.custom_minimum_size = Vector2(740, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("060913")
	style.border_color = Color("44f5e3")
	style.set_border_width_all(2)
	style.set_content_margin_all(28)
	warning_box.add_theme_stylebox_override("panel", style)
	warning_wrap.add_child(warning_box)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	warning_box.add_child(col)

	var mini_icon := TextureRect.new()
	mini_icon.texture = SYMBOL_TEX
	mini_icon.custom_minimum_size = Vector2(88, 88)
	mini_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mini_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	col.add_child(mini_icon)

	warning_title = Label.new()
	warning_title.text = "AVISO DE FOTOSSENSIBILIDADE"
	warning_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warning_title.add_theme_font_override("font", preload("res://fonts/interface_title.tres"))
	warning_title.add_theme_font_size_override("font_size", 32)
	warning_title.add_theme_color_override("font_color", Color("ffd46b"))
	col.add_child(warning_title)

	warning_body = Label.new()
	warning_body.text = "Este jogo contém luzes piscantes, clarões de combate e efeitos visuais intensos que podem causar desconforto em pessoas com epilepsia fotossensível.\n\nVocê pode reduzir ou desligar o tremor de tela a qualquer momento em CONFIGURAÇÕES."
	warning_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warning_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning_body.custom_minimum_size = Vector2(660, 0)
	warning_body.add_theme_font_size_override("font_size", 22)
	warning_body.add_theme_color_override("font_color", Color("e8f4fa"))
	col.add_child(warning_body)

	skip_hint = Label.new()
	skip_hint.text = "Pressione qualquer tecla ou clique para continuar"
	skip_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skip_hint.add_theme_font_size_override("font_size", 18)
	skip_hint.add_theme_color_override("font_color", Color("7ef2ff"))
	col.add_child(skip_hint)


func advance_phase() -> void:
	if closing:
		return
	if phase == 0:
		phase = 1
		phase_clock = 0.0
		symbol_wrap.visible = false
		warning_wrap.visible = true
		warning_wrap.modulate = Color(1, 1, 1, 0)
	else:
		finish()


func finish() -> void:
	if closing:
		return
	closing = true
	phase_clock = 0.0


func _input(event: InputEvent) -> void:
	if closing:
		return
	var triggered := false
	if event is InputEventKey and event.pressed and not event.is_echo():
		triggered = true
	elif event is InputEventMouseButton and event.pressed:
		triggered = true
	elif event is InputEventJoypadButton and event.pressed:
		triggered = true
	elif event is InputEventScreenTouch and event.pressed:
		triggered = true
	if triggered:
		get_viewport().set_input_as_handled()
		if phase == 0 and phase_clock < 0.3:
			return
		advance_phase()


func _process(delta: float) -> void:
	phase_clock += delta
	if closing:
		var a := clampf(1.0 - phase_clock / FADE_DURATION, 0.0, 1.0)
		backdrop.modulate = Color(1, 1, 1, a)
		if phase_clock >= FADE_DURATION:
			queue_free()
		return
	if phase == 0:
		var fade_in := clampf(phase_clock / 0.55, 0.0, 1.0)
		var fade_out := 1.0 if phase_clock < SYMBOL_DURATION - 0.35 else clampf((SYMBOL_DURATION - phase_clock) / 0.35, 0.0, 1.0)
		var pulse := 0.92 + 0.08 * sin(phase_clock * 4.0)
		symbol_rect.modulate = Color(pulse, 1.0, 1.0, fade_in * fade_out)
		if phase_clock >= SYMBOL_DURATION:
			advance_phase()
	elif phase == 1:
		var fade_in := clampf(phase_clock / 0.35, 0.0, 1.0)
		warning_wrap.modulate = Color(1, 1, 1, fade_in)
		skip_hint.modulate = Color(1, 1, 1, 0.65 + 0.35 * sin(phase_clock * 4.5))
		if phase_clock >= WARNING_DURATION:
			finish()
