@tool
extends Control
const Skins = preload("res://scripts/core/skin_catalog.gd")
var clock := 0.0
var redraw_clock := 0.0

func _ready() -> void:
	$Backdrop.hide()
	resized.connect(arrange)
	arrange()
	call_deferred("arrange")

func arrange() -> void:
	if size.x < 64: return
	var compact := size.x < 920
	$Center.anchor_right = 1.0 if compact else .52
	$Center/Box.custom_minimum_size.x = minf(440,size.x-64)
	$Center/Box/Title.add_theme_font_size_override("font_size",44 if compact else 56)
	queue_redraw()

func _process(delta: float) -> void:
	clock += delta
	redraw_clock += delta
	if redraw_clock > .125:
		redraw_clock = 0
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("101521"))
	for i in 60:
		var point := Vector2(fmod(i*173.0+24,size.x),fmod(i*97.0+16,size.y)).snapped(Vector2(4,4))
		draw_rect(Rect2(point,Vector2(2,2) if i%3 else Vector2(4,4)),Color("6b74b2") if i%4 else Color("c1d9f2"))
	var center := Vector2(size.x*.8,size.y*.38).snapped(Vector2(4,4))
	var radius := minf(size.y*.3,240)
	for y in range(-int(radius),int(radius),4):
		var span := floorf(sqrt(maxf(0,radius*radius-y*y))/4)*4
		var colors := [Color("1b2238"),Color("242d48"),Color("303b58"),Color("3c4865")]
		draw_rect(Rect2(center+Vector2(-span,y),Vector2(span*2,4)),colors[clampi((y+int(radius))*4/(int(radius)*2),0,3)])
	for i in 3:
		var point := center+Vector2(-100+i*72,24+i*16)
		draw_rect(Rect2(point,Vector2(36,4)),Color("536181"))
	if size.x < 920:
		draw_rect(Rect2(Vector2.ZERO,size),Color(0.04,.06,.1,.65))
		return
	var platform := Vector2(size.x*.7,size.y*.84).snapped(Vector2(4,4))
	draw_rect(Rect2(platform+Vector2(-136,0),Vector2(340,28)),Color("12173d"))
	draw_rect(Rect2(platform+Vector2(-136,0),Vector2(340,8)),Color("6b74b2"))
	for i in 10: draw_rect(Rect2(platform+Vector2(-124+i*32,12),Vector2(12,4)),Color("53a1ad"))
	var hero: Texture2D = Skins.DATA.astronaut.frames.get_frame_texture(&"idle",0)
	var scale_px := 7
	var hero_size := hero.get_size()*scale_px
	var breathing := roundf(sin(clock*1.6))*2
	draw_texture_rect(hero,Rect2(platform-Vector2(hero_size.x*.5,hero_size.y-18+breathing),hero_size),false)
	# Grounded cargo and cables suggest a lived-in orbital departure point.
	for i in 2:
		var at := platform+Vector2(112+i*44,-44+i*12)
		draw_rect(Rect2(at,Vector2(36,40)),Color("12173d"))
		draw_rect(Rect2(at+Vector2(4,4),Vector2(28,28)),Color("6b74b2"))
		draw_rect(Rect2(at+Vector2(16,8),Vector2(4,20)),Color("c1d9f2"))
	draw_line(platform+Vector2(-100,28),platform+Vector2(-60,72),Color("53a1ad"),4)
