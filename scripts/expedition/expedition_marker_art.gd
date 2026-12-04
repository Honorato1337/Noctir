extends Node2D
var kind := "gate"
var direction := Vector2.ZERO
var font: Font
func _ready() -> void:
	if kind != "gate":
		z_index = -1
		z_as_relative = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
func _draw() -> void:
	match kind:
		"gate":
			draw_rect(Rect2(0,0,1280,48),Color("12173d"))
			for x in range(8,1280,24): draw_rect(Rect2(x,6,8,28),Color("ff695a"))
		"fork":
			var tip := direction*80
			draw_line(Vector2.ZERO,tip,Color("78fae6"),5)
			draw_line(tip,tip-direction.rotated(.65)*28,Color("78fae6"),5)
		"exit": draw_rect(Rect2(-32,-32,64,64),Color("78fae6"),false,4)
