extends Sprite2D
const ARMORER = preload("res://assets/station/armorer.png")
const BARTENDER = preload("res://assets/station/zeka_author_sheet.png")
const BARTENDER_FRAME := Vector2(64, 64)
const BARTENDER_FRAME_COUNT := 15
@export_enum("Armeiro e ferreiro:1", "Zeka:2") var kind := 1
var clock := 0.0
var tick := 0.0
var station: Node2D

func _ready() -> void:
	if owner != null and "game" in owner:
		station = owner

static func sheet_for(npc_kind: int) -> Texture2D:
	if npc_kind == 2: return BARTENDER
	return ARMORER
static func frame_at(npc_kind: int, elapsed: float) -> Rect2:
	if npc_kind == 2:
		var frame := int(elapsed * 10.0) % BARTENDER_FRAME_COUNT
		return Rect2(Vector2(frame * BARTENDER_FRAME.x, 0), BARTENDER_FRAME)
	return Rect2(0, 0, 96, 64)
func _process(delta: float) -> void:
	if kind == 1: return
	if not is_visible_in_tree() or (is_instance_valid(station) and is_instance_valid(station.game) and station.game.state != "station"):
		return
	clock += delta
	tick += delta
	if tick >= (0.05 if kind == 2 else 0.16):
		tick = 0.0
		region_rect = frame_at(kind, clock)
