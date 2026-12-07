extends Control

const NPC = preload("res://scripts/station/station_npc.gd")
const Dressing = preload("res://scripts/station/station_v2_decor.gd")

var kind := 0
var accent := Color("8dc7ad")
var counter_scene := false
var clock := 0.0
var tick := 0.0
var sheet: Texture2D

func _ready() -> void:
	sheet = NPC.texture(kind)

func _process(delta: float) -> void:
	if not is_visible_in_tree(): return
	clock += delta
	tick += delta
	if tick >= .16:
		tick = 0
		queue_redraw()

func _draw() -> void:
	if sheet == null: return
	var warm := kind == 2
	var height := size.y
	var counter_id := "bar" if warm else "armory_counter"
	var counter_size: Vector2 = Dressing.PARTS[counter_id].size
	var counter_scale := maxi(1,mini(floori(size.x/counter_size.x),floori(height*.30/counter_size.y)))
	var prop_scale := maxi(2,mini(6,floori(size.x/58.0)))
	if counter_scene:
		draw_rect(Rect2(Vector2.ZERO,size),Color("33212c") if warm else Color("1e273d"))
		draw_rect(Rect2(0,height*.43,size.x,5),Color("9c633b") if warm else Color("4b557c"))
		for sx in range(0, int(size.x), 24):
			draw_rect(Rect2(sx, height * .43 + 5, 12, 4), Color("e89a42") if warm else Color("ffe58a"))
		Dressing.prop(self,"shelf" if warm else "rack",Vector2(size.x*.5,height*.13),prop_scale)
	var frame := NPC.frame_rect(int(clock*2.5)%4)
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
