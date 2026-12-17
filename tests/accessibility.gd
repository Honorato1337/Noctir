extends SceneTree

const Settings = preload("res://scripts/core/user_settings.gd")
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + detail)
	if not ok: failures += 1

func layout_ready(tag: String) -> void:
	for frame in 5: await process_frame
	if "--preview" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/orbit-" + tag + ".png")

func run() -> void:
	root.size = Vector2i(1152, 720)
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	var prefs = game.preferences
	prefs.save_path = "user://access-test-%d.cfg" % OS.get_process_id()
	var fresh := Settings.new()
	check(fresh.access.contrast == 1 and fresh.access.reduce_flashes == 1 and fresh.access.steady_camera == 1 and fresh.access.auto_attack == 0 and fresh.access.magnet == 1 and fresh.access.particle_level == 1 and fresh.access.text_size == 1 and fresh.access.stick_mode == 1, "Manual fire by default alongside visual and collection assists")
	var legacy := ConfigFile.new()
	legacy.set_value("accessibility", "auto_attack", 1)
	legacy.set_value("accessibility", "untimed_shop", 1)
	legacy.set_value("accessibility", "pace", 2)
	legacy.set_value("accessibility", "text_size", 99)
	legacy.save(prefs.save_path)
	prefs.load_settings()
	check(prefs.access.auto_attack == 0, "Legacy automatic default requires a new opt-in")
	check(is_equal_approx(prefs.text_scale(), 1.25) and not prefs.access.has("untimed_shop") and not prefs.access.has("pace"), "Ignore obsolete timing options and invalid scale")
	game.panel.find_child("AccessibilityButton", true, false).pressed.emit()
	var overlay = game.panel.get_node("Accessibility")
	check(game.state == "accessibility" and overlay.rows.size() == prefs.ACCESS_OPTIONS.size(), "All preferences available before playing")
	for key in overlay.rows:
		while prefs.access[key] != prefs.ACCESS_OPTIONS[key] - 1:
			overlay.rows[key].pressed.emit()
	await layout_ready("options")
	check(prefs.text_scale() == 2 and prefs.save_settings() == OK, "Largest text and preferences saved")
	var loaded := Settings.new()
	loaded.save_path = prefs.save_path
	check(loaded.load_settings() == OK and loaded.access == prefs.access, "All settings survive restart")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(prefs.save_path))
	overlay.find_child("Back", true, false).pressed.emit()
	await layout_ready("main")
	check(game.state == "menu" and game.panel.get_node("Center").visible, "Back restores main menu")
	game.start_run()
	game.player.set_physics_process(false)
	prefs.touch_mode = 1
	prefs.access.auto_attack = 0
	var touch = game.touch_controls
	check(not game.controls.auto_attack_enabled() and touch.left_center().x > touch.size.x / 2 and touch.right_center().x > touch.size.x / 2, "Right hand keeps manual aim and movement together")
	var dummy := Node2D.new()
	game.enemies.add_child(dummy)
	dummy.position = game.player.position + Vector2.RIGHT * 48
	game.player.cooldown = 0
	game.player._physics_process(0.016)
	check(game.player.cooldown <= 0, "Nearby target alone cannot trigger a shot")
	prefs.access.auto_attack = 1
	game.player._physics_process(0.016)
	check(game.player.cooldown > 0 and game.player.aim.x > 0.95, "Automatic attack fires at a nearby target")
	dummy.free()
	prefs.access.auto_attack = 0
	prefs.access.one_hand = 1
	check(touch.left_center().x < touch.size.x / 2, "Left hand layout mirrors movement")
	var editor = preload("res://scripts/ui/touch_hud_editor.gd").open(game)
	await layout_ready("editor")
	var vs: Vector2 = editor.canvas.size
	var old_scale: float = prefs.touch_scale
	var old_preset: int = prefs.touch_preset
	prefs.access.one_hand = 0
	for preset in 3:
		prefs.touch_preset = preset
		for factor in [0.75, 1.0, 1.1, 1.25, 1.35, 1.45]:
			prefs.touch_scale = factor
			editor._load_positions()
			check(editor.conflicts.is_empty(), "Preset %d at %.2f has no conflicting controls %s" % [preset, factor, editor.conflicts])
	for hand in [1, 2]:
		prefs.access.one_hand = hand
		for automatic in [0, 1]:
			prefs.access.auto_attack = automatic
			editor._load_positions()
			check(editor.conflicts.is_empty(), "One-handed layout %d, automatic fire %d, has no overlaps %s" % [hand, automatic, editor.conflicts])
	prefs.access.auto_attack = 0
	prefs.access.one_hand = 1
	prefs.touch_scale = old_scale
	prefs.touch_preset = old_preset
	editor._load_positions()
	check(touch.buttons().pause.x < vs.x / 2, "Pause is within the selected hand's side")
	prefs.touch_preset = 3
	prefs.touch_custom_offsets.dash = Vector2(0.7, 0.6)
	var press := InputEventScreenTouch.new()
	press.pressed = true
	press.position = editor.positions.dash
	editor._on_canvas_input(press)
	var drag := InputEventScreenDrag.new()
	drag.position = editor.positions.rewind
	editor._on_canvas_input(drag)
	check(editor.conflicts.has("dash") and editor.conflicts.has("rewind"), "Editor highlights both overlapping buttons")
	drag.position = vs * Vector2(0.2, 0.4)
	editor._on_canvas_input(drag)
	editor.save_and_close()
	check(touch.buttons().dash.is_equal_approx(drag.position), "Edited one-hand position is used in combat")
	prefs.access.one_hand = 2
	check(touch.buttons().pause.x > vs.x / 2 and touch.buttons().dash.x > vs.x / 2, "Right-hand controls remain independent")
	prefs.access.one_hand = 0
	check(touch.buttons().dash.is_equal_approx(vs * Vector2(0.7, 0.6)), "Two-hand layout preserved")
	prefs.access.one_hand = 1
	check(prefs.save_settings() == OK and loaded.load_settings() == OK and loaded.hand_offsets == prefs.hand_offsets and not loaded.hand_offsets[1].is_empty(), "Custom hand layouts survive restart")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(prefs.save_path))
	touch.left_id = 4
	touch.update_stick(4, touch.left_center() + Vector2(50, 6))
	check(game.controls.touch_move.is_equal_approx(Vector2.RIGHT), "Eight-direction stick snaps")
	prefs.access.stick_mode = 1
	touch.floating_origin = touch.left_center() + Vector2(20, 20)
	touch.update_stick(4, touch.floating_origin)
	check(game.controls.touch_move == Vector2.ZERO, "Floating stick starts neutral")
	touch.update_stick(4, touch.floating_origin + Vector2.UP * 40)
	game.pause_run()
	check(game.controls.touch_move == Vector2.ZERO and touch.left_id == -1, "Pause clears held movement")
	game.panel.find_child("AccessibilityButton", true, false).pressed.emit()
	game.panel.get_node("Accessibility").close()
	await layout_ready("pause")
	check(game.state == "paused" and game.panel.find_child("MenuButton", true, false).get_global_rect().end.y <= game.panel.size.y, "Pause actions fit at 200%")
	game.panel.find_child("ResumeButton", true, false).pressed.emit()
	touch.left_id = 4
	touch.floating_origin = Vector2(120, 500)
	touch.update_stick(4, touch.floating_origin + Vector2.RIGHT * 40)
	game.state = "cleared"
	check(game.controls.touch_move.x > 0, "Keep moving into timed collection")
	game.open_shop()
	check(game.controls.touch_move == Vector2.ZERO, "Shop releases movement")
	await layout_ready("shop")
	var card := game.panel.get_node("Center/Card") as Control
	check(game.panel.get_global_rect().encloses(card.get_global_rect()), "Large-text shop fits the viewport")
	for index in range(1, 4):
		var choice := game.panel.find_child("Choice%d" % index) as Button
		var price := game.panel.find_child("ModuleCost%d" % index) as Label
		check(choice.get_global_rect().encloses(price.get_global_rect()), "Price fits card %d" % index)
		check(choice.find_child("UpgradeIcon").texture != null and choice.find_child("PriceIcon").texture != null, "Upgrade and currency visible on card %d" % index)
	for row in [game.panel.find_child("Supplies"), game.panel.find_child("GroundEquipment")]:
		for button: Button in row.get_children():
			var amount := button.find_child("SupplyPrice") as Label
			check(amount.text.is_valid_int() and button.get_global_rect().encloses(amount.get_global_rect()), "Supply price fits " + button.name)
	game._physics_process(15)
	check(game.shop_left == 5 and game.panel.find_child("ShopTimer", true, false).text == "05s" and Engine.time_scale == 1.0, "Campaign clock counts down at normal speed with assistance")
	game._physics_process(5)
	check(game.state == "travel", "Auto boarding at zero")
	game.queue_free()
	await process_frame
	quit(failures)
