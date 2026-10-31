@tool
extends RefCounted

const Terrain = preload("res://scripts/planet_terrain.gd")

static func draw_cover(canvas: CanvasItem, size: Vector2, variant: int) -> void:
	# The solid base exposes the complete collision footprint, including the
	# gaps between the original boulder sprites in long protective ridges.
	var base := PackedVector2Array([Vector2(0, size.y - 8)])
	var steps := maxi(3, ceili(size.x / 18))
	for i in range(1, steps):
		base.append(Vector2(floorf(size.x * i / steps / 2) * 2, size.y - 10 + posmod(i * 7 + variant, 3) * 2))
	base.append(Vector2(size.x, size.y - 8))
	base.append(Vector2(size.x, size.y - 4))
	for i in range(steps - 1, 0, -1):
		base.append(Vector2(floorf(size.x * i / steps / 2) * 2, size.y - posmod(i * 5 + variant, 3) * 2))
	base.append(Vector2(0, size.y - 4))
	canvas.draw_set_transform(Vector2(0, 6))
	canvas.draw_colored_polygon(base, Color(0.06, 0.04, 0.08, 0.48))
	canvas.draw_set_transform(Vector2.ZERO)
	canvas.draw_colored_polygon(base, Color("713b40"))
	# Keep the established red Mars silhouettes; a darker lower foundation
	# and shared seams make separate rocks read as one useful solid cover.
	Terrain.draw_rock(canvas, Rect2(Vector2.ZERO, size - Vector2(0, 4)), 0, variant)
	var seams := maxi(1, ceili(size.x / maxf(64, size.y * 1.25)))
	for i in range(1, seams):
		var x := floorf(size.x * i / seams / 2) * 2
		canvas.draw_line(Vector2(x - 4, size.y - 16), Vector2(x, size.y - 8), Color("392532"), 2)
