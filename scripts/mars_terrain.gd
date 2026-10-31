@tool
extends RefCounted

# Ground-only materials, in their authored progression. Never used as cover.
const EARTH = [preload("res://assets/cenarios/TerraMarte0.png"), preload("res://assets/cenarios/TerraMarte1.png"), preload("res://assets/cenarios/TerraMarte2.png"), preload("res://assets/cenarios/TerraMarte3.png"), preload("res://assets/cenarios/TerraMarte4.png")]
const STONE = [preload("res://assets/cenarios/PedraMarte0.png"), preload("res://assets/cenarios/PedraMarte1.png"), preload("res://assets/cenarios/PedraMarte2.png"), preload("res://assets/cenarios/PedraMarte3.png"), preload("res://assets/cenarios/PedraMarte4.png")]
const MUSHROOMS = [preload("res://assets/cenarios/Cogumelo1.png"), preload("res://assets/cenarios/Cogumelo2.png"), preload("res://assets/cenarios/Cogumelo3.png")]
const MOSS_EDGE = preload("res://assets/cenarios/MusgoMarte4.png")
const TILE := 64.0
static var layouts: Dictionary = {}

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
				if distance > 1.35: continue
				# Both earth transition sprites have their dense side on the right.
				angle = roundf((patch.pos - center).angle() / (PI / 2)) * PI / 2
				if distance > 1.06:
					source = EARTH[3]
				elif distance > 0.76:
					source = MOSS_EDGE if patch.moss else EARTH[4]
				else:
					var stage := clampi(int((0.76 - distance) * 7), 0, 4) if patch.moss else 0
					source = STONE[stage]
					angle = 0.0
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
		if centers.size() >= 12: break
		var at := Vector2(rng.randf_range(interior.position.x, interior.end.x), rng.randf_range(interior.position.y, interior.end.y)).snapped(Vector2(2, 2))
		var blocked := false
		for marker_name in ["PlayerSpawn", "Portal", "BossSpawn"]:
			var marker := arena.get_node(NodePath(marker_name)) as Node2D
			if at.distance_to(marker.position) < 180: blocked = true
		for cover in arena.get_node("Obstacles").get_children():
			if cover.get_rect().grow(100).has_point(at): blocked = true
		for center in centers:
			if at.distance_to(center) < 210: blocked = true
		if blocked: continue
		centers.append(at)
		for mushroom in rng.randi_range(1, 3):
			var offset := Vector2(rng.randf_range(-32, 32), rng.randf_range(-24, 24)).snapped(Vector2(2, 2))
			result.append({"pos": at + offset, "texture": MUSHROOMS[rng.randi_range(0, 2)]})
	return result

static func draw_floor(canvas: CanvasItem, bounds: Rect2, variant: int, details: Array[Dictionary]) -> void:
	for tile in ground(bounds, variant):
		canvas.draw_set_transform(tile.pos + Vector2.ONE * TILE * 0.5, tile.angle)
		canvas.draw_texture_rect(tile.texture, Rect2(Vector2.ONE * -TILE * 0.5, Vector2.ONE * TILE), false)
	canvas.draw_set_transform(Vector2.ZERO)
	for detail in details:
		var texture: Texture2D = detail.texture
		var size := texture.get_size() * 2
		canvas.draw_texture_rect(texture, Rect2(detail.pos - size * 0.5, size), false)
