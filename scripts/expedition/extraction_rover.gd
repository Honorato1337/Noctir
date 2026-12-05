extends Node2D
const I18n = preload("res://scripts/core/i18n.gd")
const Vehicles = preload("res://scripts/world/expedition_vehicles.gd")
const Vfx = preload("res://scripts/combat/pixel_effects.gd")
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

	draw_rect(Rect2(at+Vector2(-82, 42), Vector2(164, 14)), Color(0.03, 0.04, 0.08, 0.65))
	Vehicles.draw_vehicle(self, game.extraction_vehicle(), at, Vector2(192, 192), int(clock*5)%2 if game.extraction_vehicle() == "rocket" else 0)
	for side in [-1, 1]:
		var point: Vector2 = at + Vector2(side*106, 46)
		draw_line(point, point+Vector2(-side*16, 0), mint, 3)
		draw_line(point, point+Vector2(0,-14), mint, 3)
	Vfx.draw_particle(self, at+Vector2(8,-96), Vector2.ONE*16, 0, int(clock*8)%4, ring_col)

	# Grande indicador visual flutuante acima do veículo mostrando [E] para terminar a fase
	var key_hint: String = game.controls.hint("interact") if is_instance_valid(game.controls) else "E"
	var prompt := I18n.tf("APERTE [%s] PARA TERMINAR A FASE", [key_hint]) if near else I18n.tf("%s · APERTE [%s] PARA ENCERRAR", [game.extraction_name(), key_hint])
	var bob := sin(clock * 6.0) * 5.0
	var title_font: Font = preload("res://fonts/interface_title.tres")
	var width: float = title_font.get_string_size(prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
	var box_w := width + 74.0
	var label := Rect2(at + Vector2(-box_w * 0.5, -168.0 + bob), Vector2(box_w, 46.0))
	draw_rect(Rect2(label.position + Vector2(0, 4), label.size), Color(0.03, 0.04, 0.08, 0.75))
	draw_rect(label, Color("090f22"))
	draw_rect(label, ring_col, false, 3.0 if near else 2.0)

	# Tecla [E] estilizada em destaque na esquerda da faixa
	var cap := Rect2(label.position + Vector2(8, 5), Vector2(36, 36))
	draw_rect(cap, Color("182848"))
	draw_rect(cap, ring_col, false, 2.0)
	draw_string(title_font, cap.position + Vector2(10, 27), key_hint.substr(0, 2), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, ring_col)
	draw_string(title_font, label.position + Vector2(54, 31), prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("fff7d6") if near else mint)
	# Seta apontando para o veículo
	var chev_y := label.end.y + 4.0
	draw_line(Vector2(at.x - 10, chev_y), Vector2(at.x, chev_y + 9), ring_col, 3.0)
	draw_line(Vector2(at.x + 10, chev_y), Vector2(at.x, chev_y + 9), ring_col, 3.0)
