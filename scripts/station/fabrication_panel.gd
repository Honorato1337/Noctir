extends VBoxContainer
const I18n = preload("res://scripts/core/i18n.gd")
const Recipes = preload("res://scripts/station/fabrication.gd")
const Resources = preload("res://scripts/expedition/resource_catalog.gd")
const Preview = preload("res://scripts/ui/ui_pixel_preview.gd")
const CATEGORIES := {"mars":"MARTE EXP.","weapon":"ARMAS","calibration":"CALIBRAR","armor":"ARMADURAS","map":"EXPLORAÇÃO"}
var game: Node2D
var kind := "weapon"
var selected := "weapon_shotgun"
var choices: VBoxContainer
var details: VBoxContainer
var layout: GridContainer
var note: Label
static func open(game: Node2D,key: String = "weapon_shotgun") -> void:
	var content = game.StationServices.screen(game,"station_workshop","BANCADA / FABRICAÇÃO","Use os materiais recuperados nas expedições.",game.show_station)
	var board = load("res://scripts/station/fabrication_panel.gd").new()
	board.name = "FabricationPanel"
	board.game = game
	board.selected = key if Recipes.recipes().has(key) else "weapon_shotgun"
	board.kind = Recipes.recipes()[board.selected].kind
	content.add_child(board)
func _ready() -> void:
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation",8)
	add_child(tabs)
	var tab_group := ButtonGroup.new()
	for category: String in CATEGORIES:
		var tab := Button.new()
		tab.text = I18n.t(CATEGORIES[category])
		tab.add_theme_font_size_override("font_size",16)
		tab.custom_minimum_size.y = 40
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.toggle_mode = true
		tab.button_group = tab_group
		tab.button_pressed = category == kind
		tab.pressed.connect(func(): kind = category; refresh())
		tabs.add_child(tab)
	layout = GridContainer.new(); layout.columns = 2; layout.add_theme_constant_override("h_separation",18); layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL; add_child(layout)
	choices = VBoxContainer.new()
	choices.custom_minimum_size.x = 306
	choices.add_theme_constant_override("separation",6)
	layout.add_child(choices)
	details = game.StationServices.card(layout,Color("8bd7ca"))
	var inspector: Control = details.get_parent()
	inspector.custom_minimum_size.x = 330
	inspector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inspector.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	resized.connect(func(): layout.columns = 2 if size.x >= 654 else 1)
	refresh()
func words(parent: Node,text: String,size: int = 18) -> Label:
	var label := Label.new(); label.text = text; label.autowrap_mode = TextServer.AUTOWRAP_WORD; label.add_theme_font_size_override("font_size",size); parent.add_child(label); return label
func refresh() -> void:
	for child in choices.get_children(): choices.remove_child(child); child.queue_free()
	var recipe_group := ButtonGroup.new()
	for key: String in Recipes.recipes():
		var data: Dictionary = Recipes.recipes()[key]
		if data.kind != kind: continue
		var button := Button.new()
		button.name = "Recipe_"+key
		button.custom_minimum_size.y = 57
		button.tooltip_text = I18n.t(data.effect)
		button.toggle_mode = true
		button.button_group = recipe_group
		button.pressed.connect(inspect.bind(key))
		choices.add_child(button)
		var content := HBoxContainer.new()
		content.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		content.offset_left = 10
		content.offset_right = -10
		button.add_child(content)
		var image := Preview.new()
		image.texture = Recipes.icon(key)
		image.custom_minimum_size = Vector2(42,36)
		content.add_child(image)
		var captions := VBoxContainer.new()
		captions.mouse_filter = Control.MOUSE_FILTER_IGNORE
		captions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		captions.alignment = BoxContainer.ALIGNMENT_CENTER
		content.add_child(captions)
		words(captions,I18n.t(str(data.name)),16)
		var caption := words(captions,recipe_status(key),14)
		caption.modulate = Color("8bd7ca") if Recipes.can_build(game.progression,key) else Color("9daebe")
	if Recipes.recipes()[selected].kind != kind:
		for key: String in Recipes.recipes():
			if Recipes.recipes()[key].kind == kind: selected = key; break
	inspect(selected)
func recipe_status(key: String) -> String:
	if Recipes.complete(game.progression,key): return I18n.t("CONCLUÍDO")
	var data: Dictionary = Recipes.recipes()[key]
	if data.kind == "calibration" and data.target not in game.progression.owned_weapons: return I18n.t("Fabrique a arma primeiro.")
	return I18n.t("PRONTO PARA FABRICAR" if Recipes.can_build(game.progression,key) else "Faltam materiais")
func inspect(key: String) -> void:
	selected = key
	var recipe: Button = choices.get_node_or_null("Recipe_"+key)
	if recipe != null: recipe.set_pressed_no_signal(true)
	for child in details.get_children(): details.remove_child(child); child.queue_free()
	var data: Dictionary = Recipes.recipes()[key]
	var image := Preview.new(); image.texture = Recipes.icon(key); image.custom_minimum_size = Vector2(0,88); details.add_child(image)
	words(details,I18n.t(data.name),24)
	words(details,I18n.t(data.effect),18)
	words(details,recipe_status(key),16).modulate = Color("8bd7ca")
	var row := GridContainer.new(); row.columns = 4; row.add_theme_constant_override("h_separation",8); details.add_child(row)
	var amounts: Dictionary = Recipes.cost(game.progression,key)
	for resource: String in amounts:
		var box := VBoxContainer.new(); box.custom_minimum_size.x = 64; box.tooltip_text = I18n.t(Resources.NAMES[resource]); row.add_child(box)
		var icon := TextureRect.new(); icon.texture = Resources.icon(resource); icon.custom_minimum_size = Vector2(40,40); icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; icon.tooltip_text = I18n.t(Resources.NAMES[resource]); box.add_child(icon)
		var count: int = game.progression.materials.get(resource,0)
		var label := words(box,"%s/%d" % ["∞" if game.developer_unlocked else str(count),amounts[resource]],16)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_color_override("font_color",Color("8bd7ca") if count >= int(amounts[resource]) or game.developer_unlocked else Color("ffaa8e"))
	var button := Button.new(); button.name = "BuildRecipe"; button.custom_minimum_size.y = 46; button.add_theme_font_size_override("font_size",20); details.add_child(button)
	var owned_armor: bool = data.kind == "armor" and int(game.progression.crafted.get(key,0)) > 0
	button.text = I18n.t("EQUIPADA" if game.progression.armor_id == key else "EQUIPAR ARMADURA") if owned_armor else I18n.t("CONCLUÍDO" if Recipes.complete(game.progression,key) else "FABRICAR")
	button.disabled = (game.progression.armor_id == key) if owned_armor else not Recipes.can_build(game.progression,key)
	button.pressed.connect(func():
		if owned_armor: game.station_equip_armor(key); return
		var success := Recipes.build(game.progression,key,not game.smoke_mode)
		refresh()
		note.text = I18n.t("FABRICAÇÃO CONCLUÍDA" if success else "Não foi possível concluir. Materiais preservados.")
		game.play_sfx("purchase" if success else "error"))
	note = words(details,"",16)
