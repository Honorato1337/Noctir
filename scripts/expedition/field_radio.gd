extends CanvasLayer

class RingGuide extends Control:
	var radius := 190.0
	func _draw() -> void:
		draw_arc(get_viewport_rect().size*.5,radius,0,TAU,64,Color(.44,.9,.82,.5),2)

const Economy = preload("res://scripts/core/economy.gd")
const PixelPreview = preload("res://scripts/ui/ui_pixel_preview.gd")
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

func _ready() -> void:
	layer = 8
	menu = Control.new()
	menu.theme = preload("res://ui_theme.tres")
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(menu)
	menu.hide()

func _input(event: InputEvent) -> void:
	if game.state != "playing": return
	if event.is_action_pressed("radio") and not event.is_echo():
		if menu_open: close_menu()
		else: open_menu()
		get_viewport().set_input_as_handled()
	elif menu_open and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		close_menu()
		cancel_frame = Engine.get_physics_frames()+2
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

func build_menu() -> void:
	for child in menu.get_children():
		menu.remove_child(child)
		child.queue_free()
	var center := get_viewport().get_visible_rect().size*.5
	var guide := RingGuide.new()
	guide.radius = 236 if category in ["consumiveis","equipamentos"] else 190
	guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(guide)
	var center_panel := PanelContainer.new()
	center_panel.position = center-Vector2(93,55)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("080f15")
	style.border_color = Color("53a1ad")
	style.set_border_width_all(1)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	center_panel.add_theme_stylebox_override("panel",style)
	menu.add_child(center_panel)
	center_label = Label.new()
	center_label.custom_minimum_size = Vector2(174,82)
	center_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	center_label.add_theme_font_size_override("font_size",16)
	center_panel.add_child(center_label)
	var keys: Array = ["consumiveis","municao","equipamentos","melhorias"] if category.is_empty() else items_for(category)
	for index in keys.size():
		var key: String = keys[index]
		var button := Button.new()
		var illustrated: bool = not category.is_empty() and game.loot.ICONS.has(key)
		button.size = Vector2(190,112 if illustrated else 72)
		button.position = center + Vector2.from_angle(-PI/2+index*TAU/keys.size())*guide.radius-button.size*.5
		button.add_theme_font_size_override("font_size",18)
		button.text = {"consumiveis":"CONSUMÍVEIS","municao":"MUNIÇÃO","equipamentos":"EQUIPAMENTOS","melhorias":"MELHORIAS"}.get(key,key) if category.is_empty() else item_name(key)+"\n%d MOEDAS" % price(key)
		if category.is_empty():
			var icon_key: String = {"consumiveis":"bag","municao":"scope","equipamentos":"wrench","melhorias":"bolt"}[key]
			preload("res://scripts/ui/menu_visuals.gd").decorate(button,icon_key)
			button.pressed.connect(select_category.bind(key))
		else:
			button.set_meta("item",key)
			if illustrated: illustrate_item(button,key)
			button.disabled = not available(key) or cooldown > 0 or not delivery.is_empty() or (not game.developer_unlocked and game.loot.coins < price(key))
			button.tooltip_text = game.upgrade_comparison(key) if category == "melhorias" else "Entrega no chão. Inventário cheio: use ou troque um item primeiro."
			button.pressed.connect(request.bind(key))
		menu.add_child(button)
		if index == 0: button.grab_focus()
	var back := Button.new()
	back.text = "FECHAR [%s/ESC]" % game.controls.hint("radio") if category.is_empty() else "VOLTAR"
	back.position = center+Vector2(-65,60)
	back.size = Vector2(130,44)
	back.pressed.connect(close_menu if category.is_empty() else select_category.bind(""))
	menu.add_child(back)
	if keys.is_empty(): back.grab_focus()
	update_label()

func illustrate_item(button: Button, key: String) -> void:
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
	image.custom_minimum_size = Vector2(0,52)
	image.texture = game.loot.ICONS[key]
	rows.add_child(image)
	for text: String in [item_name(key),"%d MOEDAS" % price(key)]:
		var label := Label.new()
		label.text = text
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.autowrap_mode = TextServer.AUTOWRAP_WORD
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size",16)
		rows.add_child(label)

func select_category(key: String) -> void:
	category = key
	build_menu()

func items_for(key: String) -> Array:
	match key:
		"consumiveis": return ["medkit","bomb","shield","overdrive"]
		"equipamentos": return ["mine","turret","beacon"]
		"melhorias": return ["spread","rate","health","speed","damage","time"]
	return []

func item_name(key: String) -> String:
	if category != "melhorias": return game.loot.ITEMS[key].name
	for data: Dictionary in game.Planets.UPGRADES:
		if data.key == key: return data.name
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
	center_label.text = ("MUNIÇÃO ILIMITADA\nSem compra." if category == "municao" else "COMUNICADOR\n%s MOEDAS\nMovimento ativo\nEnter / mouse: pedir" % ("∞" if game.developer_unlocked else str(game.loot.coins)))
	if category == "equipamentos" and not game.deployables.inventory.is_empty():
		center_label.text = "ESPAÇO [3] OCUPADO\nFeche e coloque o equipamento com [3]."
	if category == "consumiveis" and not game.loot.slots.has(""):
		center_label.text = "SLOTS CHEIOS\nFeche e use um item com [1/2]."
	if cooldown > 0: center_label.text += "\nRecarga %.1fs" % cooldown

func _process(delta: float) -> void:
	if Engine.get_physics_frames() > close_frame:
		for index in range(action_locks.size()-1,-1,-1):
			if not Input.is_action_pressed(action_locks[index]): action_locks.remove_at(index)
	if game.state != "playing":
		if menu_open: close_menu()
		return
	emerge = maxf(0,emerge-delta)
	cooldown = maxf(0,cooldown-delta)
	if not delivery.is_empty():
		delivery_left -= delta
		if delivery_left <= 0:
			if delivery_category == "melhorias": game.apply_upgrade(delivery)
			else: game.loot.drop_item(anchor,delivery)
			game.fx.explosion(anchor,Color("78fae6"),20)
			delivery = ""
	if menu_open:
		update_label()
		for child in menu.get_children():
			if child is Button and child.has_meta("item"):
				var key: String = child.get_meta("item")
				child.disabled = not available(key) or cooldown > 0 or not delivery.is_empty() or (not game.developer_unlocked and game.loot.coins < price(key))
	expedition.queue_redraw()
