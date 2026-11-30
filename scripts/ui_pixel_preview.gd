extends Control

# Draw the original artwork with an integer scale and nearest filtering.
# Only transparent padding is excluded; original image resources stay intact.
var texture: Texture2D:
	set(value):
		texture = value
		used_region = Rect2()
		if texture != null:
			var source := texture.get_image()
			if source != null:
				if source.is_compressed(): source.decompress()
				used_region = Rect2(source.get_used_rect())
		queue_redraw()
var max_scale := 12
var used_region := Rect2()

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	if texture == null or used_region.size.x <= 0 or used_region.size.y <= 0: return
	var scale_px := mini(max_scale,maxi(1,floori(minf(size.x/used_region.size.x,size.y/used_region.size.y))))
	var extent := used_region.size*scale_px
	var origin := ((size-extent)*.5).floor()
	draw_texture_rect_region(texture,Rect2(origin,extent),used_region)
