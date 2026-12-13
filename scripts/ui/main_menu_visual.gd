@tool
extends Control
const Skins = preload("res://scripts/core/skin_catalog.gd")
const BACKDROP_TEX: Texture2D = preload("res://assets/ui/main_menu_backdrop.png")
const CREST_TEX: Texture2D = preload("res://assets/ui/organic/menu_crest_32x32.png")
var clock := 0.0
var redraw_clock := 0.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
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
	draw_rect(Rect2(Vector2.ZERO,size),Color("080b18"))
	if BACKDROP_TEX:
		draw_texture_rect(BACKDROP_TEX,Rect2(Vector2.ZERO,size),false)
	for i in 28:
		var twinkle := 0.45 + 0.55 * sin(clock * 2.2 + float(i) * 1.37)
		var point := Vector2(fmod(i*173.0+24,size.x),fmod(i*97.0+16,size.y * 0.72)).snapped(Vector2(4,4))
		var star_col := Color("6b74b2") if i%4 else Color("c1d9f2")
		draw_rect(Rect2(point,Vector2(2,2) if i%3 else Vector2(4,4)),Color(star_col,twinkle))
	if size.x < 920:
		draw_rect(Rect2(Vector2.ZERO,size),Color(0.04,.06,.1,.45))
		return
	for step in [[0.38, 0.24], [0.46, 0.14], [0.54, 0.08]]:
		draw_rect(Rect2(Vector2.ZERO,Vector2(size.x*float(step[0]),size.y)),Color(0.03,0.05,0.1,float(step[1])))
	if CREST_TEX:
		var crest_bob := roundf(sin(clock * 1.5) * 3.0)
		var crest_pos := Vector2(size.x * 0.26 - 32.0, maxf(18.0, size.y * 0.08 - 10.0) + crest_bob).snapped(Vector2(2, 2))
		draw_texture_rect(CREST_TEX, Rect2(crest_pos, Vector2(64, 64)), false)
	var platform := Vector2(size.x*.7,size.y*.84).snapped(Vector2(4,4))
	for i in 9:
		var col := Color("6ee6d2") if i % 3 != 1 else Color("f2c96b")
		draw_rect(Rect2(platform+Vector2(-112+i*34,12),Vector2(14,4)),col)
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
