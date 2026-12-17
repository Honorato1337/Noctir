extends HBoxContainer

const I18n = preload("res://scripts/core/i18n.gd")
const UI = preload("res://scripts/station/station_services.gd")

var items: Array[Dictionary] = []
var options: VBoxContainer
var option_scroll: ScrollContainer
var preview: TextureRect
var heading: Label
var detail: Label
var status: Label
var action: Button
var selected := ""
var animation: SpriteFrames
var animation_clock := 0.0

func _ready() -> void:
	add_theme_constant_override("separation",16)
	option_scroll = ScrollContainer.new()
	option_scroll.custom_minimum_size.x = 244
	option_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	option_scroll.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	option_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	option_scroll.follow_focus = true
	add_child(option_scroll)
	options = VBoxContainer.new()
	options.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	options.add_theme_constant_override("separation",8)
	option_scroll.add_child(options)
	var box := UI.card(self,Color("8bd7ca"))
	var panel: Control = box.get_parent()
	panel.custom_minimum_size.x = 300
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = 1.65
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	preview = TextureRect.new()
	preview.custom_minimum_size.y = 76
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(preview)
	heading = UI.label(box,"",24,Color("8bd7ca"))
	detail = UI.label(box,"",18)
	status = UI.label(box,"",16,Color("9daebe"))
	action = UI.button(box,"",activate,"InspectorAction")
	set_process(false)

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	animation_clock += delta
	var frame := int(animation_clock*animation.get_animation_speed(&"walk")) % animation.get_frame_count(&"walk")
	preview.texture = animation.get_frame_texture(&"walk",frame)

func set_items(entries: Array[Dictionary], empty: String = "Nenhum registro disponível.") -> void:
	items = entries
	option_scroll.visible = not entries.is_empty()
	option_scroll.custom_minimum_size.y = 0
	option_scroll.scroll_vertical = 0
	for child in options.get_children():
		options.remove_child(child)
		child.queue_free()
	if items.is_empty():
		selected = ""
		set_process(false)
		preview.hide()
		heading.text = I18n.t("SEM REGISTROS")
		detail.text = I18n.t(empty)
		status.hide()
		action.hide()
		return
	if not items.any(func(item): return item.key == selected):
		selected = items[0].key
	var group := ButtonGroup.new()
	var list_height := 0.0
	for item in items:
		var button := Button.new()
		button.name = item.key
		button.text = I18n.t(item.title) + ("\n" + I18n.t(str(item.state)) if not str(item.get("state","")).is_empty() else "")
		button.icon = item.get("icon")
		button.expand_icon = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD
		button.add_theme_constant_override("icon_max_width",32)
		button.add_theme_font_size_override("font_size",16)
		button.custom_minimum_size.y = 56
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(inspect.bind(item.key))
		options.add_child(button)
		list_height += button.get_combined_minimum_size().y
	list_height += maxi(0,items.size()-1)*options.get_theme_constant("separation")
	option_scroll.custom_minimum_size.y = minf(352,list_height+2)
	inspect(selected)

func inspect(key: String) -> void:
	for item in items:
		if item.key != key: continue
		selected = key
		var selected_button: Button = options.get_node(key)
		selected_button.set_pressed_no_signal(true)
		heading.text = I18n.t(str(item.get("heading", item.title)))
		detail.text = item.get("detail","")
		status.text = I18n.t(str(item.get("summary","")))
		status.visible = not status.text.is_empty()
		preview.texture = item.get("icon")
		preview.visible = preview.texture != null
		animation = item.get("animation")
		animation_clock = 0.0
		set_process(animation != null)
		action.text = I18n.t(str(item.get("action","")))
		action.visible = not action.text.is_empty()
		action.disabled = item.get("disabled",false)
		return

func activate() -> void:
	if action.disabled or not action.visible: return
	for item in items:
		if item.key != selected: continue
		var callback: Callable = item.get("callback",Callable())
		if callback.is_valid(): callback.call()
		return
