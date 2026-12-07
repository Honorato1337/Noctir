extends RefCounted


static func attach(game: Node2D) -> void:
	if not is_instance_valid(game) or not is_instance_valid(game.panel) or not is_instance_valid(game.preferences):
		return
	var video := game.panel.find_child("Vídeo", true, false) as VBoxContainer
	if is_instance_valid(video) and not video.has_node("ComfortTitle"):
		video.add_theme_constant_override("separation", 10)
		var sep := HSeparator.new()
		sep.name = "ComfortSeparator"
		video.add_child(sep)

		var title := Label.new()
		title.name = "ComfortTitle"
		title.text = "CONFORTO VISUAL"
		title.add_theme_font_size_override("font_size", 24)
		video.add_child(title)

		var shake_header := HBoxContainer.new()
		shake_header.name = "ShakeHeader"
		var shake_label := Label.new()
		shake_label.name = "ShakeLabel"
		shake_label.text = "TREMOR DE TELA"
		shake_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		shake_label.add_theme_font_size_override("font_size", 20)
		var shake_value := Label.new()
		shake_value.name = "ShakeValue"
		shake_value.text = "%d%%" % int(round(game.preferences.shake_intensity * 100.0))
		shake_header.add_child(shake_label)
		shake_header.add_child(shake_value)
		video.add_child(shake_header)

		var shake_slider := HSlider.new()
		shake_slider.name = "ShakeSlider"
		shake_slider.min_value = 0.0
		shake_slider.max_value = 100.0
		shake_slider.step = 5.0
		shake_slider.value = round(game.preferences.shake_intensity * 100.0)
		shake_slider.custom_minimum_size = Vector2(0, 34)
		shake_slider.tooltip_text = "Ajusta ou desativa a intensidade do tremor da câmera em impactos e explosões."
		shake_slider.value_changed.connect(func(val: float) -> void:
			if not is_instance_valid(game) or not is_instance_valid(game.preferences):
				return
			game.preferences.shake_intensity = clampf(val / 100.0, 0.0, 1.0)
			if is_instance_valid(shake_value):
				shake_value.text = "%d%%" % int(round(game.preferences.shake_intensity * 100.0))
			if is_instance_valid(game.preferences_timer):
				game.preferences_timer.start()
		)
		video.add_child(shake_slider)

		var damage_check := CheckButton.new()
		damage_check.name = "DamageNumbersCheck"
		damage_check.text = "EXIBIR NÚMEROS DE DANO"
		damage_check.custom_minimum_size = Vector2(0, 44)
		damage_check.button_pressed = game.preferences.show_damage_numbers
		damage_check.tooltip_text = "Mostra ou oculta os números flutuantes de dano sobre os inimigos."
		damage_check.toggled.connect(func(pressed: bool) -> void:
			if not is_instance_valid(game) or not is_instance_valid(game.preferences):
				return
			game.preferences.show_damage_numbers = pressed
			game.play_sfx("ui_click")
			if is_instance_valid(game.preferences_timer):
				game.preferences_timer.start()
		)
		video.add_child(damage_check)

	var controls_tab := game.panel.find_child("Controles", true, false) as VBoxContainer
	if is_instance_valid(controls_tab) and not controls_tab.has_node("AimAssistCheck"):
		var aim_check := CheckButton.new()
		aim_check.name = "AimAssistCheck"
		aim_check.text = "MIRA ASSISTIDA (TOQUE / CONTROLE)"
		aim_check.custom_minimum_size = Vector2(0, 42)
		aim_check.button_pressed = game.preferences.aim_assist
		aim_check.tooltip_text = "Ajuste suave de mira em alvos próximos ao usar controles por toque ou gamepad."
		aim_check.toggled.connect(func(pressed: bool) -> void:
			if not is_instance_valid(game) or not is_instance_valid(game.preferences):
				return
			game.preferences.aim_assist = pressed
			game.play_sfx("ui_click")
			if is_instance_valid(game.preferences_timer):
				game.preferences_timer.start()
		)
		controls_tab.add_child(aim_check)
		var options_node := controls_tab.get_node_or_null("Options")
		if is_instance_valid(options_node):
			controls_tab.move_child(aim_check, options_node.get_index() + 1)
		var scroll := controls_tab.get_node_or_null("Scroll") as ScrollContainer
		if is_instance_valid(scroll):
			scroll.custom_minimum_size.y = 205
	preload("res://scripts/narrative/story_panels.gd").attach_credits_tab(game)
