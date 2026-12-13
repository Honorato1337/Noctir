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

	# 1. Catalogo com 10 páginas (folha amarelada) + 20 documentos (pergaminho) e textos carregados
	var diary_ids := Diary.all_ids()
	var doc_ids := Diary.all_document_ids()
	var all_ids := Diary.all_collectible_ids()
	check(diary_ids.size() == 10 and diary_ids[0] == "diary_01" and diary_ids[9] == "diary_10", "Traveler's Diary defines 10 ordered collectible pages")
	check(doc_ids.size() == 20 and doc_ids[0] == "doc_01" and doc_ids[19] == "doc_20", "Uranus and Mercury documents define 20 ordered collectibles")
	check(all_ids.size() == 30, "Combined lore pool contains 30 collectibles")
	check("Dia 40" in Diary.page_body("diary_01") and Diary.page_body("diary_01") != Diary.DEFAULT_EMPTY_BODY, "diary_01 loads the Dia 40 entry")
	check("Contaminados" in Diary.entry_body("doc_01") and "seringais" in Diary.entry_body("doc_15"), "Documents load the Uranus texts")

	check("Saturno" in Diary.page_body("diary_01") and "segundo planeta" in Diary.page_body("diary_10"),
		"diary preserves the submitted first and tenth pages")
	check("fazenda de energia solar" in Diary.entry_body("doc_20") and Diary.entry_category("doc_16") == "Relatos de Mercúrio",
		"Mercury scrolls load the submitted texts and categories")
	for id in all_ids:
		var body := Diary.entry_body(id)
		check(body != Diary.DEFAULT_EMPTY_BODY and "Jackie" not in body and "(Ana)" not in body and "anotação pessoal" not in body,
			"collectible %s has narrative text without author notes" % id)

	var diary_img := Diary.DIARY_ICON.get_image()
	var scroll_img := Diary.DOCUMENT_ICON.get_image()
	check(diary_img != null and diary_img.get_size() == Vector2i(32, 32) and diary_img.get_pixel(0, 0).a == 0.0, "diary_page_32x32.png loads as clean 32x32 pixel sprite")
	check(scroll_img != null and scroll_img.get_size() == Vector2i(32, 32) and scroll_img.get_pixel(0, 0).a == 0.0, "document_scroll_32x32.png loads as clean 32x32 pixel sprite")
	check(diary_img.save_png_to_buffer() != scroll_img.save_png_to_buffer(), "diary page and document scroll sprites are visually distinct")

	# 2. Boot game, drop & collect all 30 collectibles without duplicates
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

	game.loot.drops.clear()
	game.run_rewards.documents.clear()
	var dropped_keys: Array[String] = []
	for i in 30:
		check(game.loot.roll_document(game.player.position, 1.0), "roll_document drops unseen lore collectible %d" % (i + 1))
		var key: String = str(game.loot.drops.back().key)
		check(Diary.has_entry(key) and key not in dropped_keys, "dropped key %s is unique and valid" % key)
		dropped_keys.append(key)
		game.fx.labels.clear()
		check(game.loot.collect(game.loot.drops.size() - 1), "loot.collect picks up lore collectible %s" % key)
		var saw_feedback := false
		for lbl in game.fx.labels:
			var txt := str(lbl.text)
			if txt == "+1" or "DIÁRIO DO VIAJANTE" in txt or "DOCUMENTO" in txt:
				saw_feedback = true
		check(saw_feedback, "collecting lore collectible spawns floating feedback")
	check(not game.loot.roll_document(game.player.position, 1.0), "roll_document stops once all 30 lore items are obtained")
	check(game.run_rewards.documents.size() == 30, "all 30 collected items stage in run_rewards")

	# Keep diary_01 + doc_01 in saved profile for Archive test
	game.run_rewards.documents.assign(["diary_01", "diary_10", "doc_01", "doc_20"])
	game.smoke_mode = false
	game.run_active = false
	game.run_rewards.finish("victory")
	game.smoke_mode = true
	var reloaded = load("res://scripts/core/progression.gd").new()
	reloaded.save_path = TEST_PROFILE
	check(reloaded.load_profile() == OK and reloaded.lore_documents == ["diary_01", "diary_10", "doc_01", "doc_20"], "collected diary and document persist atomically in progression.cfg")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PROFILE))

	# 3. Station Archive -> DIÁRIOS DO VIAJANTE and DOCUMENTOS tabs
	game.show_station()
	Services.archive(game)
	var diaries_tab: Button = game.panel.find_child("DiariosTab", true, false)
	var docs_tab: Button = game.panel.find_child("DocumentosTab", true, false)
	check(diaries_tab != null and docs_tab != null and game.panel.find_child("MemoriasTab", true, false) == null, "Station Archive exposes DiariosTab and DocumentosTab")

	diaries_tab.pressed.emit()
	var catalog: Control = game.panel.find_child("ArchiveCatalog", true, false)
	var d_count := 0
	var d_unlocked := 0
	var d_locked := 0
	for ch in catalog.options.get_children():
		if ch is Button:
			d_count += 1
			if "COLETADA" in ch.text:
				d_unlocked += 1
			elif "BLOQUEADA" in ch.text:
				d_locked += 1
	check(d_count == 10 and d_unlocked == 2 and d_locked == 8, "Diários tab lists 10 pages (2 collected, 8 locked)")

	docs_tab.pressed.emit()
	var doc_count := 0
	var doc_unlocked := 0
	var doc_locked := 0
	for ch in catalog.options.get_children():
		if ch is Button:
			doc_count += 1
			if "COLETADO" in ch.text:
				doc_unlocked += 1
			elif "BLOQUEADO" in ch.text:
				doc_locked += 1
	check(doc_count == 20 and doc_unlocked == 2 and doc_locked == 18, "Documentos tab lists 20 scrolls (2 collected, 18 locked)")

	# 4. Boosted narrative drop rates and guaranteed superboss lore drop
	check(game.loot.LORE_DROP_MOB >= 0.12 and game.loot.LORE_DROP_BOSS >= 0.80 and game.loot.LORE_DROP_DUNGEON >= 0.50, "Boosted lore drop rates apply across mobs, bosses, and dungeons")
	game.start_run(false, 0, "medium", "campaign", -1, false)
	game.player.set_physics_process(false)
	game.progression.lore_documents.assign(["diary_01"])
	game.run_rewards.documents.clear()
	game.loot.drops.clear()
	game.loot.enemy_died(game.player.position, true, true)
	var superboss_doc_dropped: bool = game.loot.drops.any(func(d: Dictionary) -> bool: return str(d.get("type", "")) == "document")
	check(superboss_doc_dropped, "Superboss guarantees an unseen narrative drop while pool has remaining items")

	game.queue_free()
	await process_frame
	print("TRAVELER DIARY VERIFY RESULT: %d failures" % failures)
	quit(1 if failures else 0)
