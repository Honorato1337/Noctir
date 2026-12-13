extends Node2D
const BLACKSMITH = preload("res://assets/station/andrezam_sheet.png")
const ARMORER = preload("res://assets/station/m8_sheet.png")
const BARTENDER = preload("res://assets/station/zeka_author_sheet.png")
const BARTENDER_FRAME := Vector2(64, 64)
const BARTENDER_FRAME_COUNT := 15
const FRAME_SIZE := Vector2(32,32)
var kind := 1
var game: Node2D
var clock := 0.0
var tick := 0.0
var sheet: Texture2D
func _ready() -> void: sheet = texture(kind)
static func texture(npc_kind: int) -> Texture2D:
	if npc_kind == 2: return BARTENDER
	if npc_kind == 0: return BLACKSMITH
	return ARMORER
static func frame_at(npc_kind: int, elapsed: float) -> Rect2:
	if npc_kind == 2:
		var frame := int(elapsed * 10.0) % BARTENDER_FRAME_COUNT
		return Rect2(Vector2(frame * BARTENDER_FRAME.x, 0), BARTENDER_FRAME)
	var frame := int(elapsed * 2.5) % 4
	return Rect2(Vector2(frame % 2, frame >> 1) * FRAME_SIZE, FRAME_SIZE)
func _process(delta: float) -> void:
	if not is_visible_in_tree() or (is_instance_valid(game) and game.state != "station"): return
	clock += delta; tick += delta
	if tick >= (0.05 if kind == 2 else 0.16):
		tick = 0
		queue_redraw()
func _draw() -> void:
	if sheet == null: return
	draw_texture_rect_region(sheet,Rect2(Vector2(-32,-52),FRAME_SIZE*2),frame_at(kind, clock))
