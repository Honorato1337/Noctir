@tool
extends TileMapLayer

## Camada visual de Grade Dupla (Dual-Grid): lê `MapaLogico` e preenche automaticamente
## os 16 tiles de cantos/bordas (bitmask TL*1 + TR*2 + BL*4 + BR*8) com deslocamento de meia célula.
@export var logic_layer_path := NodePath("../MapaLogico")
@export var terrain_source_id := 0
@export var floor_atlas_coord := Vector2i(0, 0)
@export var auto_refresh_in_editor := true
@export var rebuild_on_load := false

var _editor_clock := 0.0
var _last_signature := -1
var _floor_atlas_exterior: Dictionary = {}


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var logic := get_node_or_null(logic_layer_path) as TileMapLayer
	_cache_floor_atlas()
	if not is_instance_valid(logic) or tile_set == null:
		return
	var half_cell := Vector2(tile_set.tile_size) * 0.5
	position = logic.position + half_cell if rebuild_on_load else -half_cell
	if Engine.is_editor_hint():
		_last_signature = _compute_signature(logic)
	else:
		logic.hide()
	if rebuild_on_load or (get_used_cells().is_empty() and not logic.get_used_cells().is_empty()):
		rebuild_from_logic()


func _process(delta: float) -> void:
	if not Engine.is_editor_hint() or not auto_refresh_in_editor:
		return
	_editor_clock += delta
	if _editor_clock < 0.25:
		return
	_editor_clock = 0.0
	var logic := get_node_or_null(logic_layer_path) as TileMapLayer
	var sig := _compute_signature(logic)
	if sig != _last_signature:
		_last_signature = sig
		rebuild_from_logic()


func _compute_signature(logic: TileMapLayer) -> int:
	if not is_instance_valid(logic):
		return -1
	var h := 0
	for cell: Vector2i in logic.get_used_cells():
		var atlas := logic.get_cell_atlas_coords(cell)
		h = hash([h, cell, atlas])
	return h


func rebuild_from_logic() -> void:
	var logic := get_node_or_null(logic_layer_path) as TileMapLayer
	if not is_instance_valid(logic):
		return
	clear()
	var filled := {}
	var candidates := {}
	for cell: Vector2i in logic.get_used_cells():
		if logic.get_cell_atlas_coords(cell) != floor_atlas_coord:
			continue
		filled[cell] = true
		# Cada célula lógica (lx, ly) influencia os 4 tiles visuais deslocados em (-16, -16):
		for ox in [-1, 0]:
			for oy in [-1, 0]:
				candidates[cell + Vector2i(ox, oy)] = true
	for vcell: Vector2i in candidates.keys():
		var tl := 1 if filled.has(vcell) else 0
		var tr := 2 if filled.has(vcell + Vector2i(1, 0)) else 0
		var bl := 4 if filled.has(vcell + Vector2i(0, 1)) else 0
		var br := 8 if filled.has(vcell + Vector2i(1, 1)) else 0
		var mask := tl + tr + bl + br
		if mask > 0:
			set_cell(vcell, terrain_source_id, Vector2i(mask % 4, mask / 4))


func _cache_floor_atlas() -> void:
	if not rebuild_on_load or tile_set == null or not tile_set.has_source(terrain_source_id):
		return
	var source := tile_set.get_source(terrain_source_id) as TileSetAtlasSource
	if source == null or source.texture == null:
		return
	var image := source.texture.get_image()
	if image == null or image.is_empty():
		return
	for index in source.get_tiles_count():
		var atlas := source.get_tile_id(index)
		_floor_atlas_exterior[atlas] = _transparent_spans(image, source.get_tile_texture_region(atlas))


func has_floor_collision() -> bool:
	return not _floor_atlas_exterior.is_empty()


func _transparent_spans(image: Image, region: Rect2i) -> Array[Rect2]:
	# Store transparent runs as rectangles, merging rows with the same run.
	var spans: Array[Rect2] = []
	var previous := {}
	for y in region.size.y:
		var current := {}
		var x := 0
		while x < region.size.x:
			if image.get_pixelv(region.position + Vector2i(x, y)).a > 0.5:
				x += 1
				continue
			var start := x
			while x < region.size.x and image.get_pixelv(region.position + Vector2i(x, y)).a <= 0.5:
				x += 1
			var span := Vector2i(start, x - start)
			if previous.has(span):
				var index: int = previous[span]
				spans[index].size.y += 1
				current[span] = index
			else:
				current[span] = spans.size()
				spans.append(Rect2(start, y, span.y, 1))
		previous = current
	return spans


func floor_blocked(global_point: Vector2, radius: float) -> bool:
	var point := to_local(global_point)
	radius = maxf(radius, 0.0)
	var tile_size := Vector2(tile_set.tile_size)
	var first := local_to_map(point - Vector2.ONE * radius)
	var last := local_to_map(point + Vector2.ONE * radius)
	var radius_squared := radius * radius
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var cell := Vector2i(x, y)
			var origin := Vector2(cell) * tile_size
			var local := point - origin
			var atlas := get_cell_atlas_coords(cell)
			if not _floor_atlas_exterior.has(atlas):
				if _overlaps_exterior(Rect2(Vector2.ZERO, tile_size), local, radius_squared):
					return true
				continue
			for span: Rect2 in _floor_atlas_exterior[atlas]:
				if _overlaps_exterior(span, local, radius_squared):
					return true
	return false


func _overlaps_exterior(rect: Rect2, point: Vector2, radius_squared: float) -> bool:
	return rect.has_point(point) or point.clamp(rect.position, rect.end).distance_squared_to(point) < radius_squared
