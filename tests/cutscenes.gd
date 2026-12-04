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

func check_prologue() -> void:
	game.show_station()
	game.open_station_service("launch")
	game.choose_launch_mode("classic")
	game.panel.find_child("MediumButton", true, false).pressed.emit()
	check(paused and reader.current_id == "cs01", "first departure opens cs01")
	var clock: float = game.time_left
	var pending: int = game.pending
	await settle_input()
	check(game.time_left == clock and game.pending == pending and not game.player.can_process(), "combat, player and arena clock are frozen")
	var front: Dictionary = Catalog.get_cutscene("cs01").pages[0].duplicate()
	front.path = "res://missing-cutscene-test.png"
	reader.show_page_content(front, "uranus")
	check(reader.get_node("%Storyboard").is_visible_in_tree() and reader.get_node("%Body").text == front.placeholder_text and reader.get_node("%Badge").text == "PÁGINA 1/2 — FRENTE", "absent page displays catalog storyboard and badge")
	var body_font_path: String = reader.get_node("%Body").get_theme_font("font").resource_path
	check(reader.get_node("%Title").get_theme_font("font").resource_path.ends_with("After Burner Neue.ttf") and (body_font_path.ends_with("W95F.otf") or body_font_path.ends_with("interface_readable.tres")), "title and body inherit the prescribed fonts")
	front.path = "res://assets/optimized/rocket.png"
	reader.show_page_content(front, "uranus")
	check(reader.get_node("%Art").texture.resource_path == front.path and not reader.get_node("%Storyboard").visible and reader.get_node("Backdrop").texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "available PNG replaces just its own page with nearest filtering")
	tap_key(KEY_E)
	check(reader.page_index == 1 and reader.get_node("%Badge").text == "PÁGINA 2/2 — VERSO", "E turns to verso")
	joy(JOY_BUTTON_DPAD_LEFT)
	check(reader.page_index == 0, "D-pad returns to front")
	click(reader.get_node("%Next"), false)
	check(reader.page_index == 1, "mouse button advances")
	click(reader.get_node("%Back"), true)
	check(reader.page_index == 0, "touch button returns to front")
	tap_key(KEY_SPACE)
	tap_key(KEY_ENTER)
	check(paused and reader.current_id == "cs02" and game.progression.seen_cutscenes == ["cs01"], "cs02 starts without unpausing and cs01 is saved")
	key(KEY_SPACE, true)
	await create_timer(0.8).timeout
	key(KEY_SPACE, false)
	await settle_input()
	check(not paused and not reader.visible and game.state == "playing" and game.time_left < clock, "holding skips cs02 and combat resumes")

func check_routes() -> void:
	for index in game.Planets.DATA.size():
		var planet: String = game.Planets.DATA[index].name
		var first_room: int = index * game.ARENAS_PER_PLANET
		game.start_run(false, first_room, "medium", "campaign", index)
		if planet == "NEXO":
			check(reader.current_id == "cs09", "embarking for Nexo opens cs09")
			tap_key(KEY_ESCAPE)
			await settle_input()
			check(game.state == "playing", "Esc skips without opening the pause menu")
			continue
		check(not reader.visible, "seen prologue stays closed on departure for " + planet)
		game.finish_arena()
		check(not reader.visible, "first arena has no midpoint")
		game.room = first_room + 1
		game.start_room()
		game.finish_arena()
		var mid: String = {"MARTE": "cs03", "JÚPITER": "cs05", "NETUNO": "cs07"}[planet]
		check(reader.current_id == mid and paused, "second arena cleared opens " + mid)
		await settle_input()
		check(game.collection_left == game.COLLECTION_DURATION, "collection deadline is frozen")
		joy(JOY_BUTTON_B)
		await settle_input()
		game.room = first_room + game.ARENAS_PER_PLANET - 1
		game.start_room()
		game.finish_arena()
		if planet == "NETUNO":
			check(reader.current_id == "cs08", "Neptune victory opens cs08 before extraction")
			click(reader.get_node("%Skip"), false)
			await settle_input()
		game.player.position = game.portal
		game.board_after_clear()
		game.leave_shop()
		if planet != "NETUNO":
			check(reader.current_id == ("cs04" if planet == "MARTE" else "cs06"), planet + " extraction opens transition")
			await settle_input()
			check(game.travel_clock == 0, "transfer waits for the comic")
			reader.finish_cutscene()
			await settle_input()

func read_pending_cutscenes(order: Array[String]) -> void:
	while not reader.current_id.is_empty():
		order.append(reader.current_id)
		reader.finish_cutscene()
	if reader.visible:
		await settle_input()

func check_full_campaign() -> void:
	game.settle_run()
	game.progression.save_profile()
	var saved_campaign: Profile = game.progression
	game.progression = Profile.new()
	game.progression.save_path = directory + "/full-campaign.cfg"
	var order: Array[String] = []
	game.start_run()
	await read_pending_cutscenes(order)
	for room in 12:
		game.finish_arena()
		await read_pending_cutscenes(order)
		game.player.position = game.portal
		game.board_after_clear()
		game.leave_shop()
		await read_pending_cutscenes(order)
		game._physics_process(game.TRAVEL_DURATION)
		check(game.room == room + 1 and game.state == "playing", "campaign arrives at arena %d" % (room + 2))
	check(game.planet().name == "NEXO" and order == Catalog.ORDER, "continuous campaign plays cs01 through cs09 in order")
	game.settle_run()
	game.progression = saved_campaign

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
	await check_prologue()
	await check_routes()
	await check_full_campaign()
	game.progression = Profile.new()
	game.progression.save_path = directory + "/campaign.cfg"
	check(game.progression.load_profile() == OK and game.progression.seen_cutscenes == Catalog.ORDER, "all nine cutscenes are saved in narrative order")
	game.start_run(false, 12)
	check(not reader.visible and not paused, "reload suppresses both prologue and Nexo replay")
	game.progression.seen_cutscenes.erase("cs09")
	game.start_run(false, 11)
	game.finish_arena()
	game.player.position = game.portal
	game.board_after_clear()
	game.leave_shop()
	check(game.state == "travel" and reader.current_id == "cs09", "full campaign opens cs09 on boarding for Nexo")
	joy(JOY_BUTTON_B)
	await settle_input()
	game.progression.seen_cutscenes.assign(["cs01"])
	game.start_run(false, 0, "medium", "endless")
	check(not reader.visible, "endless mode does not consume campaign cutscenes")
	game.developer_unlocked = true
	game.start_run(true, 0)
	check(not reader.visible, "practice does not consume campaign cutscenes")
	game.lock_developer()
	game.start_run()
	check(reader.current_id == "cs02", "an interrupted prologue resumes with its unseen link")
	game.free()
	check(not paused, "removing an open reader restores the tree")
	for filename in DirAccess.get_files_at(directory):
		DirAccess.remove_absolute(directory + "/" + filename)
	DirAccess.remove_absolute(directory)
	# Let the audio server release the last station / planet playbacks.
	await create_timer(0.3).timeout
	print("CUTSCENES RESULT: %d failures" % failures)
	quit(failures)
