extends RefCounted

# Temporary station dressing uses the same pixel grid and vehicle palette.
const Weapons = preload("res://scripts/combat/weapon_catalog.gd")
const Vehicles = preload("res://scripts/world/expedition_vehicles.gd")
const DARK := Color("12173d")
const METAL := Color("6b74b2")
const LIGHT := Color("c1d9f2")
const GLASS := Color("53a1ad")
static var icons: Dictionary = {}

static func icon(kind: String) -> Texture2D:
	if icons.has(kind): return icons[kind]
	if kind == "shop": icons[kind] = Weapons.icon("rifle")
	elif kind == "archive": icons[kind] = preload("res://scripts/expedition/resource_catalog.gd").icon("quartz")
	elif kind == "upgrades": icons[kind] = Weapons.icon("melee")
	elif kind == "launch":
		var image := AtlasTexture.new()
		image.atlas = Vehicles.texture("rocket")
		image.region = Vehicles.region("rocket",0)
		icons[kind] = image
	else:
		var image := Image.create(16,16,false,Image.FORMAT_RGBA8)
		image.fill_rect(Rect2i(2,3,10,11),DARK)
		image.fill_rect(Rect2i(3,4,8,8),LIGHT)
		image.fill_rect(Rect2i(4,5,6,2),GLASS)
		image.fill_rect(Rect2i(11,5,4,6),DARK)
		image.fill_rect(Rect2i(11,6,2,3),LIGHT)
		image.fill_rect(Rect2i(1,13,13,2),METAL)
		icons[kind] = ImageTexture.create_from_image(image)
	return icons[kind]

static func sign(canvas: CanvasItem, at: Vector2, kind: String, accent: Color) -> void:
	canvas.draw_rect(Rect2(at-Vector2(28,22),Vector2(56,44)),DARK)
	canvas.draw_rect(Rect2(at-Vector2(24,18),Vector2(48,36)),Color("242c43"))
	canvas.draw_rect(Rect2(at+Vector2(-24,16),Vector2(48,2)),accent)
	var texture := icon(kind)
	if texture != null:
		var source := texture.get_size()
		var scale := maxf(1,floorf(minf(40/source.x,28/source.y)))
		var size := source*scale
		canvas.draw_texture_rect(texture,Rect2(at-size*.5,size),false)

static func backdrop(canvas: CanvasItem) -> void:
	canvas.draw_circle(Vector2(1230,18),162,Color("192238"))
	canvas.draw_arc(Vector2(1230,18),164,.5,2.7,32,Color("3b4a63"),4)
	for i in 8:
		var y := -92+i*28
		canvas.draw_line(Vector2(1120,y),Vector2(1332,y+24),Color("24324a"),8)

static func viewports(canvas: CanvasItem) -> void:
	# Viewports sit on the non-walkable outer hull, not in the movement lanes.
	for at in [Vector2(200,128),Vector2(800,128)]:
		canvas.draw_rect(Rect2(at,Vector2(280,18)),DARK)
		canvas.draw_rect(Rect2(at+Vector2(4,4),Vector2(272,8)),GLASS)
		for x in [68,136,204]: canvas.draw_rect(Rect2(at+Vector2(x,0),Vector2(4,18)),METAL)

static func hub(canvas: CanvasItem) -> void:
	canvas.draw_arc(Vector2(640,520),62,0,TAU,8,Color("3e5266"),4)
	canvas.draw_arc(Vector2(640,520),44,.35,5.6,12,GLASS,4)
	canvas.draw_circle(Vector2(640,520),12,METAL)
	canvas.draw_rect(Rect2(690,506,8,8),LIGHT)
	# Four small directional bays, leaving the central plaza open.
	for at in [Vector2(488,472),Vector2(784,472),Vector2(488,580),Vector2(784,580)]:
		canvas.draw_rect(Rect2(at,Vector2(16,4)),Color("3e5266"))

static func lived_in(canvas: CanvasItem) -> void:
	# A maintenance suit, family photograph, seedlings and luggage imply a home.
	canvas.draw_rect(Rect2(144,174,32,48),DARK)
	canvas.draw_rect(Rect2(152,178,16,12),LIGHT)
	canvas.draw_rect(Rect2(152,194,16,16),METAL)
	canvas.draw_rect(Rect2(152,210,4,8),LIGHT)
	canvas.draw_rect(Rect2(164,210,4,8),LIGHT)
	canvas.draw_rect(Rect2(462,628,36,28),METAL)
	canvas.draw_rect(Rect2(466,632,28,20),DARK)
	for x in [470,478,486]:
		canvas.draw_rect(Rect2(x,636,4,4),LIGHT)
		canvas.draw_rect(Rect2(x,640,4,8),GLASS)
	for x in [136,168,1104]:
		canvas.draw_rect(Rect2(x,870,24,16),METAL)
		canvas.draw_line(Vector2(x+12,870),Vector2(x+8,846),GLASS,4)
		canvas.draw_line(Vector2(x+12,858),Vector2(x+22,850),GLASS,4)
	for at in [Vector2(756,858),Vector2(790,868),Vector2(1104,868)]:
		canvas.draw_rect(Rect2(at,Vector2(24,20)),DARK)
		canvas.draw_rect(Rect2(at+Vector2(4,4),Vector2(16,12)),METAL)
		canvas.draw_rect(Rect2(at+Vector2(8,0),Vector2(8,4)),LIGHT)

static func dock(canvas: CanvasItem) -> void:
	canvas.draw_rect(Rect2(848,624,240,208),DARK,false,8)
	canvas.draw_rect(Rect2(856,632,224,192),Color("3b5068"),false,4)
	for at in [Vector2(852,628),Vector2(1068,628),Vector2(852,808),Vector2(1068,808)]:
		canvas.draw_rect(Rect2(at,Vector2(12,12)),GLASS)
	for x in range(856,1080,32):
		canvas.draw_line(Vector2(x,816),Vector2(x+12,828),LIGHT,4)
	for y in range(652,784,24):
		canvas.draw_rect(Rect2(828,y,8,12),METAL)
		canvas.draw_rect(Rect2(1100,y,8,12),METAL)
