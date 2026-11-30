extends RefCounted

# Category cues supplement each item's own icon: color is never the only cue.
const CONSUMABLE := Color("79cfff")
const EQUIPMENT := Color("ffad62")
const EQUIPMENT_KEYS := ["mine","turret","beacon"]
static var icon_regions: Dictionary = {}

static func is_equipment(kind: String) -> bool:
	return kind in EQUIPMENT_KEYS

static func category(kind: String) -> String:
	return "equipment" if is_equipment(kind) else "consumable"

static func tint(kind: String) -> Color:
	return EQUIPMENT if is_equipment(kind) else CONSUMABLE

static func draw_icon(canvas: CanvasItem, texture: Texture2D, at: Vector2, max_extent: float = 32.0) -> void:
	var id := texture.get_instance_id()
	if not icon_regions.has(id):
		var image := texture.get_image()
		if image != null:
			if image.is_compressed(): image.decompress()
			icon_regions[id] = Rect2(image.get_used_rect())
		else: icon_regions[id] = Rect2(Vector2.ZERO,texture.get_size())
	var region: Rect2 = icon_regions[id]
	if not region.has_area(): return
	var scale := floorf(minf(max_extent/region.size.x,max_extent/region.size.y))
	# Integer enlargement for current pixel icons; nearest downsampling if an
	# artist later supplies a larger source. No source asset is overwritten.
	if scale < 1: scale = minf(max_extent/region.size.x,max_extent/region.size.y)
	var extent := region.size*scale
	canvas.draw_texture_rect_region(texture,Rect2((at-extent*.5).snapped(Vector2.ONE),extent),region)

static func draw_marker(canvas: CanvasItem, at: Vector2, kind: String, mounted: bool = false) -> void:
	var color := tint(kind)
	if is_equipment(kind):
		canvas.draw_rect(Rect2(at-Vector2(28,28),Vector2(56,56)),Color(color,.10))
		if mounted:
			for side in [-1,1]:
				canvas.draw_line(at+Vector2(side*23,10),at+Vector2(side*23,25),color,3)
				canvas.draw_line(at+Vector2(side*23,25),at+Vector2(side*12,25),color,3)
		else:
			canvas.draw_rect(Rect2(at-Vector2(24,24),Vector2(48,48)),Color(color,.85),false,2)
			canvas.draw_rect(Rect2(at+Vector2(-8,26),Vector2(16,4)),color)
	else:
		canvas.draw_circle(at,29,Color(color,.10))
		canvas.draw_arc(at,24,0,TAU,32,Color(color,.9),2)
		canvas.draw_circle(at+Vector2(0,28),3,color)
