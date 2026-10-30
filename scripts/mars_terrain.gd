@tool
extends RefCounted

const FLOORS = [preload("res://assets/cenarios/TerraMarte1.png"), preload("res://assets/cenarios/TerraMarte2.png"), preload("res://assets/cenarios/TerraMarte3.png"), preload("res://assets/cenarios/TerraMarte4.png")]
const STONES = [preload("res://assets/cenarios/PedraMarte1.png"), preload("res://assets/cenarios/PedraMarte2.png"), preload("res://assets/cenarios/PedraMarte3.png"), preload("res://assets/cenarios/PedraMarte4.png")]
const MUSHROOMS = [preload("res://assets/cenarios/Cogumelo1.png"), preload("res://assets/cenarios/Cogumelo2.png"), preload("res://assets/cenarios/Cogumelo3.png")]
const MOSS = preload("res://assets/cenarios/MusgoMarte4.png")
static var transitions: Dictionary = {}
static var floors: Dictionary = {}

static func floor_texture(variant: int) -> Texture2D:
	if floors.has(variant): return floors[variant]
	var original: Image = FLOORS[variant].get_image()
	var width := original.get_width()
	var stride := width - 8
	var extent := stride * 8
	var output := Image.create(extent, extent, false, Image.FORMAT_RGBA8)
	# Overlapping samples from this map alone remove hard seams in directional
	# transition tiles; wrap coordinates so the resulting texture also tiles.
	for y in extent:
		for x in extent:
			var total := Color(0, 0, 0, 0)
			var weight := 0.0
			for dy in 2:
				for dx in 2:
					var cell := Vector2i(x / stride - dx, y / stride - dy)
					var local := Vector2i(x, y) - cell * stride
					if local.x >= width or local.y >= width: continue
					var edge := mini(mini(local.x + 1, width - local.x), mini(local.y + 1, width - local.y))
					var amount := minf(1.0, float(edge) / 8.0)
					var rotation := posmod(hash(Vector2i(posmod(cell.x, 8), posmod(cell.y, 8))), 4)
					for turn in rotation: local = Vector2i(width - 1 - local.y, local.x)
					total += original.get_pixelv(local) * amount
					weight += amount
			output.set_pixel(x, y, total / weight)
	floors[variant] = ImageTexture.create_from_image(output)
	return floors[variant]

static func map_index(arena: Node) -> int:
	return clampi(arena.mars_map - 1, 0, 3)

# Blend the edges of opaque ground overlays in pixel steps. Original PNGs
# remain intact; the small derived textures are cached once for all arenas.
static func transition(source: Texture2D) -> Texture2D:
	if transitions.has(source): return transitions[source]
	var image := source.get_image()
	image.convert(Image.FORMAT_RGBA8)
	var size := image.get_size()
	for y in size.y:
		for x in size.x:
			var edge := mini(mini(x, size.x - 1 - x), mini(y, size.y - 1 - y))
			var color := image.get_pixel(x, y)
			color.a *= clampf(float(edge) / 3.0, 0, 1)
			image.set_pixel(x, y, color)
	transitions[source] = ImageTexture.create_from_image(image)
	return transitions[source]

static func scatter(arena: Node2D, bounds: Rect2) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	if Engine.is_editor_hint(): rng.seed = hash(arena.scene_file_path)
	else: rng.randomize()
	var result: Array[Dictionary] = []
	var centers: Array[Vector2] = []
	var interior := bounds.grow(-110)
	# Nine spaced natural islands, rather than unrelated square ground stamps.
	for attempt in 300:
		if centers.size() >= 9: break
		var at := Vector2(rng.randf_range(interior.position.x, interior.end.x), rng.randf_range(interior.position.y, interior.end.y)).snapped(Vector2(2, 2))
		var blocked := false
		for marker_name in ["PlayerSpawn", "Portal", "BossSpawn"]:
			var marker := arena.get_node(NodePath(marker_name)) as Node2D
			if at.distance_to(marker.position) < 180: blocked = true
		for marker in arena.get_node("SpawnGates").get_children():
			if at.distance_to(marker.position) < 140: blocked = true
		for cover in arena.get_node("Obstacles").get_children():
			if cover.get_rect().grow(110).has_point(at): blocked = true
		for center in centers:
			if at.distance_to(center) < 240: blocked = true
		if blocked: continue
		centers.append(at)
		if centers.size() % 3 != 0:
			result.append({"pos": at, "texture": transition(MOSS), "scale": 2.0, "tint": Color(1, 1, 1, 0.55)})
		for mushroom in rng.randi_range(2, 3):
			var offset := Vector2(rng.randf_range(-36, 36), rng.randf_range(-24, 24)).snapped(Vector2(2, 2))
			result.append({"pos": at + offset, "texture": MUSHROOMS[rng.randi_range(0, 2)], "scale": 2.0, "tint": Color.WHITE})
	return result

static func draw_floor(canvas: CanvasItem, bounds: Rect2, variant: int, details: Array[Dictionary]) -> void:
	var source: Texture2D = floor_texture(clampi(variant, 0, 3))
	var tile_size := source.get_size() * 2
	for y in ceili(bounds.size.y / tile_size.y):
		for x in ceili(bounds.size.x / tile_size.x):
			var at := bounds.position + Vector2(x, y) * tile_size
			var size := Vector2(minf(tile_size.x, bounds.end.x - at.x), minf(tile_size.y, bounds.end.y - at.y))
			canvas.draw_texture_rect_region(source, Rect2(at, size), Rect2(Vector2.ZERO, size / 2))
	for detail in details:
		var texture: Texture2D = detail.texture
		var size := texture.get_size() * float(detail.scale)
		canvas.draw_texture_rect(texture, Rect2(detail.pos - size * 0.5, size), false, detail.tint)

static func draw_cover(canvas: CanvasItem, bounds: Rect2, variant: int) -> void:
	var source: Texture2D = transition(STONES[clampi(variant, 0, 3)])
	# Matching stone/moss stages also replace the old bright red rock atlas.
	var columns := maxi(1, ceili(bounds.size.x / 96))
	var rows := maxi(1, ceili(bounds.size.y / 96))
	var size := bounds.size / Vector2(columns, rows)
	for y in rows:
		for x in columns:
			canvas.draw_texture_rect(source, Rect2(bounds.position + Vector2(x, y) * size - Vector2(6, 6), size + Vector2(12, 12)), false)

static func draw_walls(canvas: CanvasItem, bounds: Rect2, variant: int) -> void:
	for x in ceili(bounds.size.x / 64):
		var width := minf(64, bounds.size.x - x * 64)
		for y: float in [bounds.position.y - 40, bounds.end.y]:
			draw_cover(canvas, Rect2(bounds.position.x + x * 64, y, width, 40), variant)
	for y in ceili(bounds.size.y / 64):
		var height := minf(64, bounds.size.y - y * 64)
		for x: float in [bounds.position.x - 40, bounds.end.x]:
			draw_cover(canvas, Rect2(x, bounds.position.y + y * 64, 40, height), variant)
