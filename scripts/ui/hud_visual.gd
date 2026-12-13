extends Control

const I18n = preload("res://scripts/core/i18n.gd")
const Weapons = preload("res://scripts/combat/weapon_catalog.gd")
const PixelPreview = preload("res://scripts/ui/ui_pixel_preview.gd")
const BLUE := Color("79cfff")
const ORANGE := Color("ffad62")
const ACTIONS := ["fire","dash","rewind","berserk","slot_one","slot_two","slot_three","switch_weapon"]
var hud: Control
var game: Node2D
var info_button: Button
var info_panel: PanelContainer
var info_text: Label
var objective: Label
var status_line: Label
var urgency: Label
var weapon_panel: PanelContainer
var weapon_name: Label
var weapon_stats: Label
var weapon_image: Control
var swap_hint: Label
var extract_banner: PanelContainer
var extract_label: Label
var boss_banner: PanelContainer
var boss_banner_title: Label
var boss_banner_sub: Label
var boss_banner_timer := 0.0
var weapon_buttons: Array[Button] = []
var weapon_images: Array[Control] = []
var weapon_keys: Array[String] = ["",""]
var displayed_key := ""
var blocked_until := -1
var held_actions: Array[String] = []
var pointer_activation := false
var style_cache: Dictionary = {}

func panel_style(accent: Color = Color("45556c")) -> StyleBoxFlat:
	if style_cache.has(accent): return style_cache[accent]
	var style := StyleBoxFlat.new()
	style.bg_color = Color("141f2eed")
	style.border_color = accent
	style.set_border_width_all(1)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	style_cache[accent] = style
	return style

func label_for(parent: Node, text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size",font_size)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	parent.add_child(label)
	return label

func _ready() -> void:
	# Do not intercept gameplay before the first layout/update has positioned UI.
	visible = false
	name = "VisualHUD"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_button = Button.new()
	info_button.name = "RunDetailsButton"
	info_button.text = "i"
	info_button.tooltip_text = ""
	info_button.add_theme_font_size_override("font_size",24)
	info_button.add_theme_stylebox_override("normal",panel_style())
	info_button.gui_input.connect(mark_ui_input)
	info_button.pressed.connect(toggle_details)
	add_child(info_button)
	info_panel = PanelContainer.new()
	info_panel.name = "RunDetails"
	info_panel.add_theme_stylebox_override("panel",panel_style())
	info_panel.hide()
	add_child(info_panel)
	info_text = label_for(info_panel,"",18)
	info_text.custom_minimum_size.x = 304
	objective = label_for(self,"",22)
	objective.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	objective.add_theme_color_override("font_color",Color("dbeaf3"))
	status_line = label_for(self, "", 16)
	status_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_line.add_theme_color_override("font_color", Color("9bb4c9"))
	urgency = label_for(self,"",20)
	urgency.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	urgency.add_theme_color_override("font_color",Color("ffaa6e"))
	for index in 2:
		var button := Button.new()
		button.name = "WeaponReserve" if index == 0 else "WeaponPrimary"
		button.tooltip_text = ""
		button.add_theme_stylebox_override("normal",panel_style())
		button.gui_input.connect(mark_ui_input)
		button.pressed.connect(select_weapon.bind(index))
		add_child(button)
		var image := PixelPreview.new()
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(image)
		weapon_buttons.append(button)
		weapon_images.append(image)
	swap_hint = label_for(self,"",16)
	swap_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	weapon_panel = PanelContainer.new()
	weapon_panel.name = "WeaponInspection"
	weapon_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	weapon_panel.add_theme_stylebox_override("panel",panel_style(Color("78b5c4")))
	weapon_panel.hide()
	add_child(weapon_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",8)
	weapon_panel.add_child(box)
	weapon_image = PixelPreview.new()
	weapon_image.custom_minimum_size = Vector2(300,80)
	box.add_child(weapon_image)
	weapon_name = label_for(box,"",20)
	weapon_name.custom_minimum_size.x = 300
	weapon_stats = label_for(box,"",17)
	weapon_stats.custom_minimum_size.x = 300
	extract_banner = PanelContainer.new()
	extract_banner.name = "ExtractBanner"
	extract_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	extract_banner.add_theme_stylebox_override("panel", panel_style(Color("71e4c5")))
	extract_banner.hide()
	add_child(extract_banner)
	extract_label = label_for(extract_banner, "", 24)
	extract_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	extract_label.add_theme_font_override("font", preload("res://fonts/interface_title.tres"))
	boss_banner = PanelContainer.new()
	boss_banner.name = "BossBanner"
	boss_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_banner.add_theme_stylebox_override("panel", panel_style(Color("ff786e")))
	boss_banner.hide()
	add_child(boss_banner)
	var boss_box := VBoxContainer.new()
	boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_box.add_theme_constant_override("separation", 2)
	boss_banner.add_child(boss_box)
	boss_banner_title = label_for(boss_box, "", 26)
	boss_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_banner_title.add_theme_font_override("font", preload("res://fonts/interface_title.tres"))
	boss_banner_sub = label_for(boss_box, "", 16)
	boss_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_banner_sub.add_theme_color_override("font_color", Color("dce8f5"))

func mark_ui_input(event: InputEvent) -> void:
	# Gameplay keyboard bindings retain priority over the HUD's focused buttons.
	# Enter and controller accept still confirm UI, as in the other menus.
	if event is InputEventKey and event.keycode not in [KEY_ENTER,KEY_KP_ENTER]:
		for action: String in ACTIONS:
			if event.is_action_pressed(action):
				pointer_activation = false
				for button in weapon_buttons+[info_button]: button.release_focus()
				get_viewport().set_input_as_handled()
				return
	var accepted: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	accepted = accepted or (event.is_action_pressed("ui_accept") and not event.is_echo())
	if not accepted: return
	pointer_activation = event is InputEventMouseButton
	blocked_until = Engine.get_physics_frames()+2
	for action: String in ACTIONS:
		if Input.is_action_pressed(action) and action not in held_actions: held_actions.append(action)

func toggle_details() -> void:
	info_panel.visible = not info_panel.visible
	if info_panel.visible and is_instance_valid(game): update_game(game)
	if info_panel.visible: info_button.grab_focus()
	else:
		for button in weapon_buttons+[info_button]: button.release_focus()
	release_pointer_focus()

func _input(event: InputEvent) -> void:
	if not visible or not is_instance_valid(game): return
	if event.is_action_pressed("inspect") and not event.is_echo():
		game.controls.last_device = "joypad" if event is InputEventJoypadButton else "keyboard"
		pointer_activation = false
		toggle_details()
		get_viewport().set_input_as_handled()

func blocks_action(action: String) -> bool:
	for index in range(held_actions.size()-1,-1,-1):
		if not Input.is_action_pressed(held_actions[index]): held_actions.remove_at(index)
	if not is_visible_in_tree() or action not in ACTIONS: return false
	if (action == "fire" and Engine.get_physics_frames() <= blocked_until) or action in held_actions: return true
	if action == "fire" and Input.is_action_pressed("fire"):
		var point := get_global_mouse_position()
		var over := info_button.get_global_rect().has_point(point) or (info_panel.visible and info_panel.get_global_rect().has_point(point))
		for button in weapon_buttons: over = over or button.get_global_rect().has_point(point)
		if over:
			held_actions.append("fire")
			return true
	return false

func select_weapon(index: int) -> void:
	if not is_instance_valid(game) or game.state != "playing" or weapon_keys[index].is_empty(): return
	if game.player.weapon_id != weapon_keys[index]: game.player.switch_weapon()
	weapon_panel.hide()
	release_pointer_focus()

func release_pointer_focus() -> void:
	if not pointer_activation: return
	for button in weapon_buttons+[info_button]: button.release_focus()
	pointer_activation = false

func show_weapon(index: int) -> void:
	if not is_instance_valid(game) or not visible or weapon_keys[index].is_empty(): return
	var key := weapon_keys[index]
	if key != displayed_key:
		displayed_key = key
		var data: Dictionary = Weapons.DATA[key]
		weapon_image.texture = Weapons.icon(key)
		weapon_name.text = I18n.t(data.name)
		# Whole-word wrapping; the image and text occupy separate VBox rows.
		weapon_stats.text = Weapons.compact_stats(key)
	weapon_panel.show()

func hide_weapon_if_unused() -> void:
	call_deferred("finish_hide_weapon")

func finish_hide_weapon() -> void:
	for button in weapon_buttons:
		if button.has_focus() or button.get_global_rect().has_point(get_global_mouse_position()): return
	weapon_panel.hide()

func update_game(current_game: Node2D) -> void:
	game = current_game
	var touch: bool = game.controls.touch_enabled()
	if touch:
		visible = false
		for node_name in ["TopBar","Planet","Timer","Coins","Score","Counters"]: hud.get_node(node_name).show()
		return
	if not is_instance_valid(game.player):
		visible = false
		return
	var view := get_viewport_rect().size
	position = -hud.position
	size = view
	visible = game.state in ["playing","cleared","exit"]
	if not visible:
		info_panel.hide()
		weapon_panel.hide()
		return
	for node_name in ["TopBar","Planet","Timer","Coins","Score","Counters","Contract","Chances"]:
		hud.get_node(node_name).hide()
	var margin := hud.position
	var mini_tut: Control = hud.get_node("MiniTutorial")
	mini_tut.position = Vector2(view.x * 0.5 - 512.0, 80.0) - margin
	hud.weapon_swap.hide()
	var health: Control = hud.get_node("Health")
	health.position = Vector2(24,16)-margin
	health.size = Vector2(260,52)
	for pair: Array in [["SlotOne",0],["SlotTwo",1],["SlotThree",2]]:
		var slot: Control = hud.get_node(pair[0])
		slot.position = Vector2(view.x-232+int(pair[1])*72,view.y-88)-margin
		slot.tooltip_text = ""
		var tint := ORANGE if int(pair[1]) == 2 else BLUE
		if slot.accent != tint:
			slot.accent = tint
			slot.queue_redraw()
	hud.get_node("Echo").hide()
	hud.get_node("EchoCard").position = Vector2(24,view.y-88)-margin
	hud.get_node("Echo").position = hud.get_node("EchoCard").position+Vector2(-8,64)
	hud.get_node("BerserkCard").position = Vector2(104,view.y-88)-margin
	var dash: Control = hud.get_node("DashCard")
	dash.position = Vector2(184,view.y-88)-margin
	dash.size = Vector2(204,48)
	var dash_label: Label = hud.get_node("DashCard/DashStatus")
	dash_label.position = Vector2(10,5)
	dash_label.size = Vector2(184,26)
	dash_label.add_theme_font_size_override("font_size",15)
	hud.get_node("DashCard/DashCooldown").position = Vector2(10,36)
	hud.get_node("DashCard/DashCooldown").size = Vector2(184,4)
	info_button.position = Vector2(view.x-68,22)
	info_button.tooltip_text = ""
	info_button.size = Vector2(44,44)
	info_panel.position = Vector2(view.x-352,80)
	info_panel.size = Vector2(328,0)
	if info_panel.visible:
		info_text.text = "%s\n%s  %s\n%s\n%s\n%s  %d / %d\n\n%s\n\n%s" % [I18n.t(game.planet().name), I18n.t("TEMPO").capitalize(), hud.get_node("Timer").text, hud.get_node("Score").text, hud.get_node("Coins").text, I18n.t("Chances"), game.run_chances_left, game.RUN_CHANCES, game.contracts.details_text() if not game.contracts.kind.is_empty() else game.contracts.unavailable_text(), game.controls.tutorial()]
	objective.position = Vector2(maxf(290,view.x*.5-220),24)
	objective.size = Vector2(440,36)
	if game.state == "cleared":
		objective.text = I18n.t("EXTRAÇÃO / %02ds" % ceili(game.collection_left))
	elif is_instance_valid(game.training):
		objective.text = I18n.t("TREINO  %d / 6" % mini(6,game.training.step+1))
	elif game.experimental_mode and is_instance_valid(game.expedition):
		objective.text = I18n.t("NINHOS  %d / 7" % game.expedition.required_destroyed)
		if game.expedition.in_dungeon(): objective.text = I18n.t("DUNGEON / GUARDIÃO")
		elif not game.expedition.boss_started: objective.text = I18n.t("NINHOS  %d / 7 / PRESSÃO %d" % [game.expedition.required_destroyed, game.expedition.director.pressure])
		if game.expedition.boss_started: objective.text = I18n.t("BOSS FINAL")
		elif game.expedition.gate_open: objective.text = I18n.t("PASSAGEM LIBERADA")
	elif game.run_mode == "endless": objective.text = I18n.t("HORDA  %d" % game.survival.wave)
	else: objective.text = I18n.t("HORDA  /  %d RESTANTES" % (game.pending+game.enemies.get_child_count()))
	status_line.position = objective.position + Vector2(-90, 28)
	status_line.size = Vector2(620, 22)
	status_line.text = "%s  ·  %s %s  ·  %s %s  ·  %d %s" % [hud.get_node("Planet").text, I18n.t("TEMPO"), hud.get_node("Timer").text, I18n.t("MOEDAS"), ("∞" if game.developer_unlocked else str(game.loot.coins)), game.run_chances_left, I18n.t("CHANCES")]
	urgency.position = objective.position+Vector2(0,48)
	urgency.size = Vector2(440,28)
	urgency.visible = game.state == "playing" and not game.experimental_mode and not game.practice_mode and game.run_mode != "endless" and game.time_left < 15
	urgency.text = I18n.t("TEMPO  %02ds" % ceili(game.time_left))
	var message: Label = hud.get_node("Message")
	message.autowrap_mode = TextServer.AUTOWRAP_WORD
	message.add_theme_font_size_override("font_size",20)
	message.position = Vector2(view.x*.5-380,132)-margin
	message.size = Vector2(760,54)
	# Keep existing boss bars, extraction prompts, cooldowns and save warning layers.
	weapon_keys.assign([game.player.sidearm,game.player.primary])
	for index in 2:
		var button := weapon_buttons[index]
		button.position = Vector2(view.x*.5-120+index*132,view.y-90)
		button.size = Vector2(108,66)
		button.disabled = weapon_keys[index].is_empty() or game.state != "playing"
		var active: bool = weapon_keys[index] == game.player.weapon_id
		var normal := panel_style(Color("78fae6") if active else Color("45556c"))
		if button.get_theme_stylebox("normal") != normal: button.add_theme_stylebox_override("normal",normal)
		var hover := panel_style(Color("91c7d2"))
		if button.get_theme_stylebox("hover") != hover: button.add_theme_stylebox_override("hover",hover)
		var focus := panel_style(Color("78fae6"))
		if button.get_theme_stylebox("focus") != focus: button.add_theme_stylebox_override("focus",focus)
		button.tooltip_text = ""
		weapon_images[index].position = Vector2(8,7)
		weapon_images[index].size = Vector2(92,48)
		if not weapon_keys[index].is_empty():
			if weapon_images[index].get_meta("key","") != weapon_keys[index]:
				weapon_images[index].set_meta("key",weapon_keys[index])
				weapon_images[index].texture = Weapons.icon(weapon_keys[index])
		else: weapon_images[index].texture = null
	swap_hint.position = Vector2(view.x*.5-120,view.y-22)
	swap_hint.size = Vector2(240,22)
	swap_hint.text = I18n.t("[%s] TROCAR" % game.controls.hint("switch_weapon"))
	weapon_panel.size = Vector2(328,0)
	weapon_panel.position = Vector2(clampf(view.x*.5-164,16,view.x-344),maxf(94,view.y-110-weapon_panel.get_combined_minimum_size().y))
	var exp_exit: bool = game.experimental_mode and is_instance_valid(game.expedition) and game.expedition.boss_started and (not is_instance_valid(game.expedition.final_boss) or game.expedition.final_boss.is_queued_for_deletion())
	var show_extract: bool = game.state in ["cleared", "exit"] or exp_exit
	extract_banner.visible = show_extract
	if show_extract:
		var near_exit: bool = exp_exit or (is_instance_valid(game.player) and game.player.position.distance_to(game.portal) < game.EXTRACTION_RANGE)
		var key_hint: String = game.controls.hint("interact")
		var pulse_bright: bool = not game.preferences.access.reduce_flashes and int(Time.get_ticks_msec() / 220) % 2 == 0
		if near_exit:
			extract_label.text = I18n.t("APERTE [%s] PARA TERMINAR A FASE!" % key_hint)
			extract_label.add_theme_color_override("font_color", Color("ffe885") if pulse_bright else Color("ffffff"))
			extract_banner.add_theme_stylebox_override("panel", panel_style(Color("ffe27a")))
		else:
			extract_label.text = I18n.t("VÁ ATÉ O %s E APERTE [%s] PARA TERMINAR A FASE" % [game.extraction_name(), key_hint])
			extract_label.add_theme_color_override("font_color", Color("71e4c5"))
			extract_banner.add_theme_stylebox_override("panel", panel_style(Color("71e4c5")))
		var banner_w := clampf(view.x - 160.0, 420.0, 660.0)
		extract_banner.custom_minimum_size = Vector2(banner_w, 52.0)
		extract_banner.position = Vector2(view.x * 0.5 - banner_w * 0.5, 86.0)
		extract_banner.size = Vector2(banner_w, 0.0)

func _process(delta: float) -> void:
	if boss_banner_timer <= 0.0 or not is_instance_valid(boss_banner):
		return
	if is_instance_valid(game) and game.state != "playing":
		boss_banner_timer = 0.0
		boss_banner.hide()
		return
	# Give time-critical warnings precedence over the introduction.
	var message: Label = hud.get_node("Message")
	boss_banner.visible = message.text.is_empty()
	boss_banner_timer = maxf(0.0, boss_banner_timer - delta)
	if boss_banner_timer <= 0.0:
		boss_banner.hide()
		return
	var view := get_viewport_rect().size
	var w := clampf(view.x - 220.0, 380.0, 640.0)
	boss_banner.custom_minimum_size = Vector2(w, 0.0)
	boss_banner.position = Vector2(view.x * 0.5 - w * 0.5, 148.0)
	boss_banner.size = Vector2(w, 0.0)
	boss_banner.modulate.a = clampf(boss_banner_timer * 2.0, 0.0, 1.0)

func show_boss_banner(title_text: String, subtitle_text: String = "", accent: Color = Color("ff786e"), duration: float = 2.6) -> void:
	if not is_instance_valid(boss_banner):
		return
	boss_banner_title.text = I18n.t(title_text)
	boss_banner_title.add_theme_color_override("font_color", accent)
	boss_banner_sub.text = I18n.t(subtitle_text)
	boss_banner_sub.visible = not subtitle_text.is_empty()
	boss_banner.add_theme_stylebox_override("panel", panel_style(accent))
	boss_banner_timer = minf(duration, 1.8)
	boss_banner.modulate.a = 1.0
	var view := get_viewport_rect().size
	var w := clampf(view.x - 220.0, 380.0, 640.0)
	boss_banner.custom_minimum_size = Vector2(w, 0.0)
	boss_banner.position = Vector2(view.x * 0.5 - w * 0.5, 148.0)
	boss_banner.visible = hud.get_node("Message").text.is_empty() or game.state != "playing"
