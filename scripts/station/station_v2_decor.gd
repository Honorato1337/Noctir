extends RefCounted

const ATLAS = preload("res://assets/station/station_furniture.png")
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
	var high := Color("c88456") if warm else Color("7c8ab8")
	var face := Color("56333c") if warm else Color("343d5c")
	var beam := Color("241720") if warm else Color("1d243b")
	canvas.draw_rect(Rect2(at+Vector2(0,4),Vector2(width,30)),Color("12173d"))
	canvas.draw_rect(Rect2(at,Vector2(width,24)),face)
	canvas.draw_rect(Rect2(at,Vector2(width,4)),high)
	canvas.draw_rect(Rect2(at+Vector2(0,20),Vector2(width,4)),beam)
	for x in range(16,width-12,48):
		canvas.draw_rect(Rect2(at+Vector2(x,4),Vector2(6,16)),beam)
		canvas.draw_rect(Rect2(at+Vector2(x+8,16),Vector2(6,3)),Color("ffe58a") if warm else Color("44cee3"))

static func partition(canvas: CanvasItem, rect: Rect2) -> void:
	canvas.draw_rect(rect.grow(4),Color("12173d"))
	canvas.draw_rect(rect,Color("343d5c"))
	canvas.draw_rect(Rect2(rect.position,Vector2(4,rect.size.y)),Color("7c8ab8"))
	for y in range(int(rect.position.y)+12,int(rect.end.y)-10,24):
		canvas.draw_rect(Rect2(rect.position.x+5,y,6,5),Color("e89a42") if ((y / 24) % 2 == 0) else Color("12173d"))

static func world(canvas: CanvasItem) -> void:
	# Space Rig bays: Forge & Armory (NW), Archive Annex (SW), Drop-Pod Bay (N), Abyss Bar (E).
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
	# Industrial Space Rig conduits & dock clamps around parked Drop Ship.
	for sx in [474, 666]:
		canvas.draw_rect(Rect2(sx, 118, 12, 92), Color("12173d"))
		canvas.draw_rect(Rect2(sx + 2, 120, 8, 88), Color("4b557c"))
		canvas.draw_rect(Rect2(sx + 2, 156, 8, 6), Color("ffe58a"))
	var rocket := Vehicles.region("rocket",0)
	rocket.size.y = 24
	canvas.draw_texture_rect_region(Vehicles.texture("rocket"),Rect2(512,110,128,96),rocket)
	# Hazard-striped boarding sill under the ship.
	for x in range(496,656,16):
		canvas.draw_rect(Rect2(x,226,10,6),Color("ffe58a") if (x / 16) % 2 == 0 else Color("12173d"))
	# Decorative floor crates at non-blocking corner pockets of the Abyss Bar.
	canvas.draw_rect(Rect2(782, 558, 22, 18), Color("12173d"))
	canvas.draw_rect(Rect2(784, 560, 18, 14), Color("9c633b"))
	canvas.draw_rect(Rect2(786, 562, 14, 3), Color("d69d66"))
