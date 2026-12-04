extends SceneTree

const Catalog = preload("res://scripts/narrative/cutscene_catalog.gd")
const Profile = preload("res://scripts/core/progression.gd")

var failures := 0
var game
var reader
var directory := "user://cutscenes-test-%d" % OS.get_process_id()

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, detail: String) -> void:
	if not ok:
		failures += 1
	print(("PASS: " if ok else "FAIL: ") + detail)

func check_catalog() -> void:
	check(Catalog.all_ids().size() == 9, "catalog has nine cutscenes")
	for index in Catalog.ORDER.size():
		var id := "cs%02d" % (index + 1)
		var entry := Catalog.get_cutscene(id)
		check(Catalog.ORDER[index] == id and entry.order == index + 1 and entry.pages.size() == 2, id + " order and pages")
		check(Catalog.get_by_trigger(entry.trigger) == [entry], id + " unique trigger")
		for n in 2:
			var page: Dictionary = entry.pages[n]
			check(page.side == ["FRENTE", "VERSO"][n] and page.path == "res://assets/cutscenes/%s/p%d.png" % [id, n + 1] and not page.placeholder_text.is_empty(), id + " " + page.side)

func check_profile() -> void:
	var config := ConfigFile.new()
	var profile := Profile.new()
	profile.save_path = directory + "/profile.cfg"
	config.set_value("wallet", "coins", 123)
	config.save(profile.save_path)
	profile.seen_cutscenes.append("cs08")
	check(profile.load_profile() == OK and profile.coins == 123 and profile.seen_cutscenes.is_empty(), "legacy save starts with empty narrative history")
	config.set_value("narrative", "seen_cutscenes", ["cs01", 42, "cs01", "unknown"])
	config.save(profile.save_path)
	check(profile.load_profile() == OK and profile.seen_cutscenes == ["cs01"], "load discards duplicate and invalid IDs")
	# Make the staging path a directory. The original file must survive the failed write.
	DirAccess.make_dir_absolute(profile.save_path + ".tmp")
	check(not profile.mark_cutscene_seen("cs02") and profile.seen_cutscenes == ["cs01"], "disk failure rolls back memory")
	check(profile.load_profile() == OK and profile.coins == 123 and profile.seen_cutscenes == ["cs01"], "disk failure preserves the previous save")
	DirAccess.remove_absolute(profile.save_path + ".tmp")

func key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap_key(code: Key) -> void:
	key(code, true)
	key(code, false)

func joy(button: JoyButton) -> void:
	for down: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		root.push_input(event)

func click(control: Control, touch: bool) -> void:
	var at := root.get_final_transform() * control.get_global_rect().get_center()
	for down: bool in [true, false]:
		if touch:
			var finger := InputEventScreenTouch.new()
			finger.position = at
			finger.pressed = down
			Input.parse_input_event(finger)
		else:
			var mouse := InputEventMouseButton.new()
			mouse.position = at
			mouse.button_index = MOUSE_BUTTON_LEFT
			mouse.pressed = down
			Input.parse_input_event(mouse)
		Input.flush_buffered_events()

func settle_input() -> void:
	await physics_frame
	await physics_frame
	await process_frame

func check_cutscenes_disabled() -> void:
	game.show_station()
	game.open_station_service("launch")
	game.choose_launch_mode("classic")
	game.panel.find_child("MediumButton", true, false).pressed.emit()
	await settle_input()
	check(not paused and not reader.visible and game.state == "playing", "departing into campaign never opens cutscenes or pauses")
	for room in 12:
		game.finish_arena()
		check(not reader.visible and not paused, "arena %d clear never opens cutscenes" % (room + 1))
		game.player.position = game.portal
		game.board_after_clear()
		game.leave_shop()
		check(not reader.visible and not paused, "transfer after arena %d never opens cutscenes" % (room + 1))
		game._physics_process(game.TRAVEL_DURATION)
	game.start_run(false, 0, "medium", "endless")
	check(not reader.visible and not paused, "endless mode never opens cutscenes")
	game.developer_unlocked = true
	game.start_run(true, 0)
	check(not reader.visible and not paused, "practice mode never opens cutscenes")
	game.lock_developer()
	check(not reader.replay(game, "cs01") and not reader.visible, "manual replay is disabled")

func run() -> void:
	DirAccess.make_dir_recursive_absolute(directory)
	check_catalog()
	check_profile()
	game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.smoke_mode = false
	game.preferences.tutorial_offer_seen = true
	game.progression.save_path = directory + "/campaign.cfg"
	game.preferences.save_path = directory + "/preferences.cfg"
	reader = game.get_node("CutscenePlayer")
	await check_cutscenes_disabled()
	game.free()
	check(not paused, "tree remains unpaused on exit")
	for filename in DirAccess.get_files_at(directory):
		DirAccess.remove_absolute(directory + "/" + filename)
	DirAccess.remove_absolute(directory)
	await create_timer(0.3).timeout
	print("CUTSCENES RESULT: %d failures" % failures)
	quit(failures)
