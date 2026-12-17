@tool
extends Control

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(arrange)
	$Center/Box/StartButton.minimum_size_changed.connect(arrange)
	arrange()

func arrange() -> void:
	if not is_node_ready() or size.x < 1 or size.y < 1:
		return
	var compact := size.x < 920 or size.x < size.y
	$Center.anchor_right = 1.0 if compact else 0.52
	var start: Button = $Center/Box/StartButton
	var width := maxf(440, start.get_combined_minimum_size().x + 32)
	$Center/Box.custom_minimum_size.x = minf(width, maxf(0, size.x - 64))
	$Center/Box/Title.add_theme_font_size_override("font_size", 44 if compact else 56)
	$Backdrop.material.set_shader_parameter("view_size", size)
