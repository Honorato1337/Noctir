extends Control

const Art = preload("res://scripts/station_robot_art.gd")
var kind := 0
var accent := Color("8dc7ad")

func _draw() -> void:
	draw_rect(Rect2(0,0,152,152),Color("101927"))
	for y in range(12,152,16): draw_line(Vector2(8,y),Vector2(144,y),Color("1c2938"),1)
	Art.draw(self,Vector2(72,68),kind,accent)
