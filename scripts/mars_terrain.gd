@tool
extends RefCounted

# Ground-only materials, in their authored progression. Never used as cover.
const EARTH = [preload("res://assets/cenarios/TerraMarte0.png"), preload("res://assets/cenarios/TerraMarte1.png"), preload("res://assets/cenarios/TerraMarte2.png"), preload("res://assets/cenarios/TerraMarte3.png"), preload("res://assets/cenarios/TerraMarte4.png")]
const MUSHROOMS = [preload("res://assets/cenarios/Cogumelo1.png"), preload("res://assets/cenarios/Cogumelo2.png"), preload("res://assets/cenarios/Cogumelo3.png")]
const ORGANIC_TRANSITION = preload("res://assets/cenarios/complementos/transicao-organica.png")
const TILE := 64.0
static var layouts: Dictionary = {}
static var images: Dictionary = {}

static func pixels(texture: Texture2D) -> Image:
	if not images.has(texture): images[texture] = texture.get_image()
	return images[texture]

static func oriented_pixel(texture: Texture2D, point: Vector2i, turns: int, mirror: bool) -> Color:
	var image := pixels(texture)
	var size := image.get_width()
	var uv := Vector2i(posmod(point.x, size), posmod(point.y, size))
	if mirror: uv.y = size - 1 - uv.y
	for turn in posmod(turns, 4): uv = Vector2i(uv.y, size - 1 - uv.x)
	return image.get_pixelv(uv)

static func patch_tile(at: Vector2, patch: Dictionary, variant: int, base: Texture2D) -> Texture2D:
	var output := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	var decal := pixels(ORGANIC_TRANSITION)
	var turns := posmod(variant + int(patch.pos.x / TILE), 4)
	var mirror: bool = patch.moss
	for y in 32:
		for x in 32:
			var point := Vector2i(x, y)
			var world := at + Vector2(x, y) * 2
			# One complete artist-drawn transition shared across all cells.
			# Only its placement is rotated/mirrored, never individual tile edges.
			var uv := Vector2i((world - patch.pos) / 2 + Vector2(128, 128))
			if mirror: uv.x = 255 - uv.x
			for turn in turns: uv = Vector2i(255 - uv.y, uv.x)
			var color := oriented_pixel(base, point, 0, false)
			if Rect2i(0, 0, 256, 256).has_point(uv):
				var overlay := decal.get_pixelv(uv)
				color = color.lerp(Color(overlay.r, overlay.g, overlay.b, 1), overlay.a)
			output.set_pixel(x, y, color)
	return ImageTexture.create_from_image(output)

static func map_index(arena: Node) -> int:
	return clampi(arena.mars_map - 1, 0, 3)

static func ground(bounds: Rect2, variant: int) -> Array[Dictionary]:
	var key := "%s:%d" % [bounds, variant]
	if layouts.has(key): return layouts[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = 7919 + variant * 101
	var patches: Array[Dictionary] = []
	# Broad, separated islands leave most of the arena as readable earth.
	var centers := [Vector2(0.23, 0.27), Vector2(0.74, 0.30), Vector2(0.53, 0.79)]
	for i in centers.size():
		var normalized: Vector2 = centers[i]
		normalized += Vector2(rng.randf_range(-0.05, 0.05), rng.randf_range(-0.05, 0.05))
		patches.append({"pos": bounds.position + normalized * bounds.size, "radius": Vector2(270 + rng.randf_range(-40, 40), 190 + rng.randf_range(-30, 30)), "moss": (i + variant) % 2 == 0})
	var result: Array[Dictionary] = []
	for y in ceili(bounds.size.y / TILE):
		for x in ceili(bounds.size.x / TILE):
			var at := bounds.position + Vector2(x, y) * TILE
			var center := at + Vector2.ONE * TILE * 0.5
			var source: Texture2D = EARTH[1] if rng.randf() < 0.28 else EARTH[0]
			var angle := 0.0
			for patch in patches:
				var relative: Vector2 = (center - patch.pos) / patch.radius
				var distance := relative.length()
				# Gently uneven contours, with wide bands for the transition tiles.
				distance += sin(relative.angle() * 3 + variant) * 0.08
				if distance > 1.75: continue
				source = patch_tile(at, patch, variant, source)
				break
			# Small green details are confined to quiet earth near the islands.
			if source == EARTH[0] and rng.randf() < 0.07: source = EARTH[2]
			result.append({"pos": at, "texture": source, "angle": angle})
	layouts[key] = result
	return result

static func scatter(arena: Node2D, bounds: Rect2) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	if Engine.is_editor_hint(): rng.seed = 104729 + map_index(arena)
	else: rng.randomize()
	var result: Array[Dictionary] = []
	var centers: Array[Vector2] = []
	var interior := bounds.grow(-110)
	for attempt in 300:
		if centers.size() >= 28: break
		var at := Vector2(rng.randf_range(interior.position.x, interior.end.x), rng.randf_range(interior.position.y, interior.end.y)).snapped(Vector2(2, 2))
		var blocked := false
		for marker_name in ["PlayerSpawn", "Portal", "BossSpawn"]:
			var marker := arena.get_node(NodePath(marker_name)) as Node2D
			if at.distance_to(marker.position) < 180: blocked = true
		for cover in arena.get_node("Obstacles").get_children():
			if cover.get_rect().grow(100).has_point(at): blocked = true
		for center in centers:
			if at.distance_to(center) < 165: blocked = true
		if blocked: continue
		centers.append(at)
		var positions: Array[Vector2] = []
		for attempt_mushroom in 16:
			if positions.size() >= 3: break
			var offset := Vector2(rng.randf_range(-48, 48), rng.randf_range(-36, 36)).snapped(Vector2(2, 2))
			var spaced := true
			for previous in positions:
				if offset.distance_to(previous) < 24: spaced = false
			if not spaced: continue
			positions.append(offset)
			result.append({"pos": at + offset, "texture": MUSHROOMS[result.size() % 3], "scale": 3 if rng.randf() < 0.35 else 2, "flip": rng.randf() < 0.5})
	return result

static func draw_floor(canvas: CanvasItem, bounds: Rect2, variant: int, details: Array[Dictionary]) -> void:
	for tile in ground(bounds, variant):
		canvas.draw_set_transform(tile.pos + Vector2.ONE * TILE * 0.5, tile.angle)
		canvas.draw_texture_rect(tile.texture, Rect2(Vector2.ONE * -TILE * 0.5, Vector2.ONE * TILE), false)
	canvas.draw_set_transform(Vector2.ZERO)
	for detail in details:
		var texture: Texture2D = detail.texture
		var size := texture.get_size() * float(detail.scale)
		var rect := Rect2(detail.pos - size * 0.5, size)
		if detail.flip: rect.size.x = -rect.size.x
		canvas.draw_texture_rect(texture, rect, false)
