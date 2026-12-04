extends SceneTree

const Diary = preload("res://scripts/narrative/traveler_diary.gd")
const Services = preload("res://scripts/station/station_services.gd")
const TEST_PROFILE := "res://tmp/traveler-diary-test.cfg"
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

	# 1. Catalog has 9 ordered slots and zero fabricated story strings
	var ids := Diary.all_ids()
	check(ids.size() == 9 and ids[0] == "diary_01" and ids[8] == "diary_09", "Traveler's Diary defines 9 ordered collectible pages")
	check(Diary.page_body("diary_01") == Diary.DEFAULT_EMPTY_BODY, "unfilled diary pages use neutral placeholder instead of fabricated lore")

	# 2. Boot game, check cutscenes never open, drop & collect diary pages
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.progression.save_path = TEST_PROFILE
	game.progression.lore_documents.clear()

	game.start_run(false, 0, "medium", "campaign", -1, false)
	game.player.set_physics_process(false)
	check(not game.get_node("CutscenePlayer").visible and not paused, "starting campaign keeps CutscenePlayer closed and tree unpaused")

	# Drop 9 unique pages with chance 1.0 and verify no duplicates on 10th roll
	game.loot.drops.clear()
	game.run_rewards.documents.clear()
	var dropped_keys: Array[String] = []
	for i in 9:
		check(game.loot.roll_document(game.player.position, 1.0), "roll_document drops unseen diary page %d" % (i + 1))
		var key: String = str(game.loot.drops.back().key)
		check(Diary.has_page(key) and key not in dropped_keys, "dropped key %s is unique and valid" % key)
		dropped_keys.append(key)
		game.fx.labels.clear()
		check(game.loot.collect(game.loot.drops.size() - 1), "loot.collect picks up diary page %s" % key)
		var saw_diary_label := false
		for lbl in game.fx.labels:
			if "DIÁRIO DO VIAJANTE" in str(lbl.text):
				saw_diary_label = true
		check(saw_diary_label, "collecting diary page spawns floating DIÁRIO DO VIAJANTE feedback")
	check(not game.loot.roll_document(game.player.position, 1.0), "roll_document stops once all 9 diary pages are obtained")
	check(game.run_rewards.documents.size() == 9, "all 9 collected diary pages stage in run_rewards")

	# Keep only diary_01 in saved profile for Archive test
	game.run_rewards.documents.assign(["diary_01"])
	game.smoke_mode = false
	game.run_active = false
	game.run_rewards.finish("victory")
	game.smoke_mode = true
	var reloaded = load("res://scripts/core/progression.gd").new()
	reloaded.save_path = TEST_PROFILE
	check(reloaded.load_profile() == OK and reloaded.lore_documents == ["diary_01"], "collected diary page persists atomically in progression.cfg")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PROFILE))

	# 3. Station Archive -> DIÁRIOS DO VIAJANTE tab
	game.show_station()
	Services.archive(game)
	var diaries_tab: Button = game.panel.find_child("DiariosTab", true, false)
	check(diaries_tab != null and game.panel.find_child("MemoriasTab", true, false) == null, "Station Archive replaces Memórias with Diários do Viajante")
	diaries_tab.pressed.emit()
	var catalog: Control = game.panel.find_child("ArchiveCatalog", true, false)
	var count_buttons := 0
	var collected := 0
	var locked := 0
	for ch in catalog.options.get_children():
		if ch is Button:
			count_buttons += 1
			if "COLETADA" in ch.text:
				collected += 1
			elif "BLOQUEADA" in ch.text:
				locked += 1
	check(count_buttons == 9 and collected == 1 and locked == 8, "Diários do Viajante tab lists all 9 pages with 1 collected and 8 locked")

	game.queue_free()
	await process_frame
	print("TRAVELER DIARY VERIFY RESULT: %d failures" % failures)
	quit(1 if failures else 0)
