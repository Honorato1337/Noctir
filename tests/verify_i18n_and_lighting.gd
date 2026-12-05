extends SceneTree

const I18n := preload("res://scripts/core/i18n.gd")
const Settings := preload("res://scripts/core/user_settings.gd")
const Diary := preload("res://scripts/narrative/traveler_diary.gd")
const BootIntro := preload("res://scripts/ui/boot_intro.gd")
const ArenaLighting := preload("res://scripts/world/arena_lighting.gd")

const TEST_CFG := "res://tmp/i18n-settings-test.cfg"

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + detail)
	if not ok:
		failures += 1

func run() -> void:
	create_timer(60).timeout.connect(func(): push_error("TIMEOUT"); quit(1))

	# 1. Restored original lighting & shaders
	var glow_src := FileAccess.get_file_as_string("res://scripts/world/glow_prop.gdshader")
	var atmo_src := FileAccess.get_file_as_string("res://scripts/world/arena_atmosphere.gdshader")
	var flash_src := FileAccess.get_file_as_string("res://scripts/combat/hit_flash.gdshader")
	check(not glow_src.contains("core_heat") and not atmo_src.contains("wash_strength") and not flash_src.contains("1.18"), "shaders restored cleanly to original versions")
	check(ArenaLighting.PLANET_TINTS[0].is_equal_approx(Color(0.87, 0.84, 0.93, 1.0)), "ArenaLighting keeps original planet tint contrast")

	# 2. Full catalog audit (missing keys + % format placeholder parity)
	var catalog_errors: Array[String] = I18n.validate_catalog()
	for err in catalog_errors:
		print("CATALOG ERROR: ", err)
	check(catalog_errors.is_empty(), "all EN/ES/FR translations have valid strings and identical format placeholders (%d errors)" % catalog_errors.size())

	# 3. Settings language atomic persistence
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tmp"))
	var prefs := Settings.new()
	prefs.save_path = TEST_CFG
	prefs.language = "fr"
	prefs.language_chosen = true
	check(prefs.save_settings() == OK, "user_settings saves language atomically")
	var reloaded := Settings.new()
	reloaded.save_path = TEST_CFG
	check(reloaded.load_settings() == OK and reloaded.language == "fr" and reloaded.language_chosen, "reloaded settings restore language='fr' and language_chosen=true")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_CFG))

	# 4. BootIntro startup flow across EN / ES / FR
	for loc: String in ["en", "es", "fr"]:
		var intro := BootIntro.new()
		root.add_child(intro)
		intro.advance_phase() # -> phase 1 (language selector)
		check(intro.phase == 1 and intro.lang_wrap.visible, "BootIntro enters startup language screen (%s)" % loc)
		intro.select_language(loc)
		check(intro.phase == 2 and intro.warning_wrap.visible and I18n.current() == loc, "BootIntro switches locale to %s and shows warning" % loc)
		check(intro.warning_title.text != "AVISO DE FOTOSSENSIBILIDADE" and not intro.warning_title.text.is_empty(), "Photosensitivity warning title translated cleanly in %s: %s" % [loc, intro.warning_title.text])
		intro.queue_free()
		await process_frame

	# 5. Live scene + dynamic HUD + Diary translations
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	I18n.set_language("en")
	game.show_menu()
	await process_frame
	var start_btn := game.panel.find_child("StartButton", true, false) as Button
	check(start_btn != null and tr(start_btn.text) == "ENTER STATION", "MainMenu translates StartButton to English (%s)" % tr(start_btn.text))

	I18n.set_language("es")
	check(Diary.page_title("diary_01").contains("DIARIO DEL VIAJERO"), "TravelerDiary translates page title in Spanish")

	I18n.set_language("fr")
	game.start_run()
	game.player.set_physics_process(false)
	game.state = "cleared"
	game.player.position = game.portal
	game.get_node("UI/HUD").update_game(game)
	var extract_label := game.get_node("UI/HUD").visual_hud.extract_label as Label
	check("APPUYEZ" in extract_label.text, "ExtractBanner translates prompt in French (%s)" % extract_label.text)

	# 6. Settings language switcher updates comfort labels live
	I18n.set_language("pt")
	game.show_settings()
	await process_frame
	var lang_es := game.panel.find_child("Lang_es", true, false) as Button
	check(lang_es != null, "Settings screen includes Lang_es button")
	if lang_es != null:
		lang_es.pressed.emit()
		await process_frame
		var ct := game.panel.find_child("ComfortTitle", true, false) as Label
		check(I18n.current() == "es" and ct != null and ct.text == "CONFORT VISUAL", "Settings language button switches locale live to Spanish")

	# 7. Restore default locale cleanly
	I18n.set_language("pt")
	game.queue_free()
	await process_frame
	print("VERIFY I18N & LIGHTING RESULT: %d failures" % failures)
	quit(1 if failures else 0)
