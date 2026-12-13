@tool
extends Node2D

const DEBRIS_TEX := preload("res://assets/environment/expedition/debris_props_48x48.png")

@export var kind := 0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _draw() -> void:
	var idx := posmod(kind, 8)
	var col := idx % 4
	var row := idx / 4
	draw_texture_rect_region(DEBRIS_TEX, Rect2(-44, -44, 88, 88), Rect2(col * 48, row * 48, 48, 48))
