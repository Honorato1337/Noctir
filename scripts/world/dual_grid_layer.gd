@tool
extends TileMapLayer

## Camada visual de Grade Dupla (Dual-Grid): lê `MapaLogico` e preenche automaticamente
## os 16 tiles de cantos/bordas (bitmask TL*1 + TR*2 + BL*4 + BR*8) com deslocamento de (-16, -16).
@export var logic_layer_path := NodePath("../MapaLogico")
@export var terrain_source_id := 0
@export var floor_atlas_coord := Vector2i(0, 0)
@export var auto_refresh_in_editor := true

var _editor_clock := 0.0
var _last_signature := -1


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	position = Vector2(-16, -16)
	var logic := get_node_or_null(logic_layer_path) as TileMapLayer
	if not Engine.is_editor_hint():
		if is_instance_valid(logic):
			logic.visible = false
			if get_used_cells().is_empty() and not logic.get_used_cells().is_empty():
				rebuild_from_logic()
	else:
		_last_signature = _compute_signature(logic)
		if get_used_cells().is_empty() and is_instance_valid(logic) and not logic.get_used_cells().is_empty():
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
