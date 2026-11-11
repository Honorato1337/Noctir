extends Node2D
func _draw() -> void:
	draw_rect(Rect2(-60,-40,120,88),Color("12173d"))
	draw_rect(Rect2(-52,-32,104,72),Color("6b74b2"))
	draw_rect(Rect2(-40,-24,80,56),Color("101521"))
	for row in 4: draw_rect(Rect2(-36,-16+row*12,72,4),Color("3b4865"))
	for side in [-52,44]: draw_rect(Rect2(side,-24,8,48),Color("53a1ad"))
	draw_line(Vector2(0,-10),Vector2(0,18),Color("ffaa6e"),4)
	draw_line(Vector2(0,18),Vector2(-10,8),Color("ffaa6e"),4)
	draw_line(Vector2(0,18),Vector2(10,8),Color("ffaa6e"),4)
