extends Control

const I18n = preload("res://scripts/core/i18n.gd")

var details: PanelContainer
var description: Label
var keyboard_navigation := false
var touch_mode := false

func configure(game: Node2D) -> void:
	touch_mode = game.controls.touch_enabled()
	var scale_factor: float = game.preferences.text_scale()
	var timer: Label = find_child("ShopTimer")
	timer.add_theme_font_size_override("font_size", mini(48, roundi(34 * scale_factor)))
	find_child("Wallet").add_theme_font_size_override("font_size", mini(30, roundi(22 * scale_factor)))
	for index in range(1, 4):
		var button: Button = find_child("Choice%d" % index)
		button.custom_minimum_size.y = 140
		var box := button.get_node("Margin/Box") as VBoxContainer
		box.add_theme_constant_override("separation", 3)
		var summary := button.find_child("ModuleDesc%d" % index) as Label
		summary.show()
		summary.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		summary.add_theme_font_size_override("font_size", mini(22, roundi(19 * scale_factor)))
		button.find_child("ModuleCost%d" % index).add_theme_font_size_override("font_size", mini(27, roundi(22 * scale_factor)))
	find_child("Notice").text = I18n.t("Escolha para comprar. A partida continua ao zerar o tempo.")
	if is_instance_valid(game.training):
		find_child("Notice").text = I18n.t("Treino • Compre uma melhoria antes do embarque.")

func summary_for(game: Node2D, index: int) -> String:
	var player = game.player
	if game.shop_purchased[index]:
		return I18n.t("Ativo nesta expedição")
	match game.shop_stock[index].key:
		"health":
			var healed := mini(player.max_health + 1 - player.health, 2 + game.progression.prestige_cycles)
			return I18n.tf("Vida máx. %d → %d", [player.max_health, player.max_health + 1]) + "\n" + I18n.tf("Cura +%d", [healed])
		"damage": return I18n.tf("Dano %.2f → %.2f", [player.damage, player.damage * 1.35])
		"spread": return I18n.t("+2 tiros • −15% por tiro")
		"speed": return I18n.tf("Velocidade %d → %d", [roundi(player.speed), roundi(player.speed * 1.18)]) + "\nDash %.2f → %.2f s" % [player.dash_recharge, maxf(0.6, player.dash_recharge * 0.85)]
		"rate": return I18n.tf("Tiro %.3f → %.3f s", [player.interval, maxf(0.07, player.interval * 0.8)]) + "\n" + I18n.t("−5% de velocidade")
		"time":
			if game.run_mode == "endless": return I18n.t("+1 de vida")
			return I18n.tf("Tempo base +%d s", [8]) + "\n" + I18n.t("+1 de vida")
	return I18n.t(game.shop_stock[index].desc)


func show_touch_effects(game: Node2D) -> void:
	if not touch_mode: return
	var effects := {
		"BombButton": I18n.t("Dano em área"),
		"ShieldButton": I18n.t("Proteção • 5 s"),
		"OverdriveButton": I18n.t("Dano e cadência • 9 s"),
		"RepairButton": I18n.t("Cura imediata"),
	}
	for kind in game.deployables.DATA:
		var seconds: float = game.deployables.DATA[kind].life * game.progression.device_duration_factor(game.progression.levels.device_life)
		effects[kind.capitalize() + "Button"] = I18n.tf("Duração %.1f s", [seconds])
	for key in effects:
		var button := find_child(key) as Button
		button.add_theme_font_size_override("font_size", 19)
		button.custom_minimum_size.y = 60
		button.text += "\n" + effects[key]

func _ready() -> void:
	details = PanelContainer.new()
	details.z_index = 100
	details.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.custom_minimum_size.x = 370
	var box := StyleBoxFlat.new()
	box.bg_color = Color("080f15")
	box.border_color = Color("6ce3d1")
	box.set_border_width_all(2)
	box.content_margin_left = 16
	box.content_margin_right = 16
	box.content_margin_top = 12
	box.content_margin_bottom = 12
	details.add_theme_stylebox_override("panel", box)
	add_child(details)
	description = Label.new()
	description.custom_minimum_size.x = 330
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 22)
	description.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.add_child(description)
	details.hide()
	for control in find_children("*", "Control", true, false):
		if control is Button or control.name.begins_with("StoreSlot"):
			control.mouse_entered.connect(func():
				if not touch_mode: show_details(control))
			control.mouse_exited.connect(details.hide)
			control.focus_entered.connect(func():
				if keyboard_navigation:
					show_details(control))
			control.focus_exited.connect(details.hide)
	refresh_details()

func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
		keyboard_navigation = true
	elif event is InputEventMouseMotion or event is InputEventScreenTouch:
		if keyboard_navigation:
			details.hide()
		keyboard_navigation = false

func refresh_details() -> void:
	details.hide()
	for control in find_children("*", "Control", true, false):
		if not control.tooltip_text.is_empty():
			control.set_meta("specifications", control.tooltip_text)
			control.tooltip_text = ""

func show_details(control: Control) -> void:
	# Move native tooltip text into this shared, keyboard-accessible popup.
	if not control.tooltip_text.is_empty():
		control.set_meta("specifications", control.tooltip_text)
		control.tooltip_text = ""
	description.text = I18n.t(str(control.get_meta("specifications", "")))
	if description.text.is_empty():
		details.hide()
		return
	details.reset_size()
	var at := control.get_global_rect().end + Vector2(-control.size.x, 8)
	var bounds := get_viewport_rect().size
	at.x = clampf(at.x, 16, bounds.x - 390)
	at.y = minf(at.y, bounds.y - details.size.y - 16)
	details.global_position = at
	details.show()
