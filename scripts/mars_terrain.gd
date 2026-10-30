@tool
extends RefCounted

const FLOORS = [preload("res://assets/cenarios/TerraMarte1.png"), preload("res://assets/cenarios/TerraMarte2.png")]
const DETAILS = [
	preload("res://assets/cenarios/Cogumelo1.png"),
	preload("res://assets/cenarios/Cogumelo2.png"),
	preload("res://assets/cenarios/Cogumelo3.png"),
	preload("res://assets/cenarios/MusgoMarte4.png"),
	preload("res://assets/cenarios/PedraMarte0.png"),
	preload("res://assets/cenarios/PedraMarte1.png"),
	preload("res://assets/cenarios/PedraMarte2.png"),
	preload("res://assets/cenarios/PedraMarte3.png"),
	preload("res://assets/cenarios/PedraMarte4.png")
]

static func scatter(arena: Node2D, bounds: Rect2) -> Array[Dictionary]:
	var rng := RandomNumberGenerator.new()
	if Engine.is_editor_hint():
		rng.seed = hash(arena.scene_file_path)
	else:
		rng.randomize()
	var result: Array[Dictionary] = []
	# A small fixed budget, generated once per arena, keeps the floor readable.
	var count := mini(28, int(bounds.get_area() / 50000.0))
	var interior := bounds.grow(-64)
	for attempt in 300:
		if result.size() >= count: break
		var at := Vector2(rng.randf_range(interior.position.x, interior.end.x), rng.randf_range(interior.position.y, interior.end.y)).snapped(Vector2(2, 2))
		var blocked := false
		for marker_name in ["PlayerSpawn", "Portal", "BossSpawn"]:
			var marker := arena.get_node_or_null(NodePath(marker_name)) as Node2D
			if marker != null and at.distance_to(marker.position) < 140: blocked = true
		for marker in arena.get_node("SpawnGates").get_children():
			if at.distance_to(marker.position) < 100: blocked = true
		for cover in arena.get_node("Obstacles").get_children():
			if cover.get_rect().grow(48).has_point(at): blocked = true
		for detail in result:
			if at.distance_to(detail.pos) < 120: blocked = true
		if not blocked:
			result.append({"pos": at, "texture": DETAILS[rng.randi_range(0, DETAILS.size() - 1)]})
	return result

static func draw_floor(canvas: CanvasItem, bounds: Rect2, variant: int, details: Array[Dictionary]) -> void:
	var source: Texture2D = FLOORS[posmod(variant, FLOORS.size())]
	var tile_size := source.get_size() * 2
	for y in ceili(bounds.size.y / tile_size.y):
		for x in ceili(bounds.size.x / tile_size.x):
			var at := bounds.position + Vector2(x, y) * tile_size
			var size := Vector2(minf(tile_size.x, bounds.end.x - at.x), minf(tile_size.y, bounds.end.y - at.y))
			canvas.draw_texture_rect_region(source, Rect2(at, size), Rect2(Vector2.ZERO, size / 2))
	for detail in details:
		var texture: Texture2D = detail.texture
		var size := texture.get_size() * 2
		canvas.draw_texture_rect(texture, Rect2(detail.pos - size * 0.5, size), false)
