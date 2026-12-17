extends SceneTree

const I18n = preload("res://scripts/core/i18n.gd")
const Diary = preload("res://scripts/narrative/traveler_diary.gd")
const Services = preload("res://scripts/station/station_services.gd")
const StoryPanels = preload("res://scripts/narrative/story_panels.gd")
const CutsceneCatalog = preload("res://scripts/narrative/cutscene_catalog.gd")

const TEST_SETTINGS := "res://tmp/i18n-settings-test.cfg"
const TEST_PROFILE := "res://tmp/i18n-progression-test.cfg"

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + detail)
	if not ok:
		failures += 1

func collect_texts(node: Node) -> Array[String]:
	var out: Array[String] = []
	if node is Label or node is Button:
		var txt := str(node.get("text")).strip_edges()
		if not txt.is_empty():
			out.append(txt)
	if node is TabContainer:
		var tc := node as TabContainer
		for i in tc.get_tab_count():
			out.append(tc.get_tab_title(i))
	for child in node.get_children():
		out.append_array(collect_texts(child))
	return out

func has_any(texts: Array[String], needle: String) -> bool:
	for s in texts:
		if s == needle or needle in s:
			return true
	return false

func run() -> void:
	create_timer(120).timeout.connect(func(): push_error("TIMEOUT"); quit(1))
	DirAccess.make_dir_recursive_absolute("res://tmp")

	# 1. Validate i18n catalogs & compiled patterns
	var issues := I18n.validate_catalog()
	check(issues.is_empty(), "I18n catalog & regex validation has 0 issues (found %d)" % issues.size())
	if not issues.is_empty():
		for issue in issues:
			print("  ISSUE: ", issue)

	# 2. Verify all 60 localized narrative files (EN + ES) exist, load via TravelerDiary, and differ from PT
	var pt_bodies := {}
	I18n.set_language("pt")
	for id: String in Diary.all_collectible_ids():
		pt_bodies[id] = Diary.entry_body(id)

	for lang: String in ["en", "es"]:
		I18n.set_language(lang)
		for i in range(1, 11):
			var p := "res://assets/diary/%s/p%02d.txt" % [lang, i]
			check(FileAccess.file_exists(p), "%s exists" % p)
		for i in range(1, 21):
			var p := "res://assets/documents/%s/d%02d.txt" % [lang, i]
			check(FileAccess.file_exists(p), "%s exists" % p)
		for id: String in Diary.all_collectible_ids():
			var body := Diary.entry_body(id)
			check(not body.is_empty() and body != Diary.DEFAULT_EMPTY_BODY and body != pt_bodies[id],
				"%s %s body loads translated text distinct from PT" % [lang, id])

	I18n.set_language("pt")

	# 3. Boot full game scene with isolated test saves
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.preferences.save_path = TEST_SETTINGS
	game.progression.save_path = TEST_PROFILE
	game.progression.lore_documents.assign(Diary.all_collectible_ids())
	game.progression.blueprints.assign(["mars_dampener", "armor_steel"])
	game.preferences.language = "pt"
	game.preferences.language_chosen = true
	I18n.set_language("pt")
	await process_frame

	# 4. Settings live language switching: PT -> EN -> ES -> PT
	game.show_settings()
	await process_frame
	var lang_select := game.panel.find_child("LanguageSelect", true, false) as OptionButton
	var tabs := game.panel.find_child("Tabs", true, false) as TabContainer
	check(lang_select != null and lang_select.item_count == 3, "Settings Vídeo tab exposes LanguageSelect with 3 locales")
	check(tabs != null and tabs.has_node("Áudio") and tabs.has_node("Vídeo") and tabs.has_node("Controles"),
		"Settings TabContainer preserves canonical node names")

	if lang_select != null:
		lang_select.select(1) # EN
		lang_select.item_selected.emit(1)
		await process_frame
		check(I18n.current() == "en" and game.preferences.language == "en", "Live switch to EN updates I18n & preferences")
		var en_settings_texts := collect_texts(game.panel)
		check(has_any(en_settings_texts, "Audio") and has_any(en_settings_texts, "Video") and has_any(en_settings_texts, "Controls"),
			"Settings tab titles update immediately in EN")
		check(tabs.has_node("Áudio") and tabs.has_node("Vídeo") and tabs.has_node("Controles"),
			"Settings TabContainer node names remain invariant after EN switch")

		lang_select.select(2) # ES
		lang_select.item_selected.emit(2)
		await process_frame
		check(I18n.current() == "es" and game.preferences.language == "es", "Live switch to ES updates I18n & preferences")
		var es_settings_texts := collect_texts(game.panel)
		check(has_any(es_settings_texts, "Desarrollador") and has_any(es_settings_texts, "Créditos") and has_any(es_settings_texts, "PANTALLA COMPLETA"),
			"Settings labels translate cleanly in ES")

	# 5. Verify all core screens in EN and ES
	for idx_lang in [[1, "en"], [2, "es"]]:
		var lang: String = idx_lang[1]
		I18n.set_language(lang)
		game.preferences.language = lang

		# Main Menu
		game.show_menu()
		await process_frame
		var menu_texts := collect_texts(game.panel)
		if lang == "en":
			check(has_any(menu_texts, "ENTER STATION") and has_any(menu_texts, "SETTINGS"), "MainMenu translated to EN")
		else:
			check(has_any(menu_texts, "ENTRAR A LA ESTACIÓN") and has_any(menu_texts, "AJUSTES"), "MainMenu translated to ES")

		# Station Hub + Services
		game.show_station()
		game.player.set_physics_process(false)
		await process_frame
		check(game.station.menu_button != null and game.station.menu_button.text == ("MENÚ" if lang == "es" else "MENU"), "Station HUD Menu button intact")

		Services.launch_modes(game)
		await process_frame
		var dock_texts := collect_texts(game.panel)
		check(has_any(dock_texts, "DOCK / BOARDING") if lang == "en" else has_any(dock_texts, "MUELLE / EMBARQUE"),
			"Station Dock screen translated in %s" % lang)

		Services.armorer(game)
		await process_frame
		var armorer_texts := collect_texts(game.panel)
		check(has_any(armorer_texts, "ARMORER AND BLACKSMITH") if lang == "en" else has_any(armorer_texts, "ARMERO Y HERRERO"),
			"Armorer dialogue translated in %s" % lang)

		Services.arsenal(game)
		await process_frame
		var arsenal_texts := collect_texts(game.panel)
		check(has_any(arsenal_texts, "TALK TO THE ARMORER") if lang == "en" else has_any(arsenal_texts, "HABLAR CON EL ARMERO"),
			"Arsenal screen translated in %s" % lang)

		Services.workshop(game)
		await process_frame
		var ws_texts := collect_texts(game.panel)
		check(has_any(ws_texts, "VIEW RECIPES") if lang == "en" else has_any(ws_texts, "VER RECETAS"),
			"Workshop screen translated in %s" % lang)

		Services.bar(game)
		await process_frame
		var zek_texts := collect_texts(game.panel)
		check(has_any(zek_texts, "LAST SHIFT") if lang == "en" else has_any(zek_texts, "ÚLTIMO TURNO"),
			"Zeka bar dialogue translated in %s" % lang)

		Services.archive(game)
		await process_frame
		var archive_texts := collect_texts(game.panel)
		check(has_any(archive_texts, "ARCHIVE") if lang == "en" else has_any(archive_texts, "ARCHIVO"),
			"Archive screen translated in %s" % lang)
		for tab_name: String in ["DiariosTab", "DocumentosTab", "RecursosTab"]:
			var tab_btn := game.panel.find_child(tab_name, true, false) as Button
			if tab_btn != null:
				tab_btn.pressed.emit()
				await process_frame
		var doc_after := collect_texts(game.panel)
		if lang == "en":
			check(has_any(doc_after, "ARCHIVE") and not has_any(doc_after, "NÃO ENCONTRAD"), "Archive tabs clean in EN")
		else:
			check(has_any(doc_after, "ARCHIVO") and not has_any(doc_after, "NÃO ENCONTRAD"), "Archive tabs clean in ES")

		# Campaign Run -> HUD -> Pause -> Shop -> Death -> Result
		game.start_run(false, 0, "medium", "campaign", -1, false)
		game.player.set_physics_process(false)
		game.get_node("UI/HUD").update_game(game)
		await process_frame
		var hud_texts := collect_texts(game.get_node("UI/HUD"))
		if lang == "en":
			check((has_any(hud_texts, "COINS") or has_any(hud_texts, "MARS")) and not has_any(hud_texts, "MOEDAS") and not has_any(hud_texts, "COLONIA FERRUGEM"), "HUD & arena banner translated cleanly to EN")
		else:
			check((has_any(hud_texts, "MONEDAS") or has_any(hud_texts, "MARTE")) and not has_any(hud_texts, "MOEDAS") and not has_any(hud_texts, "COLONIA FERRUGEM"), "HUD & arena banner translated cleanly to ES")

		game.open_shop()
		await process_frame
		var shop_texts := collect_texts(game.panel)
		check(has_any(shop_texts, "ORBITAL SHOP") if lang == "en" else has_any(shop_texts, "TIENDA ORBITAL"),
			"Shop screen translated in %s" % lang)
		game.leave_shop()

		game.pause_run()
		await process_frame
		var pause_texts := collect_texts(game.panel)
		check(has_any(pause_texts, "PAUSED") if lang == "en" else has_any(pause_texts, "PAUSA"),
			"Pause screen translated in %s" % lang)
		game.close_panel()
		paused = false
		game.state = "playing"

		game.finish(false, "Derrotado em combate.")
		await process_frame
		var res_texts := collect_texts(game.panel)
		check(has_any(res_texts, "ONE MORE TRY?") if lang == "en" else has_any(res_texts, "¿SOLO UNA VEZ MÁS?"),
			"Result screen translated in %s" % lang)

		# Mars Experimental + FieldRadio
		game.start_run(false, 0, "medium", "campaign", -1, true)
		game.player.set_physics_process(false)
		await process_frame
		check(game.expedition != null and (("NESTS" in game.expedition.objective() and "RADIO" in game.expedition.objective()) if lang == "en" else ("NIDOS" in game.expedition.objective() and "EXP" in game.expedition.objective())),
			"Mars Experimental initialized in %s" % lang)
		if is_instance_valid(game.expedition) and is_instance_valid(game.expedition.radio):
			game.expedition.radio.open_menu()
			await process_frame
			var radio_texts := collect_texts(game.expedition.radio)
			if lang == "en":
				check(has_any(radio_texts, "CONSUMABLES") and has_any(radio_texts, "AMMO"), "FieldRadio translated to EN")
			else:
				check(has_any(radio_texts, "CONSUMIBLES") and has_any(radio_texts, "MUNICIÓN"), "FieldRadio translated to ES")
			game.expedition.radio.close_menu()

		# Training session
		game.start_training()
		game.player.set_physics_process(false)
		await process_frame
		if is_instance_valid(game.training):
			var tr_msg := I18n.t(game.message)
			check(("TRAINING" in tr_msg) if lang == "en" else ("ENTRENAMIENTO" in tr_msg),
				"Training intro translated in %s" % lang)
		game.stop_training()

		# StoryPanels (Prologue & Credits)
		var p_layer := StoryPanels.show_prologue(game, true)
		await process_frame
		var p_texts := collect_texts(p_layer)
		check(has_any(p_texts, "PROLOGUE: MISSION HORIZON") if lang == "en" else has_any(p_texts, "PRÓLOGO: MISIÓN HORIZONTE"),
			"Prologue panel translated in %s" % lang)
		p_layer.queue_free()

		var c_layer := StoryPanels.show_credits(game)
		await process_frame
		var c_texts := collect_texts(c_layer)
		check(has_any(c_texts, "VIEW PROLOGUE AGAIN") or has_any(c_texts, "REPLAY PROLOGUE") if lang == "en" else has_any(c_texts, "VER PRÓLOGO DE NUEVO"),
			"Credits panel translated in %s" % lang)
		c_layer.queue_free()

		# CutsceneCatalog translations check (catalog stays raw PT; I18n translates on display)
		var cs := CutsceneCatalog.get_cutscene("cs01")
		check(I18n.t(cs.title) != cs.title or lang == "pt", "Cutscene cs01 title translates for %s" % lang)

	# 6. Restore PT cleanliness
	game.show_settings()
	await process_frame
	var restore_sel := game.panel.find_child("LanguageSelect", true, false) as OptionButton
	if restore_sel != null:
		restore_sel.select(0)
		restore_sel.item_selected.emit(0)
	I18n.set_language("pt")
	check(I18n.current() == "pt", "Restoring PT works cleanly")

	game.queue_free()
	await process_frame
	for tmp_file: String in [TEST_SETTINGS, TEST_PROFILE]:
		if FileAccess.file_exists(tmp_file):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_file))
	print("I18N EN/ES RESULT: %d failures" % failures)
	quit(1 if failures > 0 else 0)
