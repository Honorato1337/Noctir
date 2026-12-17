extends Control

const I18n = preload("res://scripts/core/i18n.gd")

const Attributes = preload("res://scripts/ui/attribute_panel.gd")
const PRISM = preload("res://assets/items/resources/prism.png")
const COIN = preload("res://assets/items/coin_32x32.png")
const ATTRIBUTE_INDEX := {"health": 0, "damage": 1, "rate": 2, "speed": 3, "time": 5}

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
		button.custom_minimum_size.y = 168
		var box := button.get_node("Margin/Box") as VBoxContainer
		box.add_theme_constant_override("separation", 3)
		var title := button.find_child("ModuleTitle%d" % index) as Label
		add_icon_row(title, "UpgradeIcon", 40)
		var price := button.find_child("ModuleCost%d" % index) as Label
		add_icon_row(price, "PriceIcon", 26).texture = COIN
		var summary := button.find_child("ModuleDesc%d" % index) as Label
		summary.show()
		summary.add_theme_constant_override("line_spacing", 0)
		summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		summary.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		summary.add_theme_font_size_override("font_size", mini(22, roundi(19 * scale_factor)))
		price.add_theme_font_size_override("font_size", mini(27, roundi(22 * scale_factor)))
	find_child("Notice").text = ""
	find_child("InventoryTitle").text = I18n.t("CARGA")
	for row in [find_child("Supplies"), find_child("GroundEquipment")]:
		for button: Button in row.get_children():
			button.add_theme_font_size_override("font_size", 18)
			button.custom_minimum_size.y = 62
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			var price := Label.new()
			price.name = "SupplyPrice"
			price.add_theme_font_size_override("font_size", 21)
			price.add_theme_color_override("font_color", Color("ffd173"))
			button.add_child(price)
			var coin := add_icon_row(price, "Coin", 22)
			coin.texture = COIN
			var row_price := coin.get_parent() as HBoxContainer
			row_price.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
			row_price.offset_left = -75
			row_price.offset_right = -12
			row_price.offset_top = -16
			row_price.offset_bottom = 16
			row_price.alignment = BoxContainer.ALIGNMENT_END
			row_price.add_theme_constant_override("separation", 4)
	if is_instance_valid(game.training):
		find_child("Notice").text = I18n.t("Treino • Compre uma melhoria antes do embarque.")

func summary_for(game: Node2D, index: int) -> String:
	var base := _base_summary(game,index)
	var evolution: String = game.player.evolution.hint(game.player,game.shop_stock[index].key)
	if evolution != "" and not game.shop_purchased[index]:
		return base + "\nEco · " + evolution
	return base

func _base_summary(game: Node2D, index: int) -> String:
	var player = game.player
	if game.shop_purchased[index]:
		return ""
	match game.shop_stock[index].key:
		"health":
			var healed := mini(player.max_health + 1 - player.health, 2 + game.progression.prestige_cycles)
			return I18n.t("Vida máx. +1") + "\n" + I18n.tf("Cura +%d", [healed])
		"rate", "damage": return game.equipped_comparison(game.shop_stock[index].key)
		"spread": return I18n.t("+2 tiros • −15% por tiro")
		"speed": return I18n.t("Movimento +18%") + "\nDash %.2f → %.2f s" % [player.dash_recharge, maxf(0.6, player.dash_recharge * 0.85)]
		"time":
			if game.run_mode == "endless": return I18n.t("+1 de vida" if game.upgrade_compatible("time") else "Vida cheia")
			return I18n.tf("Tempo base +%d s", [8]) + ("\n" + I18n.t("+1 de vida") if player.health < player.max_health else "")
	return I18n.t(game.shop_stock[index].desc)


func add_icon_row(label: Label, icon_name: String, width: int) -> TextureRect:
	var box := label.get_parent()
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	row.owner = self
	box.move_child(row, label.get_index())
	var image := TextureRect.new()
	image.name = icon_name
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size = Vector2(width, width)
	row.add_child(image)
	image.owner = self
	label.reparent(row, false)
	label.owner = self
	return image

func update_supply(button: Button, cost: int, sold: bool) -> void:
	var price := button.find_child("SupplyPrice") as Label
	price.text = "×" if sold else str(cost)
	button.find_child("Coin").visible = not sold
	price.get_parent().modulate.a = 0.55 if button.disabled else 1.0

func update_offer(index: int, key: String, available: bool) -> void:
	var button := find_child("Choice%d" % (index + 1)) as Button
	var icon := button.find_child("UpgradeIcon", true, false) as TextureRect
	icon.texture = PRISM if key == "spread" else Attributes.icon(ATTRIBUTE_INDEX[key])
	button.find_child("PriceIcon", true, false).visible = available
	icon.modulate = Color.WHITE if available else Color("81999a")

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
