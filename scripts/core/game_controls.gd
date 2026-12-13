extends Node

const I18n = preload("res://scripts/core/i18n.gd")
const DEFAULT_KEYS := {"left": KEY_A, "right": KEY_D, "up": KEY_W, "down": KEY_S, "aim_left": KEY_LEFT, "aim_right": KEY_RIGHT, "aim_up": KEY_UP, "aim_down": KEY_DOWN, "fire": 0, "dash": KEY_SPACE, "rewind": KEY_Q, "interact": KEY_E, "pause": KEY_ESCAPE, "restart": KEY_R, "slot_one": KEY_1, "slot_two": KEY_2, "slot_three": KEY_3, "berserk": KEY_F, "switch_weapon": KEY_TAB, "radio": KEY_V, "inspect": KEY_I}
const LABELS := {"left": "Andar: esquerda", "right": "Andar: direita", "up": "Andar: cima", "down": "Andar: baixo", "aim_left": "Tiro: esquerda", "aim_right": "Tiro: direita", "aim_up": "Tiro: cima", "aim_down": "Tiro: baixo", "fire": "Atirar / mouse", "dash": "Dash", "rewind": "Eco", "interact": "Extrair", "pause": "Pausa", "restart": "Reiniciar", "slot_one": "Item 1", "slot_two": "Item 2", "slot_three": "Equipamento", "berserk": "Berserk", "switch_weapon": "Trocar arma", "radio": "Comunicador experimental", "inspect": "Informações / inspeção"}
const AIM_ASSIST_MAX_ANGLE := deg_to_rad(13.0)
const AIM_ASSIST_RANGE := 560.0
const AIM_ASSIST_STRENGTH := 0.72
var game: Node2D
var last_device := "keyboard"
var _auto_target: Node2D
var _scan_in := 0.0
var touch_move := Vector2.ZERO
var touch_aim := Vector2.ZERO

func touch_enabled() -> bool:
	return game.preferences.touch_mode == 1 or (game.preferences.touch_mode == 0 and (OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()))

func key_for(action: String) -> int:
	if game.preferences.keybinds.has(action): return int(game.preferences.keybinds[action])
	if game.preferences.keyboard_preset == 1:
		var swapped := {"left": KEY_LEFT, "right": KEY_RIGHT, "up": KEY_UP, "down": KEY_DOWN, "aim_left": KEY_A, "aim_right": KEY_D, "aim_up": KEY_W, "aim_down": KEY_S}
		if swapped.has(action): return swapped[action]
	return DEFAULT_KEYS.get(action, 0)

func key_text(action: String) -> String:
	var code := key_for(action)
	return OS.get_keycode_string(code) if code > 0 else I18n.t("MOUSE" if action == "fire" else "SEM TECLA")

func shoot_keys_text() -> String:
	return "%s %s %s %s" % [key_text("aim_up"), key_text("aim_left"), key_text("aim_down"), key_text("aim_right")]

func configure() -> void:
	for action: String in DEFAULT_KEYS:
		if not InputMap.has_action(action): InputMap.add_action(action, 0.22)
		InputMap.action_set_deadzone(action, 0.22)
		InputMap.action_erase_events(action)
		var code := key_for(action)
		if code > 0:
			var key := InputEventKey.new()
			key.physical_keycode = code
			InputMap.action_add_event(action, key)
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("fire", mouse)
	var buttons := {"dash": JOY_BUTTON_A, "rewind": JOY_BUTTON_LEFT_SHOULDER, "interact": JOY_BUTTON_X, "pause": JOY_BUTTON_START, "slot_one": JOY_BUTTON_Y, "slot_two": JOY_BUTTON_B, "slot_three": JOY_BUTTON_RIGHT_SHOULDER, "switch_weapon": JOY_BUTTON_RIGHT_STICK, "radio": JOY_BUTTON_BACK, "inspect": JOY_BUTTON_DPAD_UP}
	for action: String in buttons:
		var button := InputEventJoypadButton.new()
		button.device = -1
		button.button_index = buttons[action]
		InputMap.action_add_event(action, button)
	for spec: Array in [["left", JOY_AXIS_LEFT_X, -1.0], ["right", JOY_AXIS_LEFT_X, 1.0], ["up", JOY_AXIS_LEFT_Y, -1.0], ["down", JOY_AXIS_LEFT_Y, 1.0], ["aim_left", JOY_AXIS_RIGHT_X, -1.0], ["aim_right", JOY_AXIS_RIGHT_X, 1.0], ["aim_up", JOY_AXIS_RIGHT_Y, -1.0], ["aim_down", JOY_AXIS_RIGHT_Y, 1.0], ["fire", JOY_AXIS_TRIGGER_RIGHT, 1.0], ["berserk", JOY_AXIS_TRIGGER_LEFT, 1.0]]:
		var axis := InputEventJoypadMotion.new()
		axis.device = -1
		axis.axis = spec[1]
		axis.axis_value = spec[2]
		InputMap.action_add_event(spec[0], axis)

	# Explicit menu mappings also work when the editor project has no input presets.
	var ui_buttons := {"ui_accept": JOY_BUTTON_A, "ui_cancel": JOY_BUTTON_B, "ui_up": JOY_BUTTON_DPAD_UP, "ui_down": JOY_BUTTON_DPAD_DOWN, "ui_left": JOY_BUTTON_DPAD_LEFT, "ui_right": JOY_BUTTON_DPAD_RIGHT, "ui_focus_next": JOY_BUTTON_RIGHT_SHOULDER, "ui_focus_prev": JOY_BUTTON_LEFT_SHOULDER}
	for action: String in ui_buttons:
		for existing: InputEvent in InputMap.action_get_events(action):
			if existing is InputEventJoypadButton or existing is InputEventJoypadMotion:
				InputMap.action_erase_event(action, existing)
		var button := InputEventJoypadButton.new()
		button.device = -1
		button.button_index = ui_buttons[action]
		InputMap.action_add_event(action, button)
	for spec: Array in [["ui_left", JOY_AXIS_LEFT_X, -1.0], ["ui_right", JOY_AXIS_LEFT_X, 1.0], ["ui_up", JOY_AXIS_LEFT_Y, -1.0], ["ui_down", JOY_AXIS_LEFT_Y, 1.0]]:
		var axis := InputEventJoypadMotion.new()
		axis.device = -1
		axis.axis = spec[1]
		axis.axis_value = spec[2]
		InputMap.action_add_event(spec[0], axis)

func rebind(action: String, code: int) -> void:
	var old := key_for(action)
	for other: String in DEFAULT_KEYS:
		if other != action and key_for(other) == code:
			game.preferences.keybinds[other] = old
	game.preferences.keybinds[action] = code
	configure()

func movement() -> Vector2:
	return touch_move if touch_move.length_squared() > 0 else Input.get_vector("left", "right", "up", "down")

func aiming() -> Vector2:
	return touch_aim if touch_aim.length_squared() > 0 else Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")

func assisted_aim(origin: Vector2, raw_dir: Vector2) -> Vector2:
	if raw_dir == Vector2.ZERO:
		return Vector2.ZERO
	var dir := raw_dir.normalized()
	if not is_instance_valid(game) or game.state != "playing":
		return dir
	if is_instance_valid(game.preferences) and not game.preferences.aim_assist:
		return dir
	if touch_aim.length_squared() <= 0.0 and last_device != "joypad":
		return dir
	var best_score := INF
	var best_dir := dir
	var found := false
	for item in game.damage_targets():
		var target := item as Node2D
		if not is_instance_valid(target) or target.is_queued_for_deletion():
			continue
		var delta: Vector2 = target.global_position - origin
		var dist := delta.length()
		if dist < 12.0 or dist > AIM_ASSIST_RANGE:
			continue
		var to_target := delta / dist
		var angle := absf(dir.angle_to(to_target))
		if angle > AIM_ASSIST_MAX_ANGLE:
			continue
		var is_enemy: bool = target.get_parent() == game.enemies
		var score := angle + (dist / AIM_ASSIST_RANGE) * 0.06 - (0.04 if is_enemy else 0.0)
		if score < best_score:
			best_score = score
			best_dir = to_target
			found = true
	return dir.lerp(best_dir, AIM_ASSIST_STRENGTH).normalized() if found else dir

func auto_attack_enabled() -> bool:
	return game.preferences.access.auto_attack == 1 or (touch_enabled() and game.preferences.access.one_hand != 0)

func auto_target(origin: Vector2, reach: float, delta: float) -> Node2D:
	# Limit line-of-sight searches to ten per second even in dense waves.
	_scan_in -= delta
	if _scan_in <= 0.0 or (is_instance_valid(_auto_target) and _auto_target.is_queued_for_deletion()):
		_scan_in = 0.1
		_auto_target = game.deployables.visible_target(origin, reach)
	if not is_instance_valid(_auto_target) or not _auto_target.is_inside_tree():
		return null
	if origin.distance_squared_to(_auto_target.position) > reach * reach:
		return null
	return _auto_target

func wants_fire() -> bool:
	return Input.is_action_pressed("fire") and (not touch_enabled() or last_device == "joypad")

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.25): last_device = "joypad"
	elif event is InputEventScreenTouch or event is InputEventScreenDrag: last_device = "touch"
	elif event is InputEventKey or (event is InputEventMouseMotion and not touch_enabled()): last_device = "keyboard"

func hint(action: String) -> String:
	if last_device == "joypad":
		return I18n.t({"dash": "A", "rewind": "LB", "berserk": "LT", "interact": "X", "pause": "START", "slot_one": "Y", "slot_two": "B", "slot_three": "RB", "switch_weapon": "R3", "radio": "SELECT", "inspect": "D-PAD CIMA"}.get(action, "RT"))
	return key_text(action)

func tutorial() -> String:
	if last_device == "joypad":
		return {
			"en": "LEFT STICK: MOVE / RIGHT: AIM & FIRE / A: DASH\nLB: ECHO / LT: BERSERK / Y,B: ITEMS / RB: GEAR / X: EXTRACT / START: PAUSE",
			"es": "STICK IZQ.: MOVER / DER.: APUNTAR Y DISPARAR / A: DASH\nLB: ECO / LT: BERSERK / Y,B: OBJETOS / RB: EQUIPO / X: EXTRAER / START: PAUSA",
		}.get(I18n.current(), "ANALÓGICO ESQ: ANDAR / DIREITO: MIRAR E ATIRAR / A: DASH\nLB: ECO / LT: BERSERK / Y,B: ITENS / RB: EQUIPAMENTO / X: EXTRAIR / START: PAUSA")
	var tpl: String = {
		"en": "[%s %s %s %s] MOVE / %s OR [%s] TO SHOOT / [%s] DASH\n[%s] ECHO / [%s] BERSERK / [%s,%s] ITEMS / [%s] GEAR / [%s] EXTRACT / [%s] PAUSE",
		"es": "[%s %s %s %s] MOVER / %s O [%s] DISPARAR / [%s] DASH\n[%s] ECO / [%s] BERSERK / [%s,%s] OBJETOS / [%s] EQUIPO / [%s] EXTRAER / [%s] PAUSA",
	}.get(I18n.current(), "[%s %s %s %s] ANDAR / %s OU [%s] ATIRAR / [%s] DASH\n[%s] ECO / [%s] BERSERK / [%s,%s] ITENS / [%s] EQUIPAMENTO / [%s] EXTRAIR / [%s] PAUSA")
	var pointer_lbl: String = key_text("fire")
	return tpl % [key_text("up"), key_text("left"), key_text("down"), key_text("right"), pointer_lbl, shoot_keys_text(), hint("dash"), hint("rewind"), hint("berserk"), hint("slot_one"), hint("slot_two"), hint("slot_three"), hint("interact"), hint("pause")]