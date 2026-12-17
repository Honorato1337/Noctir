@tool
extends ColorRect

const Terrain = preload("res://scripts/world/planet_terrain.gd")

func _ready() -> void:
	color = Color.TRANSPARENT
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(queue_redraw)

func _draw() -> void:
	var arena := get_parent().get_parent()
	var sector: int = arena.sector_index
	var bounds := Rect2(Vector2.ZERO, size)
	Terrain.draw_rock(self, bounds, sector, get_index())
