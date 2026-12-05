extends CanvasLayer

## Tela de abertura oficial:
## Fase 0 -> Símbolo da Lua Fragmentada (boot_symbol.png)
## Fase 1 -> Escolha de Idioma logo no início (PT / EN / ES / FR)
## Fase 2 -> Aviso de Fotossensibilidade no idioma escolhido

const I18n = preload("res://scripts/core/i18n.gd")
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
var lang_wrap: CenterContainer
var lang_buttons: Array[Button] = []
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

	# Fase 1: Seleção de idioma logo no início
	lang_wrap = CenterContainer.new()
	lang_wrap.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lang_wrap.mouse_filter = Control.MOUSE_FILTER_STOP
	lang_wrap.visible = false
	backdrop.add_child(lang_wrap)

	var lang_box := PanelContainer.new()
	lang_box.custom_minimum_size = Vector2(680, 0)
	var lang_style := StyleBoxFlat.new()
	lang_style.bg_color = Color("060913")
	lang_style.border_color = Color("44f5e3")
	lang_style.set_border_width_all(2)
	lang_style.set_content_margin_all(28)
	lang_box.add_theme_stylebox_override("panel", lang_style)
	lang_wrap.add_child(lang_box)

	var lcol := VBoxContainer.new()
	lcol.add_theme_constant_override("separation", 16)
	lcol.alignment = BoxContainer.ALIGNMENT_CENTER
	lang_box.add_child(lcol)

	var lang_icon := TextureRect.new()
	lang_icon.texture = SYMBOL_TEX
	lang_icon.custom_minimum_size = Vector2(84, 84)
	lang_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lang_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lcol.add_child(lang_icon)

	var lang_title := Label.new()
	lang_title.name = "LangTitle"
	lang_title.text = "IDIOMA  /  LANGUAGE  /  LANGUE"
	lang_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lang_title.add_theme_font_override("font", preload("res://fonts/interface_title.tres"))
	lang_title.add_theme_font_size_override("font_size", 28)
	lang_title.add_theme_color_override("font_color", Color("7ef2ff"))
	lcol.add_child(lang_title)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 12)
	lcol.add_child(grid)

	var active_lang := I18n.current()
	for i in I18n.LOCALES.size():
		var code: String = I18n.LOCALES[i]
		var btn := Button.new()
		btn.name = "BootLang_" + code
		btn.text = "[%d] %s" % [i + 1, I18n.LOCALE_NAMES[code]]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(280, 52)
		btn.pressed.connect(select_language.bind(code))
		if code == active_lang:
			btn.add_theme_color_override("font_color", Color("ffd46b"))
		grid.add_child(btn)
		lang_buttons.append(btn)

	var lang_sub := Label.new()
	lang_sub.text = I18n.t("Você poderá alterar o idioma a qualquer momento em CONFIGURAÇÕES.")
	lang_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lang_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lang_sub.add_theme_font_size_override("font_size", 18)
	lang_sub.add_theme_color_override("font_color", Color("9cb4c8"))
	lcol.add_child(lang_sub)

	# Fase 2: Aviso de Fotossensibilidade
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
	warning_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warning_title.add_theme_font_override("font", preload("res://fonts/interface_title.tres"))
	warning_title.add_theme_font_size_override("font_size", 32)
	warning_title.add_theme_color_override("font_color", Color("ffd46b"))
	col.add_child(warning_title)

	warning_body = Label.new()
	warning_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warning_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warning_body.custom_minimum_size = Vector2(660, 0)
	warning_body.add_theme_font_size_override("font_size", 22)
	warning_body.add_theme_color_override("font_color", Color("e8f4fa"))
	col.add_child(warning_body)

	skip_hint = Label.new()
	skip_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skip_hint.add_theme_font_size_override("font_size", 18)
	skip_hint.add_theme_color_override("font_color", Color("7ef2ff"))
	col.add_child(skip_hint)

	_refresh_warning_texts()


func _refresh_warning_texts() -> void:
	if is_instance_valid(warning_title):
		warning_title.text = I18n.t("AVISO DE FOTOSSENSIBILIDADE")
	if is_instance_valid(warning_body):
		warning_body.text = I18n.t("Este jogo contém luzes piscantes, clarões de combate e efeitos visuais intensos que podem causar desconforto em pessoas com epilepsia fotossensível.\n\nVocê pode reduzir ou desligar o tremor de câmera a qualquer momento no menu AJUSTES.")
	if is_instance_valid(skip_hint):
		skip_hint.text = I18n.t("Pressione qualquer tecla ou clique para continuar")


func select_language(code: String) -> void:
	var chosen := I18n.set_language(code)
	if is_instance_valid(game):
		if is_instance_valid(game.preferences):
			game.preferences.language = chosen
			game.preferences.language_chosen = true
			if not game.smoke_mode:
				game.preferences.save_settings()
		if game.has_method("play_sfx"):
			game.play_sfx("ui_click")
	_refresh_warning_texts()
	if phase < 2:
		phase = 2
		phase_clock = 0.0
		symbol_wrap.visible = false
		lang_wrap.visible = false
		warning_wrap.visible = true
		warning_wrap.modulate = Color(1, 1, 1, 0)


func advance_phase() -> void:
	if closing:
		return
	if phase == 0:
		phase = 1
		phase_clock = 0.0
		symbol_wrap.visible = false
		lang_wrap.visible = true
		lang_wrap.modulate = Color(1, 1, 1, 1)
		if not lang_buttons.is_empty():
			lang_buttons[0].grab_focus()
	elif phase == 1:
		select_language(I18n.current())
	else:
		closing = true
		phase_clock = 0.0


func _input(event: InputEvent) -> void:
	if closing:
		return
	if phase == 1 and event is InputEventKey and event.pressed and not event.is_echo():
		var idx := -1
		if event.keycode == KEY_1 or event.keycode == KEY_KP_1: idx = 0
		elif event.keycode == KEY_2 or event.keycode == KEY_KP_2: idx = 1
		elif event.keycode == KEY_3 or event.keycode == KEY_KP_3: idx = 2
		elif event.keycode == KEY_4 or event.keycode == KEY_KP_4: idx = 3
		if idx >= 0 and idx < I18n.LOCALES.size():
			get_viewport().set_input_as_handled()
			select_language(I18n.LOCALES[idx])
			return
		# Na tela de escolha de idioma, permite navegar/confirmar com UI, sem pular cliques nos botões
		return
	if phase == 1 and (event is InputEventMouseButton or event is InputEventScreenTouch):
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
	elif phase == 2:
		var fade_in := clampf(phase_clock / 0.35, 0.0, 1.0)
		warning_wrap.modulate = Color(1, 1, 1, fade_in)
		skip_hint.modulate = Color(1, 1, 1, 0.65 + 0.35 * sin(phase_clock * 4.5))
		if phase_clock >= WARNING_DURATION:
			advance_phase()
