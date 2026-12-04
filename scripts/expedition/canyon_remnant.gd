@tool
extends Node2D

const DEBRIS_TEX := preload("res://assets/environment/expedition/debris_props_48x48.png")
const BUILDINGS_TEX := preload("res://assets/environment/expedition/mesa_buildings_96x96.png")

@export var kind := 0
@export var is_building := false
@export var visual_scale := 1.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if is_building:
		var col := posmod(kind, 4)
		var size := Vector2(184, 184) * visual_scale
		draw_texture_rect_region(BUILDINGS_TEX, Rect2(-size * 0.5, size), Rect2(col * 96, 0, 96, 96))
	else:
		var idx := posmod(kind, 8)
		var col := idx % 4
		var row := idx / 4
		var size := Vector2(88, 88) * visual_scale
		draw_texture_rect_region(DEBRIS_TEX, Rect2(-size * 0.5, size), Rect2(col * 48, row * 48, 48, 48))
