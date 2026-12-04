extends RefCounted

const ATLAS = preload("res://assets/environment/station_furniture.svg")
const Vehicles = preload("res://scripts/world/expedition_vehicles.gd")
const PARTS := {
	"bench": Rect2(0,0,48,24),
	"armory_counter": Rect2(0,7,48,17),
	"bar": Rect2(48,0,52,20),
	"rack": Rect2(0,24,48,22),
	"shelf": Rect2(48,24,52,17),
	"terminal": Rect2(100,0,28,31),
	"seat": Rect2(48,44,44,20),
	"cabinet": Rect2(100,34,24,28),
	"lamp": Rect2(0,48,24,24),
	"window": Rect2(24,70,42,25)
}

static func prop(canvas: CanvasItem, id: String, top_center: Vector2, scale_px: int = 2) -> void:
	var source: Rect2 = PARTS[id]
	var extent := source.size * scale_px
	var at := top_center - Vector2(extent.x*.5,0)
	canvas.draw_texture_rect_region(ATLAS,Rect2(at.floor(),extent),source,Color.WHITE,false,true)

static func wall(canvas: CanvasItem, at: Vector2, width: int, warm: bool = false) -> void:
	var high := Color("aa7465") if warm else Color("6b74b2")
	var face := Color("563b46") if warm else Color("3d4a70")
	canvas.draw_rect(Rect2(at+Vector2(0,4),Vector2(width,30)),Color("12173d"))
	canvas.draw_rect(Rect2(at,Vector2(width,24)),face)
	canvas.draw_rect(Rect2(at,Vector2(width,4)),high)
	for x in range(20,width-14,48):
		canvas.draw_rect(Rect2(at+Vector2(x,4),Vector2(4,16)),face.darkened(.38))
		canvas.draw_rect(Rect2(at+Vector2(x+6,16),Vector2(4,2)),high)

static func partition(canvas: CanvasItem, rect: Rect2) -> void:
	canvas.draw_rect(rect.grow(4),Color("151a31"))
	canvas.draw_rect(rect,Color("3d4a70"))
	canvas.draw_rect(Rect2(rect.position,Vector2(4,rect.size.y)),Color("6b74b2"))
	for y in range(int(rect.position.y)+14,int(rect.end.y)-10,32):
		canvas.draw_rect(Rect2(rect.position.x+8,y,4,2),Color("909edd"))

static func world(canvas: CanvasItem) -> void:
	# Industrial bay, records annex, departure bay, lounge.
	wall(canvas,Vector2(88,240),328)
	wall(canvas,Vector2(88,504),172)
	wall(canvas,Vector2(440,96),272)
	wall(canvas,Vector2(752,320),312,true)
	prop(canvas,"bench",Vector2(176,292))
	prop(canvas,"rack",Vector2(320,262))
	prop(canvas,"terminal",Vector2(176,516))
	prop(canvas,"cabinet",Vector2(110,514))
	prop(canvas,"shelf",Vector2(920,331))
	prop(canvas,"lamp",Vector2(1018,355))
	prop(canvas,"window",Vector2(1018,303))
	prop(canvas,"seat",Vector2(1006,531))
	# Parked ship uses the game's regular hull frame with its exhaust out of view.
	var rocket := Vehicles.region("rocket",0)
	rocket.size.y = 24
	canvas.draw_texture_rect_region(Vehicles.texture("rocket"),Rect2(512,110,128,96),rocket)
	for x in range(512,632,16):
		canvas.draw_rect(Rect2(x,232,8,4),Color("a17d57"))
