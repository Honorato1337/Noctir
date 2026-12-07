extends Node2D

const Dressing = preload("res://scripts/station/station_v2_decor.gd")

func _draw() -> void:
	Dressing.prop(self,"bench",Vector2(176,292))
	Dressing.prop(self,"bench",Vector2(320,332))
	Dressing.prop(self,"bar",Vector2(920,395))
