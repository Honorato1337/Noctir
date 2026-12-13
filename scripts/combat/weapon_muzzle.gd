extends Node2D
var lit := false:
	set(value):
		if lit == value: return
		lit = value
		queue_redraw()
func _draw() -> void:
	if not lit: return
	draw_rect(Rect2(0,-3,10,6),Color("ffe5a0"))
	draw_rect(Rect2(5,-6,4,12),Color("fff1d7"))
