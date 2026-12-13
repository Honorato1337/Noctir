extends Node2D
const MARKERS_TEX: Texture2D = preload("res://assets/environment/expedition/canyon_markers_48x48.png")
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
			draw_line(Vector2(12, 28), Vector2(1268, 28), Color(0.05, 0.03, 0.09, 0.58), 26.0, true)
			draw_circle(Vector2(16, 24), 14.0, Color("140f1c"))
			draw_circle(Vector2(1264, 24), 14.0, Color("140f1c"))
			draw_line(Vector2(16, 24), Vector2(1264, 24), Color("140f1c"), 24.0)
			draw_line(Vector2(16, 24), Vector2(1264, 24), Color("362839"), 16.0)
			# Feixe de contenção em camadas + pilones orgânicos a cada 64px
			draw_line(Vector2(16, 24), Vector2(1264, 24), Color(0.95, 0.25, 0.22, 0.35), 14.0)
			draw_line(Vector2(16, 24), Vector2(1264, 24), Color("ff695a"), 6.0)
			draw_line(Vector2(16, 24), Vector2(1264, 24), Color("ffd2a8"), 2.0)
			for x in range(0, 1281, 64):
				if MARKERS_TEX:
					draw_texture_rect_region(MARKERS_TEX, Rect2(x - 24, -4, 48, 56), Rect2(0, 0, 48, 48))
				else:
					draw_circle(Vector2(x, 24), 14.0, Color("140f1c"))
					draw_circle(Vector2(x, 22), 10.0, Color("4a3d4e"))
					draw_circle(Vector2(x, 22), 5.0, Color("ff9166"))
		"fork":
			var tip := direction * 84
			var wing1 := tip - direction.rotated(0.65) * 30
			var wing2 := tip - direction.rotated(-0.65) * 30
			draw_line(Vector2.ZERO, tip, Color(0.27, 0.81, 0.89, 0.30), 14)
			draw_line(Vector2.ZERO, tip, Color("44cee3"), 6)
			draw_line(tip, wing1, Color("78fae6"), 5)
			draw_line(tip, wing2, Color("78fae6"), 5)
			if MARKERS_TEX:
				if direction.length_squared() > 0.01:
					draw_set_transform(Vector2.ZERO, direction.angle())
				draw_texture_rect_region(MARKERS_TEX, Rect2(-28, -28, 56, 56), Rect2(48, 0, 48, 48))
				draw_set_transform(Vector2.ZERO, 0.0)
			else:
				draw_rect(Rect2(-24, -24, 48, 48), Color("140f1c"))
				draw_rect(Rect2(-20, -20, 40, 40), Color("362839"))
				draw_rect(Rect2(-16, -16, 4, 4), Color("e8a65c"))
				draw_rect(Rect2(12, -16, 4, 4), Color("e8a65c"))
				draw_rect(Rect2(-16, 12, 4, 4), Color("e8a65c"))
				draw_rect(Rect2(12, 12, 4, 4), Color("e8a65c"))
		"exit":
			if MARKERS_TEX:
				draw_texture_rect_region(MARKERS_TEX, Rect2(-46, -46, 92, 92), Rect2(96, 0, 48, 48))
			else:
				draw_rect(Rect2(-46, -42, 92, 92), Color(0.05, 0.03, 0.08, 0.55))
				draw_rect(Rect2(-44, -44, 88, 88), Color("140f1c"))
				draw_rect(Rect2(-40, -40, 80, 80), Color("2c2233"))
				draw_rect(Rect2(-34, -34, 68, 68), Color("44cee3"), false, 3)
				draw_line(Vector2(-24, 0), Vector2(24, 0), Color("78fae6"), 3)
				draw_line(Vector2(0, -24), Vector2(0, 24), Color("78fae6"), 3)
				for c: Vector2 in [Vector2(-38, -38), Vector2(30, -38), Vector2(-38, 30), Vector2(30, 30)]:
					draw_rect(Rect2(c, Vector2(8, 8)), Color("e8a65c"))
