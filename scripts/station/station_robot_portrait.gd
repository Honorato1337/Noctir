extends Control

const NPC = preload("res://scripts/station/station_npc.gd")
const Dressing = preload("res://scripts/station/station_v2_decor.gd")
const STATION_TILES := preload("res://assets/station/station_tiles_32x32.png")
const FRAME_TEX := preload("res://assets/ui/organic/panel_inset_32x32.png")
const BAR_BACKDROP := preload("res://assets/station/zeka_bar_backdrop.png")
static var _armory_bg: StyleBoxTexture

static func _bg_style() -> StyleBoxTexture:
	if _armory_bg != null:
		return _armory_bg
	var s := StyleBoxTexture.new()
	s.texture = FRAME_TEX
	s.texture_margin_left = 10.0
	s.texture_margin_top = 10.0
	s.texture_margin_right = 10.0
	s.texture_margin_bottom = 10.0
	s.modulate_color = Color("23304c")
	_armory_bg = s
	return s

var kind := 0
var accent := Color("8dc7ad")
var counter_scene := false
var clock := 0.0
var tick := 0.0
var sheet: Texture2D

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(queue_redraw)
	sheet = NPC.texture(kind)

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	clock += delta
	tick += delta
	if tick >= (0.05 if kind == 2 else 0.16):
		tick = 0
		queue_redraw()

func _draw() -> void:
	if sheet == null: return
	var frame := NPC.frame_at(kind, clock)
	if kind == 2 and counter_scene:
		_draw_bar(frame)
		return
	var height := size.y
	var counter_id := "armory_counter"
	var counter_size: Vector2 = Dressing.PARTS[counter_id].size
	var counter_scale := maxi(1,mini(floori(size.x/counter_size.x),floori(height*.30/counter_size.y)))
	var prop_scale := maxi(2,mini(6,floori(size.x/58.0)))
	if counter_scene:
		draw_style_box(_bg_style(), Rect2(Vector2.ZERO, size))
		var wall_y := height * 0.34
		var wall_src := Rect2(0, 32, 32, 32)
		var floor_src := Rect2(0, 0, 32, 32)
		for wx in range(8, int(size.x) - 8, 64):
			var w_draw := minf(64.0, size.x - 8.0 - float(wx))
			if w_draw > 4.0:
				draw_texture_rect_region(STATION_TILES, Rect2(wx, wall_y, w_draw, 64.0), wall_src)
				draw_texture_rect_region(STATION_TILES, Rect2(wx, wall_y + 64.0, w_draw, 64.0), floor_src)
		Dressing.prop(self, "rack", Vector2(size.x * .5, height * .16), prop_scale)
	var box := size
	if counter_scene:
		# Crop below the hands so the character reads as standing behind the counter.
		frame.size.y = 25
		box = Vector2(counter_size.x*counter_scale,height*.62)
	var scale_px := maxf(1,floorf(minf(box.x/frame.size.x,box.y/frame.size.y)))
	var extent := frame.size*scale_px
	var top := height*.75-extent.y if counter_scene else (height-extent.y)*.5
	draw_texture_rect_region(sheet,Rect2(Vector2((size.x-extent.x)*.5,top).floor(),extent),frame)
	if counter_scene:
		Dressing.prop(self,counter_id,Vector2(size.x*.5,height*.69),counter_scale)

func _draw_bar(frame: Rect2) -> void:
	var backdrop_size := BAR_BACKDROP.get_size()
	var scale_px := maxf(1.0, floorf(minf(size.x / backdrop_size.x, size.y / backdrop_size.y)))
	var extent := backdrop_size * scale_px
	var origin := ((size - extent) * 0.5).floor()
	draw_texture_rect(BAR_BACKDROP, Rect2(origin, extent), false)
	var sprite_origin := origin + Vector2((backdrop_size.x - frame.size.x) * 0.5, 18) * scale_px
	draw_texture_rect_region(sheet, Rect2(sprite_origin, frame.size * scale_px), frame)
	# The countertop and its front cover the bartender's lower body.
	var counter := Rect2(0, 69, backdrop_size.x, backdrop_size.y - 69)
	draw_texture_rect_region(BAR_BACKDROP, Rect2(origin + counter.position * scale_px, counter.size * scale_px), counter)
