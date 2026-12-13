extends RefCounted

const I18n = preload("res://scripts/core/i18n.gd")
const THEME = preload("res://ui_theme.tres")
const TITLE_FONT = preload("res://fonts/interface_title.tres")

static func maybe_show_prologue(game: Node2D) -> void:
	if not is_instance_valid(game) or not is_instance_valid(game.preferences) or not is_instance_valid(game.progression):
		return
	if game.smoke_mode or game.practice_mode or game.developer_run:
		return
	if DisplayServer.get_name() == "headless":
		return
	if game.preferences.prologue_seen:
		return
	if game.progression.best_record > 0 or game.progression.coins > 0 or game.progression.space_coins > 0:
		game.preferences.prologue_seen = true
		game.preferences.save_settings()
		return
	show_prologue(game, false)

static func show_prologue(game: Node2D, replay := true) -> CanvasLayer:
	if not is_instance_valid(game):
		return null
	var existing := game.get_node_or_null("PrologueOverlay") as CanvasLayer
	if is_instance_valid(existing):
		existing.queue_free()
	var layer := CanvasLayer.new()
	layer.name = "PrologueOverlay"
	layer.layer = 6
	game.add_child(layer)

	var root := Control.new()
	root.theme = THEME
	root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	var scrim := ColorRect.new()
	scrim.color = Color(0.03, 0.05, 0.11, 0.86)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(760, 0)
	card.add_theme_stylebox_override("panel", _panel_style(Color("78fae6")))
	center.add_child(card)

	var margin := MarginContainer.new()
	for edge: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + edge, 28)
	for edge: String in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 24)
	card.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	margin.add_child(box)

	var kicker := Label.new()
	kicker.text = I18n.t("TRANSMISSÃO ORBITAL  //  ESTAÇÃO ÚLTIMA ÓRBITA")
	kicker.add_theme_font_size_override("font_size", 16)
	kicker.add_theme_color_override("font_color", Color("78fae6"))
	box.add_child(kicker)

	var title := Label.new()
	title.text = I18n.t("PRÓLOGO: MISSÃO HORIZONTE")
	title.add_theme_font_override("font", TITLE_FONT)
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color("ffe58a"))
	box.add_child(title)

	var paragraphs := [
		"A nave-mãe Horizonte silenciou depois de cruzar o cinturão externo. Sem rota direta de volta à Terra, a Estação Última Órbita é o último posto operacional no setor.",
		"Três autômatos mantêm o convés vivo: Andrezam na Bancada, M8 no Armeiro e Zeka no bar Último Turno. Eles precisam de você para recuperar minérios, diagramas, páginas do Diário do Viajante e pergaminhos de Urano.",
		"Rota oficial da campanha: Marte (Ato I) → Júpiter (Ato II) → Netuno (Ato II) → Nexo de Argos (Ato III). Sobreviva às hordas, extraia com segurança e fortaleça seu traje entre órbitas."
	]
	for text: String in paragraphs:
		var lbl := Label.new()
		lbl.text = I18n.t(text)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		lbl.add_theme_font_size_override("font_size", 19)
		lbl.add_theme_color_override("font_color", Color("dce8f5"))
		box.add_child(lbl)

	var sep := HSeparator.new()
	box.add_child(sep)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)

	var btn := Button.new()
	btn.name = "StartExpeditionButton"
	btn.text = I18n.t("VOLTAR" if replay else "INICIAR EXPEDIÇÃO")
	btn.custom_minimum_size = Vector2(240, 46)
	btn.add_theme_font_size_override("font_size", 20)
	btn.pressed.connect(func() -> void:
		if is_instance_valid(game):
			game.play_sfx("ui_click")
			if is_instance_valid(game.preferences) and not game.preferences.prologue_seen:
				game.preferences.prologue_seen = true
				if not game.smoke_mode:
					game.preferences.save_settings()
		if is_instance_valid(layer):
			layer.queue_free()
	)
	row.add_child(btn)
	btn.call_deferred("grab_focus")
	return layer

static func attach_victory_extras(game: Node2D, won: bool) -> void:
	if not is_instance_valid(game) or not is_instance_valid(game.panel) or game.practice_mode or not won:
		return
	var box := game.panel.find_child("Box", true, false) as VBoxContainer
	if not is_instance_valid(box):
		return
	if not box.has_node("EpilogueCard"):
		var card := PanelContainer.new()
		card.name = "EpilogueCard"
		card.add_theme_stylebox_override("panel", _panel_style(Color("ffe58a")))
		var m := MarginContainer.new()
		for edge: String in ["left", "right"]:
			m.add_theme_constant_override("margin_" + edge, 14)
		for edge: String in ["top", "bottom"]:
			m.add_theme_constant_override("margin_" + edge, 10)
		card.add_child(m)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		m.add_child(v)
		var heading := Label.new()
		heading.text = I18n.t("EPÍLOGO // ÓRBITA ESTABILIZADA")
		heading.add_theme_font_size_override("font_size", 16)
		heading.add_theme_color_override("font_color", Color("ffe58a"))
		v.add_child(heading)
		var body := Label.new()
		body.text = I18n.t("Com o setor liberado e os dados da Missão Horizonte transmitidos à Estação Última Órbita, Andrezam, M8 e Zeka celebram seu retorno — mas o sinal profundo de Argos continua ecoando além do Nexo.")
		body.autowrap_mode = TextServer.AUTOWRAP_WORD
		body.add_theme_font_size_override("font_size", 16)
		body.add_theme_color_override("font_color", Color("dce8f5"))
		v.add_child(body)
		box.add_child(card)
		var reward := box.find_child("RewardValue", true, false)
		if is_instance_valid(reward):
			box.move_child(card, reward.get_index() + 1)
	if not box.has_node("CreditsButton"):
		var credits_btn := Button.new()
		credits_btn.name = "CreditsButton"
		credits_btn.text = I18n.t("VER CRÉDITOS")
		credits_btn.custom_minimum_size = Vector2(0, 40)
		credits_btn.pressed.connect(func() -> void:
			game.play_sfx("ui_click")
			show_credits(game)
		)
		box.add_child(credits_btn)

static func show_credits(game: Node2D) -> CanvasLayer:
	if not is_instance_valid(game):
		return null
	var existing := game.get_node_or_null("CreditsOverlay") as CanvasLayer
	if is_instance_valid(existing):
		existing.queue_free()
	var layer := CanvasLayer.new()
	layer.name = "CreditsOverlay"
	layer.layer = 7
	game.add_child(layer)

	var root := Control.new()
	root.theme = THEME
	root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	var scrim := ColorRect.new()
	scrim.color = Color(0.03, 0.04, 0.09, 0.90)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(720, 0)
	card.add_theme_stylebox_override("panel", _panel_style(Color("b7a5dc")))
	center.add_child(card)

	var margin := MarginContainer.new()
	for edge: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + edge, 26)
	for edge: String in ["top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 22)
	card.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	margin.add_child(box)

	var title := Label.new()
	title.text = "ONE MORE ORBIT"
	title.add_theme_font_override("font", TITLE_FONT)
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color("ffe58a"))
	box.add_child(title)

	var sub := Label.new()
	sub.text = I18n.t("1º LUGAR GAME JAM+  •  FASE DE INCUBAÇÃO 2026  •  VERSÃO 0.4.5")
	sub.add_theme_font_size_override("font_size", 16)
	sub.add_theme_color_override("font_color", Color("78fae6"))
	box.add_child(sub)

	var entries := [
		["DIREÇÃO, GAME DESIGN & ENGENHARIA", "Equipe Noctir / Honorato1337"],
		["DIREÇÃO DE ARTE & PIXEL ART", "Sprites Autorais Noctir (Marte, Júpiter, Netuno, Nexo & Space Rig)"],
		["NARRATIVA & UNIVERSO", "Missão Horizonte, Diário do Viajante, Documentos de Urano & Estação Última Órbita"],
		["TRILHA SONORA & DESIGN DE SOM", "Composição Original & Síntese Procedural de Combate / Robôs"],
		["MOTOR & TECNOLOGIA", "Godot Engine 4.7.2 Standard (GDScript / gl_compatibility)"],
		["AGRADECIMENTOS ESPECIAIS", "Game Jam+, mentores da Incubação e todos os pilotos de teste"]
	]
	for pair: Array in entries:
		var line := Label.new()
		line.text = "%s\n%s" % [I18n.t(pair[0]), I18n.t(pair[1])]
		line.autowrap_mode = TextServer.AUTOWRAP_WORD
		line.add_theme_font_size_override("font_size", 17)
		line.add_theme_color_override("font_color", Color("dce8f5"))
		box.add_child(line)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)

	var prologue_btn := Button.new()
	prologue_btn.name = "ReplayPrologueButton"
	prologue_btn.text = I18n.t("REVER PRÓLOGO")
	prologue_btn.custom_minimum_size = Vector2(180, 42)
	prologue_btn.pressed.connect(func() -> void:
		game.play_sfx("ui_click")
		if is_instance_valid(layer):
			layer.queue_free()
		show_prologue(game, true)
	)
	row.add_child(prologue_btn)

	var close_btn := Button.new()
	close_btn.name = "CloseCreditsButton"
	close_btn.text = I18n.t("FECHAR")
	close_btn.custom_minimum_size = Vector2(150, 42)
	close_btn.pressed.connect(func() -> void:
		game.play_sfx("ui_click")
		if is_instance_valid(layer):
			layer.queue_free()
	)
	row.add_child(close_btn)
	close_btn.call_deferred("grab_focus")
	return layer

static func attach_credits_tab(game: Node2D) -> void:
	if not is_instance_valid(game) or not is_instance_valid(game.panel):
		return
	var tabs := game.panel.find_child("Tabs", true, false) as TabContainer
	if not is_instance_valid(tabs) or tabs.has_node("Créditos"):
		return
	var tab := VBoxContainer.new()
	tab.name = "Créditos"
	tab.add_theme_constant_override("separation", 10)
	tabs.add_child(tab)
	tabs.set_tab_title(tabs.get_tab_count() - 1, I18n.t("Créditos"))

	var heading := Label.new()
	heading.text = I18n.t("ONE MORE ORBIT — EQUIPE & HISTÓRIA")
	heading.add_theme_font_size_override("font_size", 20)
	heading.add_theme_color_override("font_color", Color("ffe58a"))
	tab.add_child(heading)

	var info := Label.new()
	info.text = I18n.t("Vencedor em 1º lugar na Game Jam+ • Build de Incubação v0.4.5\nDesenvolvido em Godot 4.7.2 Standard (GDScript / gl_compatibility).\n\nEquipe Noctir (Honorato1337): Programação, Game Design, Pixel Art, Narrativa e Áudio.\nCampanha oficial: Marte (Ato I) → Júpiter (Ato II) → Netuno (Ato II) → Nexo de Argos (Ato III).")
	info.autowrap_mode = TextServer.AUTOWRAP_WORD
	info.add_theme_font_size_override("font_size", 17)
	info.add_theme_color_override("font_color", Color("dce8f5"))
	tab.add_child(info)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 12)
	tab.add_child(actions)

	var open_credits := Button.new()
	open_credits.name = "OpenCreditsButton"
	open_credits.text = I18n.t("VER CRÉDITOS COMPLETOS")
	open_credits.custom_minimum_size = Vector2(230, 42)
	open_credits.pressed.connect(func() -> void:
		game.play_sfx("ui_click")
		show_credits(game)
	)
	actions.add_child(open_credits)

	var open_prologue := Button.new()
	open_prologue.name = "OpenPrologueButton"
	open_prologue.text = I18n.t("REVER PRÓLOGO")
	open_prologue.custom_minimum_size = Vector2(180, 42)
	open_prologue.pressed.connect(func() -> void:
		game.play_sfx("ui_click")
		show_prologue(game, true)
	)
	actions.add_child(open_prologue)

static func _panel_style(border_color: Color) -> StyleBox:
	var style := StyleBoxTexture.new()
	style.texture = preload("res://assets/ui/organic/panel_card_32x32.png")
	style.texture_margin_left = 13.0
	style.texture_margin_top = 13.0
	style.texture_margin_right = 13.0
	style.texture_margin_bottom = 13.0
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	style.modulate_color = Color.WHITE.lerp(border_color, 0.22)
	return style
