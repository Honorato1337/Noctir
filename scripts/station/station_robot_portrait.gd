extends Control

const NPC = preload("res://scripts/station/station_npc.gd")
const ARMORER_SHEET := preload("res://assets/station/armorer_portrait_sheet.png")
const ARMORER_FRAME_SIZE := Vector2(128, 92)
const ARMORER_COLUMNS := 4
const ARMORER_FRAME_COUNT := 12
const BAR_BACKDROP := preload("res://assets/station/zeka_bar_backdrop.png")

var kind := 1
var accent := Color("8dc7ad")
var counter_scene := false
var clock := 0.0
var frame := Rect2()

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(queue_redraw)
	if kind != 2:
		custom_minimum_size = custom_minimum_size.max(ARMORER_FRAME_SIZE)
	frame = _frame_at(clock)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	clock += delta
	var next_frame := _frame_at(clock)
	if next_frame != frame:
		frame = next_frame
		queue_redraw()

func _frame_at(elapsed: float) -> Rect2:
	if kind == 2:
		return NPC.frame_at(kind, elapsed)
	var index := int(elapsed * 10.0) % ARMORER_FRAME_COUNT
	var origin := Vector2(index % ARMORER_COLUMNS, floori(float(index) / ARMORER_COLUMNS)) * ARMORER_FRAME_SIZE
	return Rect2(origin, ARMORER_FRAME_SIZE)

func _draw() -> void:
	if kind == 2 and counter_scene:
		_draw_bar(frame)
		return
	var sheet := NPC.BARTENDER if kind == 2 else ARMORER_SHEET
	var scale_px := maxf(1.0, floorf(minf(size.x / frame.size.x, size.y / frame.size.y)))
	var extent := frame.size * scale_px
	draw_texture_rect_region(sheet, Rect2(((size - extent) * 0.5).floor(), extent), frame)

func _draw_bar(frame: Rect2) -> void:
	var backdrop_size := BAR_BACKDROP.get_size()
	var scale_px := maxf(1.0, floorf(minf(size.x / backdrop_size.x, size.y / backdrop_size.y)))
	var extent := backdrop_size * scale_px
	var origin := ((size - extent) * 0.5).floor()
	draw_texture_rect(BAR_BACKDROP, Rect2(origin, extent), false)
	var sprite_origin := origin + Vector2((backdrop_size.x - frame.size.x) * 0.5, 18) * scale_px
	draw_texture_rect_region(NPC.BARTENDER, Rect2(sprite_origin, frame.size * scale_px), frame)
	# The countertop and its front cover the bartender's lower body.
	var counter := Rect2(0, 69, backdrop_size.x, backdrop_size.y - 69)
	draw_texture_rect_region(BAR_BACKDROP, Rect2(origin + counter.position * scale_px, counter.size * scale_px), counter)
