extends Node2D

const SEWER_TEX := preload("res://assets/environment/expedition/sewer_entrance_64x64.png")
var _clock := 0.0
var _frame := 0

func _ready() -> void:
	z_index = -1
	z_as_relative = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta: float) -> void:
	_clock += delta
	var next_frame := int(_clock * 3.5) % 2
	if next_frame != _frame:
		_frame = next_frame
		queue_redraw()

func _draw() -> void:
	# Halo sutil toxico saindo do bueiro/esgoto
	draw_circle(Vector2(0, 14), 58.0, Color(0.24, 0.72, 0.44, 0.16))
	draw_texture_rect_region(SEWER_TEX, Rect2(-52, -52, 104, 104), Rect2(_frame * 64, 0, 64, 64))
