extends HBoxContainer

const I18n = preload("res://scripts/core/i18n.gd")
const Progression = preload("res://scripts/core/progression.gd")
const ICONS = preload("res://assets/ui/attribute_icons_16x16.png")

var game: Node2D
var selected := 0
var choices: Array[Button] = []
var illustration: TextureRect
var title: Label
var effect: Label
var current: Label
var next_value: Label
var purchase: Button

func configure(owner_game: Node2D) -> void:
	game = owner_game
	add_theme_constant_override("separation",16)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",8)
	grid.add_theme_constant_override("v_separation",8)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	add_child(grid)
	var group := ButtonGroup.new()
	for index in Progression.UPGRADES.size():
		var data: Dictionary = Progression.UPGRADES[index]
		var button := Button.new()
		button.name = "Attribute_"+str(data.key)
		button.icon = icon(index)
		button.expand_icon = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_constant_override("icon_max_width",28)
		button.add_theme_font_size_override("font_size",16)
		button.custom_minimum_size = Vector2(200,58)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(select_attribute.bind(index))
		grid.add_child(button)
		choices.append(button)
	var inspector: VBoxContainer = game.StationServices.card(self,Color("8bd7ca"))
	var panel: Control = inspector.get_parent()
	panel.custom_minimum_size.x = 308
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	illustration = TextureRect.new()
	illustration.custom_minimum_size.y = 44
	illustration.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	illustration.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	illustration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inspector.add_child(illustration)
	title = game.StationServices.label(inspector,"",22,Color("8bd7ca"))
	effect = game.StationServices.label(inspector,"",18)
	var values := HBoxContainer.new()
	values.add_theme_constant_override("separation",12)
	inspector.add_child(values)
	current = value_column(values, I18n.t("ATUAL"), Color("9daebe"))
	next_value = value_column(values, I18n.t("PRÓXIMO NÍVEL"), Color("8bd7ca"))
	purchase = game.StationServices.button(inspector,"",buy_selected,"BuyAttribute")
	refresh()

static func icon(index: int) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = ICONS
	texture.region = Rect2(index*16,0,16,16)
	texture.filter_clip = true
	return texture

func value_column(parent: Node, caption: String, accent: Color) -> Label:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(column)
	game.StationServices.label(column,caption,15,accent)
	return game.StationServices.label(column,"",24)

func select_attribute(index: int) -> void:
	selected = index
	refresh()

func buy_selected() -> void:
	game.buy_permanent(selected)

func refresh() -> void:
	var profile = game.progression
	for index in choices.size():
		var item: Dictionary = Progression.UPGRADES[index]
		var rank: int = profile.levels[item.key]
		choices[index].text = "%s\n%d/%d" % [I18n.t(item.name), rank, profile.max_level(item.key)]
		choices[index].tooltip_text = I18n.t(item.effect)
		choices[index].set_pressed_no_signal(index == selected)
	var data: Dictionary = Progression.UPGRADES[selected]
	var level: int = profile.levels[data.key]
	var cost: int = profile.price(selected)
	illustration.texture = choices[selected].icon
	title.text = I18n.t(data.name)
	effect.text = I18n.t(data.effect)
	current.text = profile.attribute_value(data.key,level)
	next_value.text = profile.attribute_value(data.key,level+1) if cost >= 0 else "—"
	purchase.disabled = cost < 0 or profile.coins < cost
	if cost < 0:
		purchase.text = I18n.t("NÍVEL MÁXIMO")
	elif profile.coins < cost:
		purchase.text = I18n.t("%d COINS · SALDO INSUFICIENTE" % cost)
	else:
		purchase.text = I18n.t("MELHORAR / %d COINS" % cost)
