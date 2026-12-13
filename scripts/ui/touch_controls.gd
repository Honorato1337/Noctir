extends Control

const I18n = preload("res://scripts/core/i18n.gd")
const ABILITY_ICONS = {"berserk": preload("res://assets/items/berserk_32x32.png"), "rewind": preload("res://assets/items/echo_32x32.png")}
const SlotFrame = preload("res://scripts/ui/pixel_slot.gd")
const CONTROL_ORDER := ["left_stick", "right_stick", "dash", "rewind", "berserk", "interact", "switch_weapon", "radio", "pause", "slot_one", "slot_two", "slot_three"]
const CONTROL_LABELS := {
	"left_stick": "MOVER",
	"right_stick": "MIRAR",
	"dash": "DASH",
	"rewind": "ECO",
	"berserk": "FÚRIA",
	"interact": "USAR / ROVER",
	"switch_weapon": "ARMA",
	"radio": "RÁDIO",
	"pause": "PAUSA",
	"slot_one": "SLOT 1",
	"slot_two": "SLOT 2",
	"slot_three": "SLOT 3",
}

var game: Node2D
var fingers: Dictionary = {}
var left_id := -1
var right_id := -1
var floating_origin := Vector2.ZERO
var left_offset := Vector2.ZERO
var right_offset := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		release_all()


func hud_scale() -> float:
	if is_instance_valid(game) and is_instance_valid(game.preferences):
		return clampf(game.preferences.touch_scale, 0.75, 1.1 if game.preferences.access.one_hand else 1.45)
	return 1.0


func hud_opacity() -> float:
	if is_instance_valid(game) and is_instance_valid(game.preferences):
		return clampf(game.preferences.touch_opacity, 0.30, 1.0)
	return 0.85


func hud_preset() -> int:
	if is_instance_valid(game) and is_instance_valid(game.preferences):
		return clampi(game.preferences.touch_preset, 0, 3)
	return 0


func button_radius() -> float:
	return 38.0 * hud_scale()


func stick_radius() -> float:
	return 68.0 * hud_scale()


static func default_layout_for(preset: int, view_size: Vector2, scale_factor: float = 1.0) -> Dictionary:
	var w := maxf(640.0, view_size.x)
	var h := maxf(360.0, view_size.y)
	# Preset 0: Ergonomico (Arco natural do polegar direito + sticks confortaveis)
	var layout := {
		"left_stick": Vector2(142.0, h - 122.0),
		"right_stick": Vector2(w - 148.0, h - 122.0),
		"dash": Vector2(w - 58.0, h - 252.0),
		"rewind": Vector2(w - 150.0, h - 298.0),
		"berserk": Vector2(w - 248.0, h - 270.0),
		"interact": Vector2(w - 294.0, h - 174.0),
		"switch_weapon": Vector2(w - 282.0, h - 66.0),
		"radio": Vector2(78.0, h - 258.0),
		"pause": Vector2(w - 48.0, 128.0),
		"slot_one": Vector2(w * 0.5 - 102.0, h - 66.0),
		"slot_two": Vector2(w * 0.5, h - 66.0),
		"slot_three": Vector2(w * 0.5 + 102.0, h - 66.0),
	}
	if preset == 1:
		# Compacto: puxado para as bordas inferiores (telas menores, sem sobreposicao)
		layout.left_stick = Vector2(108.0, h - 98.0)
		layout.right_stick = Vector2(w - 114.0, h - 98.0)
		layout.dash = Vector2(w - 50.0, h - 220.0)
		layout.rewind = Vector2(w - 138.0, h - 246.0)
		layout.berserk = Vector2(w - 226.0, h - 224.0)
		layout.interact = Vector2(w - 248.0, h - 136.0)
		layout.switch_weapon = Vector2(168.0, h - 214.0)
		layout.radio = Vector2(64.0, h - 216.0)
		layout.pause = Vector2(w - 44.0, 118.0)
		layout.slot_one = Vector2(w * 0.5 - 92.0, h - 56.0)
		layout.slot_two = Vector2(w * 0.5, h - 56.0)
		layout.slot_three = Vector2(w * 0.5 + 92.0, h - 56.0)
	# Spread the arc as buttons grow, keeping room for the three central slots.
	if scale_factor > 1.0:
		var expanded := {
			"left_stick": Vector2(154, h - 130),
			"right_stick": Vector2(w - 152, h - 130),
			"dash": Vector2(w - 66, h - 318),
			"rewind": Vector2(w - 182, h - 400),
			"berserk": Vector2(w - 314, h - 368),
			"interact": Vector2(w - 332, h - 234),
			"switch_weapon": Vector2(232, h - 316) if preset == 1 else Vector2(w - 316, h - 90),
			"radio": Vector2(78, h - 316),
			"slot_one": Vector2(w * 0.5 - 130, h - 70),
			"slot_two": Vector2(w * 0.5, h - 70),
			"slot_three": Vector2(w * 0.5 + 130, h - 70),
		}
		var weight := clampf((scale_factor - 1.0) / 0.45, 0.0, 1.0)
		for key in expanded:
			layout[key] = layout[key].lerp(expanded[key], weight)
	if preset == 2:
		# Canhoto: espelha sticks e arco de acoes horizontalmente
		for k: String in layout.keys():
			if k in ["slot_one", "slot_two", "slot_three"]:
				continue
			layout[k] = Vector2(w - layout[k].x, layout[k].y)
	return layout


func resolved_layout(view_size: Vector2 = Vector2.ZERO) -> Dictionary:
	var vs := view_size if view_size != Vector2.ZERO else size
	if vs.x < 10.0 or vs.y < 10.0:
		vs = get_viewport_rect().size
	var br := button_radius()
	var sr := stick_radius()
	var result_layout: Dictionary = {}
	if is_instance_valid(game) and game.preferences.access.one_hand:
		# Keep the manual aiming stick available for deposits and target overrides.
		var points := {
			"left_stick": Vector2(124.0, vs.y - 126.0),
			"right_stick": Vector2(vs.x - 124.0, vs.y - 126.0),
			"dash": Vector2(70.0, vs.y - 264.0),
			"interact": Vector2(172.0, vs.y - 264.0),
			"rewind": Vector2(274.0, vs.y - 264.0),
			"berserk": Vector2(274.0, vs.y - 162.0),
			"slot_one": Vector2(258.0, vs.y - 60.0),
			"slot_two": Vector2(360.0, vs.y - 60.0),
			"slot_three": Vector2(376.0, vs.y - 162.0),
			"switch_weapon": Vector2(376.0, vs.y - 264.0),
			"radio": Vector2(468.0, vs.y - 60.0),
			"pause": Vector2(70.0, vs.y - 368.0),
		}
		if not game.controls.auto_attack_enabled():
			# Keep the aiming stick within reach on the chosen side.
			points.left_stick = Vector2(94, vs.y - 116)
			points.right_stick = Vector2(286, vs.y - 116)
			points.berserk = Vector2(174, vs.y - 368)
			points.slot_one = Vector2(428, vs.y - 60)
			points.slot_two = Vector2(428, vs.y - 162)
			points.slot_three = Vector2(530, vs.y - 162)
			points.radio = Vector2(530, vs.y - 60)
		if game.preferences.access.one_hand == 2:
			for key in points:
				points[key].x = vs.x - points[key].x
		result_layout = points
	else:
		var preset := hud_preset()
		result_layout = default_layout_for(0 if preset == 3 else preset, vs, hud_scale())
	if is_instance_valid(game) and (game.preferences.access.one_hand or hud_preset() == 3):
		var offsets: Dictionary = game.preferences.active_offsets()
		for key in offsets:
			if result_layout.has(key) and offsets[key] is Vector2:
				result_layout[key] = offsets[key] * vs
	if vs.x >= 320.0 and vs.y >= 240.0:
		for key: String in result_layout:
			var pad := (sr + 8.0) if key in ["left_stick", "right_stick"] else (br + 8.0)
			var pt: Vector2 = result_layout[key]
			result_layout[key] = Vector2(
				clampf(pt.x, pad, maxf(pad, vs.x - pad)),
				clampf(pt.y, maxf(pad, 92.0 + br * 0.5), maxf(pad, vs.y - pad))
			)
	return result_layout


func left_center() -> Vector2:
	return floating_origin if left_id >= 0 and game.preferences.access.stick_mode == 1 else resolved_layout().left_stick


func right_center() -> Vector2:
	return resolved_layout().right_stick


func buttons() -> Dictionary:
	var layout := resolved_layout()
	if is_instance_valid(game) and game.state == "station":
		return {"dash": layout.dash, "interact": layout.interact, "pause": layout.pause}
	var result := {
		"dash": layout.dash,
		"rewind": layout.rewind,
		"berserk": layout.berserk,
		"interact": layout.interact,
		"pause": layout.pause,
		"slot_one": layout.slot_one,
		"slot_two": layout.slot_two,
		"slot_three": layout.slot_three,
	}
	if layout.has("switch_weapon"):
		result.switch_weapon = layout.switch_weapon
	if is_instance_valid(game) and game.experimental_mode and game.state == "playing":
		result["radio"] = layout.radio
	return result


func release_all() -> void:
	for action: String in fingers.values():
		if action not in ["move", "aim"]:
			Input.action_release(action)
	fingers.clear()
	left_id = -1
	right_id = -1
	left_offset = Vector2.ZERO
	right_offset = Vector2.ZERO
	if is_instance_valid(game):
		game.controls.touch_move = Vector2.ZERO
		game.controls.touch_aim = Vector2.ZERO


func _process(_delta: float) -> void:
	visible = is_instance_valid(game) and game.controls.touch_enabled() and game.state in ["playing", "cleared", "exit", "station"]
	if not visible and not fingers.is_empty():
		release_all()
	queue_redraw()


func update_stick(index: int, point: Vector2) -> void:
	var travel := 64.0 * hud_scale()
	if index == left_id:
		left_offset = (point - left_center()).limit_length(travel)
		game.controls.touch_move = left_offset / travel if left_offset.length() > 10.0 * hud_scale() else Vector2.ZERO
		if game.preferences.access.stick_mode == 2 and game.controls.touch_move != Vector2.ZERO:
			var angle := snappedf(left_offset.angle(), PI / 4.0)
			game.controls.touch_move = Vector2.from_angle(angle)
			left_offset = game.controls.touch_move * travel
	if index == right_id:
		right_offset = (point - right_center()).limit_length(travel)
		game.controls.touch_aim = right_offset / travel if right_offset.length() > 10.0 * hud_scale() else Vector2.ZERO


func _input(event: InputEvent) -> void:
	if not is_instance_valid(game) or not game.controls.touch_enabled() or game.state not in ["playing", "cleared", "exit", "station"]:
		return
	var btns := buttons()
	var hit_r := button_radius() + 6.0
	var stick_hit_r := 105.0 * hud_scale()
	if event is InputEventScreenTouch:
		var point: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		var handled := false
		if event.pressed and not event.canceled:
			var best_action := ""
			var best_dist := hit_r
			for action: String in btns:
				var dist := point.distance_to(btns[action])
				if dist <= best_dist:
					best_dist = dist
					best_action = action
			if not best_action.is_empty():
				fingers[event.index] = best_action
				Input.action_press(best_action)
				get_viewport().set_input_as_handled()
				return
			var move_distance := point.distance_to(left_center())
			var aim_distance := point.distance_to(right_center())
			if left_id < 0 and move_distance < stick_hit_r and (game.state == "station" or right_id >= 0 or move_distance <= aim_distance):
				floating_origin = point
				left_id = event.index
				fingers[event.index] = "move"
				handled = true
			elif game.state != "station" and right_id < 0 and aim_distance < stick_hit_r:
				right_id = event.index
				fingers[event.index] = "aim"
				handled = true
			if handled:
				update_stick(event.index, point)
		elif fingers.has(event.index):
			var action: String = fingers[event.index]
			fingers.erase(event.index)
			handled = true
			if event.index == left_id:
				left_id = -1
				left_offset = Vector2.ZERO
				game.controls.touch_move = Vector2.ZERO
			elif event.index == right_id:
				right_id = -1
				right_offset = Vector2.ZERO
				game.controls.touch_aim = Vector2.ZERO
			elif not fingers.values().has(action):
				Input.action_release(action)
		if handled:
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and fingers.has(event.index):
		update_stick(event.index, get_global_transform_with_canvas().affine_inverse() * event.position)
		get_viewport().set_input_as_handled()


func _draw() -> void:
	if not visible or not is_instance_valid(game) or not is_instance_valid(game.player):
		return
	var op := hud_opacity()
	var sc := hud_scale()
	var sr := stick_radius()
	var br := button_radius()
	var color := Color(0.44, 0.9, 0.82, 0.72 * op)
	var lc := left_center()
	var rc := right_center()
	var active_actions := fingers.values()

	for center: Vector2 in ([lc] if game.state == "station" else [lc, rc]):
		draw_circle(center, sr, Color(0.03, 0.05, 0.09, 0.46 * op))
		draw_arc(center, sr, 0, TAU, 32, color, 3.0)
		draw_arc(center, sr * 0.48, 0, TAU, 24, Color(0.44, 0.9, 0.82, 0.22 * op), 1.5)
	draw_circle(lc + left_offset, 24.0 * sc, Color(0.49, 0.95, 1.0, (0.95 if "move" in active_actions else 0.72) * op))
	if game.preferences.access.stick_mode == 1 and left_id < 0:
		draw_arc(lc, 105.0 * sc, 0, TAU, 40, color, 2)
	elif game.preferences.access.stick_mode == 2:
		for i in 8:
			var axis := Vector2.from_angle(i * PI / 4)
			draw_line(lc + axis * sr * 0.58, lc + axis * sr * 0.9, color, 5)
	if game.state != "station":
		draw_circle(rc + right_offset, 24.0 * sc, Color(0.49, 0.95, 1.0, (0.95 if "aim" in active_actions else 0.72) * op))

	var labels := {"switch_weapon": I18n.t("TROCAR"), "dash": I18n.t("DASH"), "rewind": I18n.t("ECO"), "berserk": I18n.t("FÚRIA"), "interact": I18n.t("ROVER"), "radio": I18n.t("RÁDIO"), "pause": "II", "slot_one": "1", "slot_two": "2", "slot_three": "3"}
	if game.state == "station":
		labels.interact = I18n.t("USAR")
	var btns := buttons()
	var font_sz := clampi(roundi(21.0 * sc), 14, 28)
	for action: String in btns:
		var point: Vector2 = btns[action]
		var pressed_now := action in active_actions
		if action in ["slot_one", "slot_two", "slot_three", "rewind"]:
			var charge := 1.0
			if action == "rewind":
				charge = (1.0 - game.echo_cd / game.ENDLESS_ECHO_COOLDOWN) if game.run_mode == "endless" else (1.0 if game.player.rewind_ready else 0.0)
			var box_sz := 64.0 * sc
			var frame_col := Color(0.75, 1.0, 0.95, op) if pressed_now else Color(0.44, 0.90, 0.77, op)
			SlotFrame.paint(self, Rect2(point - Vector2.ONE * (box_sz * 0.5), Vector2.ONE * box_sz), frame_col, charge)
		else:
			var fill_col := Color(0.14, 0.36, 0.44, 0.78 * op) if pressed_now else Color(0.03, 0.05, 0.10, 0.68 * op)
			var rim_col := Color(0.75, 1.0, 1.0, op) if pressed_now else color
			draw_circle(point, br, fill_col)
			draw_arc(point, br, 0, TAU, 24, rim_col, 3.0 if pressed_now else 2.0)

		var text: String = labels[action]
		if action == "interact" and game.state == "cleared":
			text = I18n.t("IR")
		elif action == "interact" and game.state == "exit":
			text = I18n.t("IR") if game.extraction_vehicle() == "rocket" else I18n.t("ROVER")
		if action == "dash" and is_instance_valid(game.player) and game.player.dash_cd > 0:
			text = "%.1f" % game.player.dash_cd
		elif action == "berserk" and is_instance_valid(game.player):
			text = "%.0fs" % game.player.berserk_time if game.player.berserk_time > 0 else (I18n.t("USADO") if game.berserk_used else I18n.t("FÚRIA"))
		if action in ABILITY_ICONS:
			var isz := 20.0 * sc
			draw_texture_rect(ABILITY_ICONS[action], Rect2(point - Vector2(isz * 0.5, isz * 1.4), Vector2.ONE * isz), false, Color(1, 1, 1, op))
			point.y += 7.0 * sc
			if game.run_mode == "endless":
				var cd: float = game.berserk_cd if action == "berserk" else game.echo_cd
				text = "%ds" % ceili(cd) if cd > 0 else (I18n.t("FÚRIA") if action == "berserk" else I18n.t("ECO"))
				if action == "berserk" and game.player.berserk_time > 0:
					text = I18n.t("ATIVO")
		if action in ["slot_one", "slot_two", "slot_three"]:
			var kind: String = game.deployables.inventory if action == "slot_three" else game.loot.slots[0 if action == "slot_one" else 1]
			if game.loot.ICONS.has(kind):
				var icon_sz := 32.0 * sc
				draw_texture_rect(game.loot.ICONS[kind], Rect2(point - Vector2(icon_sz * 0.5, icon_sz * 0.8), Vector2.ONE * icon_sz), false, Color(1, 1, 1, op))
			point.y += 18.0 * sc
		if action == "rewind" and not game.player.echo_frames.is_empty():
			text = I18n.t("ATIVO")
		var is_slot := action in ["slot_one", "slot_two", "slot_three", "rewind"]
		var max_w := (64.0 * sc * 0.88) if is_slot else (br * 1.68)
		var draw_font_sz := font_sz
		var font_ref: Font = game.font
		while draw_font_sz > 11 and font_ref.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, draw_font_sz).x > max_w:
			draw_font_sz -= 1
		var str_w: float = font_ref.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, draw_font_sz).x
		draw_string(font_ref, point + Vector2(-str_w * 0.5, 6.0 * sc), text, HORIZONTAL_ALIGNMENT_LEFT, -1, draw_font_sz, Color(1, 1, 1, op))
