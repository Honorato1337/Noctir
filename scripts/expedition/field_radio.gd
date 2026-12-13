extends CanvasLayer

class RingGuide extends Control:
	var radius := 190.0
	var slowmo_ratio := 0.0
	var slot_angles: PackedFloat32Array = PackedFloat32Array()

	func _draw() -> void:
		var center := get_viewport_rect().size * 0.5
		draw_circle(center, radius + 36.0, Color(0.03, 0.05, 0.11, 0.42))
		for angle: float in slot_angles:
			var p0 := center + Vector2.from_angle(angle) * 58.0
			var p1 := center + Vector2.from_angle(angle) * (radius - 28.0)
			draw_line(p0, p1, Color(0.27, 0.81, 0.89, 0.28), 2.0)
		draw_arc(center, radius, 0.0, TAU, 64, Color(0.27, 0.81, 0.89, 0.45), 2.0)
		if slowmo_ratio > 0.0:
			draw_arc(center, radius + 12.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(slowmo_ratio, 0.0, 1.0), 64, Color(0.49, 0.95, 1.0, 0.85), 3.0)

const Economy = preload("res://scripts/core/economy.gd")
const I18n = preload("res://scripts/core/i18n.gd")
const PixelPreview = preload("res://scripts/ui/ui_pixel_preview.gd")
const SLOWMO_DURATION := 5.0
const SLOWMO_SCALE := 0.35
const SLOWMO_EASE_OUT := 0.65

var game: Node2D
var expedition: Node2D
var menu: Control
var center_label: Label
var category := ""
var menu_open := false
var anchor := Vector2.ZERO
var emerge := 0.0
var cooldown := 0.0
var delivery := ""
var delivery_category := ""
var delivery_left := 0.0
var cancel_frame := -10
var action_locks: Array[String] = []
var close_frame := -10
var slowmo_left := 0.0
var _ui_anim := 1.0
var _slowmo_tint: ColorRect
var _guide: RingGuide
var _slot_buttons: Array[Button] = []

func _ready() -> void:
	layer = 8
	_slowmo_tint = ColorRect.new()
	_slowmo_tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_slowmo_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slowmo_tint.color = Color(0.05, 0.16, 0.26, 0.0)
	_slowmo_tint.hide()
	add_child(_slowmo_tint)

	menu = Control.new()
	menu.theme = preload("res://ui_theme.tres")
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(menu)
	menu.hide()

func _exit_tree() -> void:
	Engine.time_scale = 1.0

func _hotkey_index(event: InputEvent) -> int:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return -1
	var code: int = event.keycode
	if code >= KEY_1 and code <= KEY_6:
		return code - KEY_1
	if code >= KEY_KP_1 and code <= KEY_KP_6:
		return code - KEY_KP_1
	return -1

func _input(event: InputEvent) -> void:
	if not is_instance_valid(game) or game.state != "playing": return
	if event.is_action_pressed("radio") and not event.is_echo():
		if menu_open: close_menu()
		else: open_menu()
		get_viewport().set_input_as_handled()
	elif menu_open and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		close_menu()
		cancel_frame = Engine.get_physics_frames()+2
		get_viewport().set_input_as_handled()
	elif menu_open:
		var idx := _hotkey_index(event)
		if idx >= 0 and idx < _slot_buttons.size():
			var btn := _slot_buttons[idx]
			if is_instance_valid(btn) and not btn.disabled:
				btn.pressed.emit()
				get_viewport().set_input_as_handled()
			return
		if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT) or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_BACKSPACE):
			if not category.is_empty(): select_category("")
			else: close_menu()
			get_viewport().set_input_as_handled()

func open_menu() -> void:
	if game.state != "playing": return
	var previous_anchor := anchor
	anchor = game.player.position.snapped(Vector2(2,2))
	for index in 16:
		var candidate: Vector2 = game.player.position+Vector2.from_angle(index*TAU/16)*36
		if game.arena.grow(-50).has_point(candidate) and not game.blocked(candidate,32):
			anchor = candidate.snapped(Vector2(2,2))
			break
	if not delivery.is_empty(): anchor = previous_anchor
	if game.blocked(anchor,18): return
	emerge = .35
	slowmo_left = SLOWMO_DURATION
	_ui_anim = 0.0
	menu_open = true
	category = ""
	menu.show()
	build_menu()

func close_menu() -> void:
	close_frame = Engine.get_physics_frames()+2
	for action in ["fire","dash","rewind","berserk","slot_one","slot_two","slot_three","switch_weapon"]:
		if Input.is_action_pressed(action) and action not in action_locks: action_locks.append(action)
	menu_open = false
	menu.hide()

func blocks_action(action: String) -> bool:
	return menu_open or Engine.get_physics_frames() <= close_frame or action in action_locks

func _radial_button_style(bg: Color, border: Color) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(2)
	st.set_corner_radius_all(6)
	st.content_margin_left = 6
	st.content_margin_right = 6
	st.content_margin_top = 4
	st.content_margin_bottom = 4
	return st

func build_menu() -> void:
	_slot_buttons.clear()
	for child in menu.get_children():
		menu.remove_child(child)
		child.queue_free()
	var center := get_viewport().get_visible_rect().size*.5
	menu.pivot_offset = center
	_guide = RingGuide.new()
	_guide.radius = 236 if category in ["consumiveis","equipamentos"] else 190
	_guide.slowmo_ratio = slowmo_left / SLOWMO_DURATION
	_guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(_guide)

	var center_panel := PanelContainer.new()
	center_panel.position = center-Vector2(98,58)
	var style := _radial_button_style(Color(0.04, 0.07, 0.13, 0.94), Color("44cee3"))
	center_panel.add_theme_stylebox_override("panel",style)
	menu.add_child(center_panel)
	center_label = Label.new()
	center_label.custom_minimum_size = Vector2(184,84)
	center_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	center_label.add_theme_font_size_override("font_size",16)
	center_panel.add_child(center_label)

	var keys: Array = ["consumiveis","municao","equipamentos","melhorias"] if category.is_empty() else items_for(category)
	var angles := PackedFloat32Array()
	var btn_normal := _radial_button_style(Color(0.06, 0.10, 0.18, 0.94), Color("2a586b"))
	var btn_hover := _radial_button_style(Color(0.10, 0.18, 0.29, 0.98), Color("7ef2ff"))
	var btn_disabled := _radial_button_style(Color(0.05, 0.06, 0.10, 0.78), Color(0.20, 0.24, 0.34, 0.7))

	for index in keys.size():
		var key: String = keys[index]
		var button := Button.new()
		var illustrated: bool = not category.is_empty() and game.loot.ICONS.has(key)
		button.size = Vector2(196,114 if illustrated else 72)
		var angle := -PI/2+index*TAU/keys.size()
		angles.append(angle)
		button.position = center + Vector2.from_angle(angle)*_guide.radius-button.size*.5
		button.add_theme_font_size_override("font_size",17)
		button.add_theme_stylebox_override("normal", btn_normal)
		button.add_theme_stylebox_override("hover", btn_hover)
		button.add_theme_stylebox_override("focus", btn_hover)
		button.add_theme_stylebox_override("disabled", btn_disabled)
		var cat_label: String = I18n.t({"consumiveis":"CONSUMÍVEIS","municao":"MUNIÇÃO","equipamentos":"EQUIPAMENTOS","melhorias":"MELHORIAS"}.get(key,key))
		button.text = "[%d] %s" % [index + 1, cat_label] if category.is_empty() else I18n.t("[%d] %s\n%d MOEDAS" % [index + 1, item_name(key), price(key)])
		if category.is_empty():
			var icon_key: String = {"consumiveis":"bag","municao":"scope","equipamentos":"wrench","melhorias":"bolt"}[key]
			preload("res://scripts/ui/menu_visuals.gd").decorate(button,icon_key)
			button.pressed.connect(select_category.bind(key))
		else:
			button.set_meta("item",key)
			if illustrated: illustrate_item(button,key,index + 1)
			button.disabled = not available(key) or cooldown > 0 or not delivery.is_empty() or (not game.developer_unlocked and game.loot.coins < price(key))
			button.tooltip_text = game.upgrade_comparison(key) if category == "melhorias" else I18n.t("Entrega no chão. Inventário cheio: use ou troque um item primeiro.")
			button.pressed.connect(request.bind(key))
		menu.add_child(button)
		_slot_buttons.append(button)
		if index == 0: button.grab_focus()
	_guide.slot_angles = angles

	var back := Button.new()
	back.text = I18n.t("FECHAR [%s/ESC]" % game.controls.hint("radio")) if category.is_empty() else I18n.t("VOLTAR [RMB]")
	back.position = center+Vector2(-70,62)
	back.size = Vector2(140,42)
	back.add_theme_stylebox_override("normal", btn_normal)
	back.add_theme_stylebox_override("hover", btn_hover)
	back.pressed.connect(close_menu if category.is_empty() else select_category.bind(""))
	menu.add_child(back)
	if keys.is_empty(): back.grab_focus()
	update_label()

func illustrate_item(button: Button, key: String, slot_num: int = 0) -> void:
	# Give the image its own row: long names cannot shrink it into a dot.
	button.text = ""
	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+edge,6)
	button.add_child(margin)
	var rows := VBoxContainer.new()
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_theme_constant_override("separation",2)
	margin.add_child(rows)
	var image := PixelPreview.new()
	image.custom_minimum_size = Vector2(0,50)
	image.texture = game.loot.ICONS[key]
	rows.add_child(image)
	var title_line := ("[%d] %s" % [slot_num, item_name(key)]) if slot_num > 0 else item_name(key)
	for text: String in [title_line, I18n.t("%d MOEDAS" % price(key))]:
		var label := Label.new()
		label.text = text
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.autowrap_mode = TextServer.AUTOWRAP_WORD
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size",15)
		rows.add_child(label)

func select_category(key: String) -> void:
	category = key
	_ui_anim = 0.35
	build_menu()

func items_for(key: String) -> Array:
	match key:
		"consumiveis": return ["medkit","bomb","shield","overdrive"]
		"equipamentos": return ["mine","turret","beacon"]
		"melhorias": return ["spread","rate","health","speed","damage","time"]
	return []

func item_name(key: String) -> String:
	if category != "melhorias": return I18n.t(game.loot.ITEMS[key].name)
	for data: Dictionary in game.Planets.UPGRADES:
		if data.key == key: return I18n.t(data.name)
	return key

func price(key: String) -> int:
	if category == "melhorias":
		return ceili(Economy.MODULE_PRICES[key]*pow(1.35,game.chosen_upgrades.count(key)))
	return Economy.supply_price(key,0)

func available(key: String) -> bool:
	if category == "melhorias": return game.upgrade_compatible(key)
	if category == "equipamentos": return game.deployables.inventory.is_empty()
	return game.loot.slots.has("")

func request(key: String) -> bool:
	if game.state != "playing" or not menu_open or key not in items_for(category): return false
	if cooldown > 0 or not delivery.is_empty() or not available(key) or (not game.developer_unlocked and game.loot.coins < price(key)): return false
	if not game.developer_unlocked: game.loot.coins -= price(key)
	delivery = key
	if is_instance_valid(game.canyon_guidance): game.canyon_guidance.record_tip(4)
	delivery_category = category
	delivery_left = 1.2
	cooldown = 5.0
	close_menu()
	game.play_sfx("purchase")
	game.message = "PEDIDO CONFIRMADO / ENTREGA NO COMUNICADOR"
	game.message_time = 2
	return true

func update_label() -> void:
	if not is_instance_valid(center_label): return
	center_label.text = (I18n.t("MUNIÇÃO ILIMITADA\nSem compra.") if category == "municao" else I18n.t("COMUNICADOR\n%s MOEDAS\n[1-6] ou clique para pedir" % ("∞" if game.developer_unlocked else str(game.loot.coins))))
	if category == "equipamentos" and not game.deployables.inventory.is_empty():
		center_label.text = I18n.t("ESPAÇO [3] OCUPADO\nFeche e coloque o equipamento com [3].")
	if category == "consumiveis" and not game.loot.slots.has(""):
		center_label.text = I18n.t("SLOTS CHEIOS\nFeche e use um item com [1/2].")
	if slowmo_left > 0.0:
		center_label.text += "\n" + I18n.t("TEMPO LENTO %.1fs" % slowmo_left)
	if cooldown > 0: center_label.text += "\n" + I18n.t("Recarga %.1fs" % cooldown)

func _process(delta: float) -> void:
	var real_delta := delta / maxf(0.05, Engine.time_scale)
	if Engine.get_physics_frames() > close_frame:
		for index in range(action_locks.size()-1,-1,-1):
			if not Input.is_action_pressed(action_locks[index]): action_locks.remove_at(index)
	if not is_instance_valid(game) or game.state != "playing":
		if menu_open: close_menu()
		slowmo_left = 0.0
		Engine.time_scale = 1.0
		if is_instance_valid(_slowmo_tint): _slowmo_tint.hide()
		return

	slowmo_left = maxf(0.0, slowmo_left - real_delta)
	var target_scale := 1.0
	if slowmo_left > 0.0:
		target_scale = lerpf(SLOWMO_SCALE, 1.0, 1.0 - slowmo_left / SLOWMO_EASE_OUT) if slowmo_left < SLOWMO_EASE_OUT else SLOWMO_SCALE
	if not game.smoke_mode:
		Engine.time_scale = move_toward(Engine.time_scale, target_scale, real_delta * 6.0)
		var tint_alpha := 0.16 * clampf((1.0 - Engine.time_scale) / (1.0 - SLOWMO_SCALE), 0.0, 1.0)
		if is_instance_valid(_slowmo_tint):
			_slowmo_tint.visible = tint_alpha > 0.005
			_slowmo_tint.color.a = tint_alpha
	else:
		Engine.time_scale = 1.0
		if is_instance_valid(_slowmo_tint): _slowmo_tint.hide()

	emerge = maxf(0,emerge-real_delta)
	cooldown = maxf(0,cooldown-real_delta)
	if not delivery.is_empty():
		delivery_left -= real_delta
		if delivery_left <= 0:
			if delivery_category == "melhorias": game.apply_upgrade(delivery)
			else: game.loot.drop_item(anchor,delivery)
			game.fx.explosion(anchor,Color("78fae6"),20)
			delivery = ""
	if menu_open:
		_ui_anim = minf(1.0, _ui_anim + real_delta * 7.5)
		var eased := 1.0 - pow(1.0 - _ui_anim, 3.0)
		menu.scale = Vector2.ONE * lerpf(0.88, 1.0, eased)
		menu.modulate.a = eased
		if is_instance_valid(_guide):
			_guide.slowmo_ratio = slowmo_left / SLOWMO_DURATION
			_guide.queue_redraw()
		update_label()
		for child in menu.get_children():
			if child is Button and child.has_meta("item"):
				var key: String = child.get_meta("item")
				child.disabled = not available(key) or cooldown > 0 or not delivery.is_empty() or (not game.developer_unlocked and game.loot.coins < price(key))
	expedition.queue_redraw()
