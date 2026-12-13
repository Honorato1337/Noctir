extends VBoxContainer

const I18n = preload("res://scripts/core/i18n.gd")
const Weapons = preload("res://scripts/combat/weapon_catalog.gd")
const PixelPreview = preload("res://scripts/ui/ui_pixel_preview.gd")
const FitLabel = preload("res://scripts/ui/ui_fit_label.gd")
const ACCENT := Color("78fae6")
const TEXT := Color("e1eaf3")
const MUTED := Color("aeb9cc")
const SHORT = {"original":"Precisão para um alvo.","melee":"Arco amplo. Combate próximo.","shotgun":"Cinco chumbos. Forte de perto.","rifle":"Precisão e longo alcance.","smg":"Disparos rápidos em leque.","machinegun":"Fogo contínuo. Movimento −12%."}
var game: Node2D
var maintenance := false
var selected_slot := "primary"
var candidate := "shotgun"
var layout: GridContainer
var choices: GridContainer
var choice_title: Label
var inspector: VBoxContainer
var confirm_button: Button
var slot_buttons: Dictionary = {}
var action_feedback: Label
var _building := false

func _ready() -> void:
	name = "ArsenalPanel"
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation",12)
	build()
	resized.connect(update_layout)
	call_deferred("update_layout")

func box_style(active: bool = false) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("192233") if not active else Color("22323e")
	style.border_color = ACCENT if active else Color("3d4b61")
	style.set_border_width_all(2 if active else 1)
	for edge in ["left","right","top","bottom"]: style.set("content_margin_"+edge,12)
	return style

func words(parent: Node, value: String, font_size: int = 20, lines: int = 2, color: Color = TEXT) -> Label:
	var label := FitLabel.new()
	label.preferred_size = font_size
	label.minimum_size = 16
	label.line_limit = lines
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",color)
	label.text = value
	parent.add_child(label)
	return label

func preview(parent: Node, texture: Texture2D, extent: Vector2) -> Control:
	var image := PixelPreview.new()
	image.texture = texture
	image.custom_minimum_size = extent
	image.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(image)
	return image

func surface(parent: Node, minimum_width: float = 0) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = minimum_width
	panel.size_flags_horizontal = Control.SIZE_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	panel.add_theme_stylebox_override("panel",box_style())
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation",8)
	panel.add_child(box)
	return box

func compatible(key: String, slot: String = "") -> bool:
	if slot.is_empty(): slot = selected_slot
	return Weapons.is_sidearm(key) == (slot == "sidearm")

func equipped(slot: String = "") -> String:
	if slot.is_empty(): slot = selected_slot
	return str(game.progression.sidearm if slot == "sidearm" else game.progression.primary)

func build() -> void:
	_building = true
	layout = GridContainer.new()
	layout.columns = 3
	layout.add_theme_constant_override("h_separation",16)
	layout.add_theme_constant_override("v_separation",16)
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(layout)
	var loadout := VBoxContainer.new()
	loadout.custom_minimum_size.x = 184
	loadout.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	loadout.add_theme_constant_override("separation",10)
	layout.add_child(loadout)
	if is_instance_valid(game.player) and game.player.visual != null:
		preview(loadout,game.player.visual.sprite_frames.get_frame_texture(&"walk",0),Vector2(0,112))
	for slot: String in ["sidearm","primary"]:
		var button := Button.new()
		button.name = "ReserveSlot" if slot == "sidearm" else "PrimarySlot"
		button.custom_minimum_size = Vector2(184,98)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_stylebox_override("normal",box_style(slot == selected_slot))
		button.add_theme_stylebox_override("hover",box_style(true))
		button.add_theme_stylebox_override("focus",box_style(true))
		button.pressed.connect(select_slot.bind(slot,true))
		loadout.add_child(button)
		slot_buttons[slot] = button
		var margin := MarginContainer.new()
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for edge in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+edge,8)
		button.add_child(margin)
		var rows := VBoxContainer.new()
		rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rows.add_theme_constant_override("separation",4)
		margin.add_child(rows)
		var heading := words(rows,I18n.t("RESERVA" if slot == "sidearm" else "PRINCIPAL"),16,1,MUTED)
		heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var key := equipped(slot)
		preview(rows,Weapons.icon(key) if Weapons.DATA.has(key) else null,Vector2(0,32))
		var caption := words(rows,I18n.t(str(Weapons.DATA[key].class)) if Weapons.DATA.has(key) else I18n.t("VAZIO"),18,1)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.tooltip_text = I18n.t("Selecionar arma reserva" if slot == "sidearm" else "Selecionar arma principal")
	var future := surface(loadout)
	words(future,I18n.t("ARMADURA"),16,1,MUTED)
	var armor := Button.new()
	armor.text = I18n.t("ESCOLHER ARMADURA" if game.progression.armor_id.is_empty() else str(preload("res://scripts/station/fabrication.gd").recipes()[game.progression.armor_id].name))
	armor.add_theme_font_size_override("font_size",16)
	armor.custom_minimum_size.y = 54
	armor.pressed.connect(func(): preload("res://scripts/station/fabrication_panel.gd").open(game,"armor_laminate"))
	future.add_child(armor)
	var selection := VBoxContainer.new()
	selection.custom_minimum_size.x = 340
	selection.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selection.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	selection.add_theme_constant_override("separation",12)
	layout.add_child(selection)
	choice_title = words(selection,I18n.t("PRINCIPAL"),20,1,ACCENT)
	choices = GridContainer.new()
	choices.name = "WeaponChoices"
	choices.columns = 2
	choices.add_theme_constant_override("h_separation",10)
	choices.add_theme_constant_override("v_separation",10)
	choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selection.add_child(choices)
	words(selection,I18n.t("Selecione para inspecionar."),16,1,MUTED)
	inspector = surface(layout,268)
	inspector.name = "WeaponInspector"
	inspector.add_theme_constant_override("separation",5)
	var initial := equipped()
	if Weapons.DATA.has(initial) and compatible(initial): candidate = initial
	_building = false
	select_slot(selected_slot,false)

func update_layout() -> void:
	if not is_instance_valid(layout): return
	layout.columns = 3 if size.x >= 880 else 1
	for child in layout.get_children():
		child.size_flags_horizontal = Control.SIZE_EXPAND_FILL if layout.columns == 1 or child == choices.get_parent() else Control.SIZE_FILL

func select_slot(slot: String, take_focus: bool = false) -> void:
	selected_slot = slot
	var current := equipped()
	candidate = current if Weapons.DATA.has(current) and compatible(current) else ("original" if slot == "sidearm" else "shotgun")
	choice_title.text = I18n.t(("CALIBRAR / " if maintenance else "")+("RESERVA" if slot == "sidearm" else "PRINCIPAL"))
	for key: String in slot_buttons: slot_buttons[key].add_theme_stylebox_override("normal",box_style(key == selected_slot))
	for child in choices.get_children(): choices.remove_child(child); child.queue_free()
	for key: String in Weapons.DATA:
		if not compatible(key): continue
		var data: Dictionary = Weapons.DATA[key]
		var button := Button.new()
		button.name = ("Calibrate_" if maintenance else "Equip_")+key
		button.custom_minimum_size = Vector2(164,156)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_stylebox_override("normal",box_style(key == candidate))
		button.add_theme_stylebox_override("hover",box_style(true))
		button.add_theme_stylebox_override("focus",box_style(true))
		button.mouse_entered.connect(inspect.bind(key))
		button.focus_entered.connect(inspect.bind(key))
		button.pressed.connect(inspect.bind(key))
		button.gui_input.connect(choice_input.bind(key))
		button.tooltip_text = I18n.tf("Inspecionar %s", [I18n.t(str(data.name))]) + ("" if maintenance else "\n" + I18n.t("Duplo clique para equipar uma arma adquirida."))
		choices.add_child(button)
		var margin := MarginContainer.new()
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for edge in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+edge,10)
		button.add_child(margin)
		var box := VBoxContainer.new()
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_theme_constant_override("separation",8)
		margin.add_child(box)
		preview(box,Weapons.icon(key),Vector2(0,48))
		var title := words(box,I18n.t(str(data.name)),20,2)
		title.custom_minimum_size.y = 48
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var owned: bool = key in game.progression.owned_weapons
		var status := I18n.t("EQUIPADA") if key == current else ("" if owned else I18n.t("DIAGRAMA / BANCADA"))
		var badge := words(box,status,16,1,ACCENT if owned else Color("ffaa8e"))
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inspect(candidate)
	if take_focus: focus_candidate.call_deferred()

func choice_input(event: InputEvent, key: String) -> void:
	if maintenance or not (event is InputEventMouseButton): return
	if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed or not event.double_click: return
	if not compatible(key): return
	inspect(key)
	# Fast equipment selection uses the existing save/transaction path.
	# Unlocking and calibration retain their explicit priced actions.
	if key not in game.progression.owned_weapons: return
	accept_event()
	confirm()

func calibrated_damage(key: String) -> float:
	return float(Weapons.DATA[key].damage)*(1+int(game.progression.weapon_levels.get(key,0))*.06)

func range_for(key: String) -> int:
	return Weapons.reach(key)

func comparison(value: float, old: float) -> String:
	var difference := value-old
	if is_equal_approx(difference,0): return "="
	return ("↑ +" if difference > 0 else "↓ −")+String.num(absf(difference),2).rstrip("0").rstrip(".")

func inspect(key: String) -> void:
	if _building or not Weapons.DATA.has(key) or not compatible(key): return
	candidate = key
	for button in choices.get_children(): button.add_theme_stylebox_override("normal",box_style(str(button.name).ends_with("_"+key)))
	for child in inspector.get_children(): inspector.remove_child(child); child.queue_free()
	var data: Dictionary = Weapons.DATA[key]
	var level: int = game.progression.weapon_levels.get(key,0)
	preview(inspector,Weapons.icon(key),Vector2(0,88))
	words(inspector,I18n.t("%s · CAL. %d/3" % [I18n.t(str(data.class)),level]),16,2,ACCENT)
	var title := words(inspector,I18n.t(str(data.name)),22,1)
	title.name = "InspectedWeaponName"
	var stats := GridContainer.new()
	stats.columns = 2
	stats.add_theme_constant_override("h_separation",14)
	stats.add_theme_constant_override("v_separation",10)
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inspector.add_child(stats)
	var old := equipped()
	var has_old := Weapons.DATA.has(old)
	var damage := calibrated_damage(key)
	var pellets := maxi(1,int(data.pellets))
	var damage_text := String.num(damage,2)+(" × %d" % pellets if pellets > 1 else "")
	stat(stats,I18n.t("Dano"),damage_text,comparison(damage*pellets,calibrated_damage(old)*maxi(1,int(Weapons.DATA[old].pellets))) if has_old and old != key else I18n.t("por disparo"))
	stat(stats,I18n.t("Cadência"),"%.2f /s" % (1/float(data.interval)),comparison(1/float(data.interval),1/float(Weapons.DATA[old].interval)) if has_old and old != key else "")
	stat(stats,I18n.t("Alcance"),"%d px" % range_for(key),comparison(range_for(key),range_for(old)) if has_old and old != key else "")
	stat(stats,I18n.t("Ataque" if Weapons.archetype(key) == "melee" else "Munição"),I18n.t("Golpe") if Weapons.archetype(key) == "melee" else "∞","")
	words(inspector,I18n.t(str(data.trade) if key in ["laser", "chainsaw"] else str(SHORT[Weapons.archetype(key)])),17,2)
	var passive := words(inspector,Weapons.short_passive(key),17,3,MUTED)
	passive.tooltip_text = I18n.t(str(data.passive))+"\n"+I18n.t(str(data.trade))
	passive.mouse_filter = Control.MOUSE_FILTER_PASS
	inspector.tooltip_text = I18n.t("Valores da arma com calibração. Melhorias do traje e da tentativa são aplicadas no combate.")
	if maintenance:
		var next := I18n.t("CALIBRAÇÃO MÁXIMA") if level >= 3 else I18n.t("Dano %.2f → %.2f" % [damage,float(data.damage)*(1+(level+1)*.06)])
		words(inspector,next,16,2,ACCENT)
	confirm_button = Button.new()
	confirm_button.name = "ConfirmWeaponAction"
	confirm_button.custom_minimum_size.y = 46
	confirm_button.add_theme_font_size_override("font_size",18)
	confirm_button.pressed.connect(confirm)
	inspector.add_child(confirm_button)
	if maintenance:
		confirm_button.text = I18n.t("ABRIR BANCADA")
		confirm_button.disabled = false
	else:
		var owned: bool = key in game.progression.owned_weapons
		confirm_button.text = I18n.t("EQUIPADA" if key == old else ("EQUIPAR" if owned else "VER FABRICAÇÃO"))
		confirm_button.disabled = key == old
	action_feedback = words(inspector,"",16,2,ACCENT)
	action_feedback.hide()
	call_deferred("update_layout")

func stat(parent: Node, title: String, value: String, delta: String) -> void:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation",2)
	parent.add_child(box)
	words(box,title,16,1,MUTED)
	words(box,value,20,1)
	if not delta.is_empty(): words(box,delta,16,1,ACCENT if delta.begins_with("↑") else (Color("ffaa8e") if delta.begins_with("↓") else MUTED))

func focus_candidate() -> void:
	var button := choices.get_node_or_null(("Calibrate_" if maintenance else "Equip_")+candidate)
	if button != null: button.grab_focus()

func confirm() -> void:
	if confirm_button.disabled: return
	var key := candidate
	var slot := selected_slot
	if maintenance or key not in game.progression.owned_weapons:
		preload("res://scripts/station/fabrication_panel.gd").open(game,("tune_" if maintenance else "weapon_")+key)
		return
	if maintenance: game.calibrate_weapon(key)
	else: game.station_equip_weapon(key)
	if not is_instance_valid(game.panel): return
	var next = game.panel.find_child("ArsenalPanel",true,false)
	if next != null and next != self:
		next.select_slot(slot,false)
		next.inspect(key)
		next.focus_candidate.call_deferred()
	elif is_instance_valid(action_feedback):
		action_feedback.text = I18n.t("Compra não confirmada. Verifique o saldo e o salvamento.")
		action_feedback.show()
