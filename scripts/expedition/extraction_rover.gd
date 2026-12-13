extends Node2D
const Vehicles = preload("res://scripts/world/expedition_vehicles.gd")
const Vfx = preload("res://scripts/combat/pixel_effects.gd")
const CAP_TEX := preload("res://assets/ui/organic/panel_card_32x32.png")
static var _cap_styles: Dictionary = {}

static func _cap_style(tint: Color) -> StyleBoxTexture:
	var key := tint.to_html(false)
	if _cap_styles.has(key):
		return _cap_styles[key]
	var s := StyleBoxTexture.new()
	s.texture = CAP_TEX
	s.texture_margin_left = 8.0
	s.texture_margin_top = 8.0
	s.texture_margin_right = 8.0
	s.texture_margin_bottom = 8.0
	s.modulate_color = Color.WHITE.lerp(tint, 0.35)
	_cap_styles[key] = s
	return s
var game: Node2D
var clock := 0.0
func _process(delta: float) -> void:
	if not is_instance_valid(game): return
	visible = game.state in ["cleared", "exit"] or (game.state == "paused" and game.room_cleared)
	if game.state in ["cleared", "exit"]: clock += delta
	queue_redraw()
func _draw() -> void:
	if not visible or not is_instance_valid(game): return
	var at: Vector2 = game.portal
	var near: bool = is_instance_valid(game.player) and game.player.position.distance_to(at) < game.EXTRACTION_RANGE
	var mint := Color("71e4c5")
	var gold := Color("ffe27a")
	var ring_col := gold if near else mint
	var pulse := 0.5 + 0.5 * sin(clock * (7.0 if near else 4.0))
	draw_circle(at, game.EXTRACTION_RANGE, Color(ring_col, 0.08 + 0.06 * pulse))
	draw_arc(at, game.EXTRACTION_RANGE, 0.0, TAU, 48, Color(ring_col, 0.55 + 0.35 * pulse), 3.0 if near else 2.0)

	draw_set_transform(at + Vector2(0, 48), 0.0, Vector2(2.4, 0.45))
	draw_circle(Vector2.ZERO, 34.0, Color(0.03, 0.04, 0.08, 0.55))
	draw_set_transform(Vector2.ZERO)
	Vehicles.draw_vehicle(self, game.extraction_vehicle(), at, Vector2(192, 192), int(clock*5)%2 if game.extraction_vehicle() == "rocket" else 0)
	for side in [-1, 1]:
		var point: Vector2 = at + Vector2(side*106, 46)
		draw_line(point, point+Vector2(-side*16, 0), mint, 3)
		draw_line(point, point+Vector2(0,-14), mint, 3)
	Vfx.draw_particle(self, at+Vector2(8,-96), Vector2.ONE*16, 0, int(clock*8)%4, ring_col)

	# Indicador compacto apenas com a tecla de interação [E] acima do veículo
	var key_hint: String = game.controls.hint("interact") if is_instance_valid(game.controls) else "E"
	var bob := sin(clock * 6.0) * 5.0
	var title_font: Font = preload("res://fonts/interface_title.tres")
	var cap := Rect2(at + Vector2(-22.0, -156.0 + bob), Vector2(44.0, 42.0))
	draw_style_box(_cap_style(ring_col), cap)
	var key_txt := key_hint.substr(0, 2)
	var kw: float = title_font.get_string_size(key_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	draw_string(title_font, cap.position + Vector2((cap.size.x - kw) * 0.5, 29.0), key_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("fff7d6") if near else ring_col)
	var chev_y := cap.end.y + 4.0
	draw_line(Vector2(at.x - 9, chev_y), Vector2(at.x, chev_y + 8), ring_col, 3.0)
	draw_line(Vector2(at.x + 9, chev_y), Vector2(at.x, chev_y + 8), ring_col, 3.0)
