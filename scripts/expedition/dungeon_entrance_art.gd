extends Node2D

const SEWER_TEX := preload("res://assets/environment/expedition/sewer_entrance_64x64.png")
var _clock := 0.0
var _frame := 0
var explored := false:
	set(value):
		explored = value
		if explored:
			_frame = 0
		queue_redraw()

func _ready() -> void:
	z_index = -1
	z_as_relative = false
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta: float) -> void:
	if explored:
		if _frame != 0:
			_frame = 0
			queue_redraw()
		return
	_clock += delta
	var next_frame := int(_clock * 3.5) % 2
	if next_frame != _frame:
		_frame = next_frame
		queue_redraw()

func _draw() -> void:
	if explored:
		draw_texture_rect_region(SEWER_TEX, Rect2(-52, -52, 104, 104), Rect2(0, 0, 64, 64), Color(0.52, 0.56, 0.62, 0.92))
		for bar_x in [-18, 0, 18]:
			draw_rect(Rect2(bar_x - 3, -24, 6, 48), Color("1f2638"))
		draw_rect(Rect2(-24, -4, 48, 8), Color("6b74b2"))
		return
	# Halo sutil toxico saindo do bueiro/esgoto
	draw_circle(Vector2(0, 14), 58.0, Color(0.24, 0.72, 0.44, 0.16))
	draw_texture_rect_region(SEWER_TEX, Rect2(-52, -52, 104, 104), Rect2(_frame * 64, 0, 64, 64))
