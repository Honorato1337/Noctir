extends CanvasLayer

const WORLD_SIZE := Vector2(3200.0, 6400.0)
const BOX_SIZE := Vector2(118.0, 192.0)
const MAP_OFFSET := Vector2(8.0, 22.0)
const MAP_SIZE := Vector2(102.0, 162.0)

var game: Node2D
var expedition: Node2D
var _panel: Control
var _tick := 0.0


class RadarDisplay extends Control:
	var radar: CanvasLayer

	func _draw() -> void:
		if radar == null or not is_instance_valid(radar.game) or not is_instance_valid(radar.expedition):
			return
		var game: Node2D = radar.game
		var exp: Node2D = radar.expedition
		# Painel escuro estilo interface do HUD
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.06, 0.12, 0.82))
		draw_rect(Rect2(Vector2.ZERO, size), Color("53a1ad"), false, 2.0)
		if game.font != null:
			draw_string(game.font, Vector2(8, 15), "RADAR · MARTE", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("8bd7ca"))
		var map_rect := Rect2(MAP_OFFSET, MAP_SIZE)
		draw_rect(map_rect, Color(0.08, 0.05, 0.09, 0.90))
		draw_rect(map_rect, Color(0.24, 0.34, 0.42, 0.7), false, 1.0)

		var sx := MAP_SIZE.x / WORLD_SIZE.x
		var sy := MAP_SIZE.y / WORLD_SIZE.y
		var to_map := func(wp: Vector2) -> Vector2:
			return MAP_OFFSET + Vector2(clampf(wp.x * sx, 2.0, MAP_SIZE.x - 2.0), clampf(wp.y * sy, 2.0, MAP_SIZE.y - 2.0))

		# Silhueta simplificada do corredor + 3 ramais + salas norte/sul
		var lane_col := Color(0.32, 0.16, 0.22, 0.85)
		draw_rect(Rect2(to_map.call(Vector2(1080, 520)), Vector2(1040 * sx, 5430 * sy)), lane_col)
		draw_rect(Rect2(to_map.call(Vector2(1050, 5500)), Vector2(1100 * sx, 760 * sy)), lane_col)
		draw_rect(Rect2(to_map.call(Vector2(980, 90)), Vector2(1240 * sx, 860 * sy)), lane_col)
		draw_rect(Rect2(to_map.call(Vector2(310, 4320)), Vector2(1010 * sx, 520 * sy)), lane_col)
		draw_rect(Rect2(to_map.call(Vector2(1880, 2920)), Vector2(1010 * sx, 520 * sy)), lane_col)
		draw_rect(Rect2(to_map.call(Vector2(310, 1570)), Vector2(1010 * sx, 520 * sy)), lane_col)

		# Portao do Boss / Saida Norte
		if not exp.gate_open:
			var g0: Vector2 = to_map.call(exp.GATE.position)
			var g1: Vector2 = to_map.call(Vector2(exp.GATE.end.x, exp.GATE.position.y))
			draw_line(g0, g1, Color("ff695a"), 2.0)
		else:
			var ep: Vector2 = to_map.call(exp.EXIT)
			var pts := PackedVector2Array([ep + Vector2(0, -4), ep + Vector2(4, 0), ep + Vector2(0, 4), ep + Vector2(-4, 0)])
			draw_colored_polygon(pts, Color("78fae6"))

		# Entradas de Dungeon (verde = aberta, cinza riscado = ja explorada)
		if is_instance_valid(exp.dungeons):
			for idx in exp.dungeons.ENTRIES.size():
				var dp: Vector2 = to_map.call(exp.dungeons.ENTRIES[idx])
				var is_used: bool = idx in exp.dungeons.used
				if is_used:
					draw_rect(Rect2(dp - Vector2(3, 3), Vector2(6, 6)), Color("6b7485"))
					draw_line(dp - Vector2(2, 2), dp + Vector2(2, 2), Color("1f2638"), 1.0)
				else:
					draw_rect(Rect2(dp - Vector2(3, 3), Vector2(6, 6)), Color("64df7c"))

		# Ninhos opcionais e obrigatorios
		for nest in exp.nests:
			if not is_instance_valid(nest) or nest.is_queued_for_deletion():
				continue
			var np: Vector2 = to_map.call(nest.position)
			if nest.required:
				var dpts := PackedVector2Array([np + Vector2(0, -3), np + Vector2(3, 0), np + Vector2(0, 3), np + Vector2(-3, 0)])
				draw_colored_polygon(dpts, Color("ff8a5b"))
			else:
				draw_rect(Rect2(np - Vector2(1.5, 1.5), Vector2(3, 3)), Color(0.77, 0.49, 0.31, 0.72))

		# Jogador
		if is_instance_valid(game.player):
			var pp: Vector2 = to_map.call(game.player.position)
			draw_arc(pp, 4.5, 0.0, TAU, 12, Color("78fae6"), 1.5)
			draw_rect(Rect2(pp - Vector2(2, 2), Vector2(4, 4)), Color.WHITE)


func _ready() -> void:
	layer = 5
	_panel = RadarDisplay.new()
	_panel.radar = self
	_panel.size = BOX_SIZE
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_panel)
	_sync_layout()


func _sync_layout() -> void:
	if not is_instance_valid(game):
		return
	var view := get_viewport().get_visible_rect().size
	var touch: bool = is_instance_valid(game.controls) and game.controls.touch_enabled()
	_panel.position = Vector2(view.x - 128.0, 178.0) if touch else Vector2(view.x - 134.0, 152.0)


func sync_visibility() -> void:
	var show_radar: bool = (
		is_instance_valid(game)
		and is_instance_valid(expedition)
		and not game.smoke_mode
		and game.state == "playing"
		and not expedition.in_dungeon()
	)
	visible = show_radar
	if show_radar:
		_sync_layout()


func _process(delta: float) -> void:
	sync_visibility()
	if not visible:
		return
	_tick += delta
	if _tick >= 0.066:
		_tick = 0.0
		_panel.queue_redraw()
