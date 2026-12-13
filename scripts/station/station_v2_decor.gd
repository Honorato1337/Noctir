extends RefCounted

const ATLAS = preload("res://assets/station/station_furniture.png")
const TILES = preload("res://assets/station/station_tiles_32x32.png")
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
	var src := Rect2(32 if warm else 0, 32, 32, 32)
	var x := 0.0
	while x < float(width):
		var step := minf(32.0, float(width) - x)
		canvas.draw_texture_rect_region(TILES, Rect2(at + Vector2(x, -2), Vector2(step, 30)), Rect2(src.position.x, src.position.y, step, 32), Color.WHITE, false, true)
		x += 32.0

static func partition(canvas: CanvasItem, rect: Rect2) -> void:
	var tex := AtlasTexture.new()
	tex.atlas = TILES
	tex.region = Rect2(0, 32, 32, 32)
	var style := StyleBoxTexture.new()
	style.texture = tex
	style.texture_margin_left = 6.0
	style.texture_margin_top = 8.0
	style.texture_margin_right = 6.0
	style.texture_margin_bottom = 8.0
	canvas.draw_style_box(style, rect.grow(2))
	for y in range(int(rect.position.y) + 12, int(rect.end.y) - 10, 24):
		canvas.draw_circle(Vector2(rect.position.x + rect.size.x * 0.5, y + 3), 3.0, Color("f4c462") if ((y / 24) % 2 == 0) else Color("0e0d1c"))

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
	# Encaixes orgânicos arredondados de ancoragem da nave na Doca
	for sx in [478, 672]:
		canvas.draw_line(Vector2(sx, 122), Vector2(sx, 206), Color("0e0d1c"), 12.0)
		canvas.draw_line(Vector2(sx, 124), Vector2(sx, 204), Color("526690"), 8.0)
		canvas.draw_circle(Vector2(sx, 124), 6.0, Color("8ea8ce"))
		canvas.draw_circle(Vector2(sx, 160), 4.5, Color("f4c462"))
		canvas.draw_circle(Vector2(sx, 204), 5.0, Color("1c213a"))
	var rocket := Vehicles.region("rocket",0)
	rocket.size.y = 24
	canvas.draw_texture_rect_region(Vehicles.texture("rocket"),Rect2(512,110,128,96),rocket)
	# Hazard-striped boarding sill under the ship.
	for x in range(496,656,16):
		canvas.draw_rect(Rect2(x,226,10,6),Color("ffe58a") if (x / 16) % 2 == 0 else Color("12173d"))
	# Barrilzinho arredondado no canto inferior do bar Último Turno.
	canvas.draw_circle(Vector2(793, 569), 11, Color("0e0d1c"))
	canvas.draw_circle(Vector2(793, 568), 9, Color("703e24"))
	canvas.draw_circle(Vector2(792, 566), 7, Color("b67238"))
	canvas.draw_rect(Rect2(786, 566, 14, 3), Color("526690"))
