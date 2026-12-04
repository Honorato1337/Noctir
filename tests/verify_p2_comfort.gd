extends SceneTree

const Settings = preload("res://scripts/core/user_settings.gd")
const TEST_CFG_PATH := "res://tmp/p2-comfort-test.cfg"
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + detail)
	if not ok:
		failures += 1

func run() -> void:
	create_timer(120).timeout.connect(func(): push_error("TIMEOUT"); quit(1))
	DirAccess.make_dir_recursive_absolute("res://tmp")

	# 1. Comfort preferences defaults, atomic persistence & backward compatibility
	var defaults := Settings.new()
	check(is_equal_approx(defaults.shake_intensity, 1.0) and defaults.show_damage_numbers and defaults.aim_assist, "comfort settings default to full shake, damage numbers and aim assist enabled")

	defaults.save_path = TEST_CFG_PATH
	defaults.shake_intensity = 0.35
	defaults.show_damage_numbers = false
	defaults.aim_assist = false
	check(defaults.save_settings() == OK, "comfort settings save atomically")

	var loaded := Settings.new()
	loaded.save_path = TEST_CFG_PATH
	check(loaded.load_settings() == OK and is_equal_approx(loaded.shake_intensity, 0.35) and not loaded.show_damage_numbers and not loaded.aim_assist, "comfort settings reload cleanly")

	# Old save without [comfort] section falls back safely
	var legacy_cfg := ConfigFile.new()
	legacy_cfg.set_value("audio", "volume", 55.0)
	legacy_cfg.save(TEST_CFG_PATH)
	var fallback := Settings.new()
	fallback.save_path = TEST_CFG_PATH
	check(fallback.load_settings() == OK and is_equal_approx(fallback.shake_intensity, 1.0) and fallback.show_damage_numbers and fallback.aim_assist, "legacy configs without [comfort] keep safe defaults")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_CFG_PATH))

	# 2. Boot game for runtime FX, Enemy damage numbers, Aim Assist & Settings UI
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)

	# 2a. Screen shake intensity scaling
	game.start_run()
	game.player.set_physics_process(false)
	var cam: Camera2D = game.get_node("Camera2D")
	game.preferences.shake_intensity = 0.0
	game.fx.shake = 6.0
	game.fx._process(0.016)
	check(cam.offset == Vector2.ZERO, "shake_intensity = 0 zeroes Camera2D offset")
	game.preferences.shake_intensity = 1.0
	game.fx.shake = 6.0
	game.fx._process(0.016)
	check(cam.offset.length() > 0.0, "shake_intensity = 1 produces active camera shake offset")
	game.fx.clear_all()

	# 2b. Show damage numbers toggle + shield status message preservation
	game.clear_container(game.enemies)
	game.clear_container(game.resource_nodes)
	var origin: Vector2 = game.player.global_position
	game.spawn_enemy(false, origin + Vector2(200, 28))
	await process_frame
	var enemy = game.enemies.get_child(0)
	enemy.health = 50.0
	enemy.shield = 2.0

	game.fx.labels.clear()
	game.preferences.show_damage_numbers = false
	enemy.hurt(5.0)
	var has_broken_label := false
	var has_numeric_label := false
	for item in game.fx.labels:
		if item.text == "ESCUDO QUEBRADO":
			has_broken_label = true
		elif item.text.is_valid_float():
			has_numeric_label = true
	check(has_broken_label and not has_numeric_label, "show_damage_numbers = false hides numeric labels while keeping status feedback")

	game.fx.labels.clear()
	game.preferences.show_damage_numbers = true
	enemy.hurt(4.5)
	var numeric_seen := false
	for item in game.fx.labels:
		if item.text == "4.5":
			numeric_seen = true
	check(numeric_seen, "show_damage_numbers = true displays floating numeric damage")

	# 2c. Touch & joypad optional aim assist
	game.controls.last_device = "touch"
	game.controls.touch_aim = Vector2.RIGHT
	game.preferences.aim_assist = true
	var assisted_touch: Vector2 = game.controls.assisted_aim(origin, Vector2.RIGHT)
	check(assisted_touch.y > 0.05 and assisted_touch.is_normalized(), "touch aim assist gently bends aim toward nearby enemy within cone")

	game.preferences.aim_assist = false
	var unassisted_touch: Vector2 = game.controls.assisted_aim(origin, Vector2.RIGHT)
	check(is_equal_approx(unassisted_touch.y, 0.0), "aim_assist = false leaves touch aim exact")

	game.preferences.aim_assist = true
	game.controls.touch_aim = Vector2.ZERO
	game.controls.last_device = "keyboard"
	var keyboard_res: Vector2 = game.controls.assisted_aim(origin, Vector2.RIGHT)
	check(is_equal_approx(keyboard_res.y, 0.0), "aim assist never alters keyboard/mouse aim")

	game.controls.last_device = "joypad"
	var joypad_res: Vector2 = game.controls.assisted_aim(origin, Vector2.RIGHT)
	check(joypad_res.y > 0.05, "joypad aim assist bends toward nearby enemy within cone")

	enemy.global_position = origin + Vector2(200, 140)
	var out_of_cone: Vector2 = game.controls.assisted_aim(origin, Vector2.RIGHT)
	check(is_equal_approx(out_of_cone.y, 0.0), "aim assist ignores targets outside the +/-13 deg cone")

	# 2d. Settings UI comfort controls
	game.show_settings()
	var shake_slider := game.panel.find_child("ShakeSlider", true, false) as HSlider
	var dmg_check := game.panel.find_child("DamageNumbersCheck", true, false) as CheckButton
	var aim_check := game.panel.find_child("AimAssistCheck", true, false) as CheckButton
	var shake_value := game.panel.find_child("ShakeValue", true, false) as Label
	check(is_instance_valid(shake_slider) and is_instance_valid(dmg_check) and is_instance_valid(aim_check) and is_instance_valid(shake_value), "settings menu renders comfort and aim-assist controls")

	shake_slider.value = 40.0
	dmg_check.button_pressed = false
	aim_check.button_pressed = false
	check(is_equal_approx(game.preferences.shake_intensity, 0.4) and shake_value.text == "40%" and not game.preferences.show_damage_numbers and not game.preferences.aim_assist, "settings UI controls update preferences cleanly")

	game.clear_container(game.enemies)
	game.queue_free()
	await process_frame
	print("VERIFY P2 COMFORT RESULT: %d failures" % failures)
	quit(1 if failures else 0)
