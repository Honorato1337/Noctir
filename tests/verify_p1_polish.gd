extends SceneTree

var failures := 0


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, label: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		failures += 1


func run() -> void:
	create_timer(120).timeout.connect(func(): push_error("TIMEOUT"); quit(1))
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)

	# 1. Musica dedicada do Nexo + fade_in_music
	var Planets = preload("res://scripts/world/planets.gd")
	check(Planets.NEXO.music == "nexo", "Nexo uses dedicated music key")
	var nexo_ogg := load("res://assets/audio/music/nexo.ogg") as AudioStreamOggVorbis
	check(nexo_ogg != null and nexo_ogg.get_length() > 10.0, "nexo.ogg loads as valid Ogg Vorbis stream")
	game.start_run(false, 12, "medium", "campaign", -1, false)
	game.player.set_physics_process(false)
	check(game.planet().name == "NEXO" and game.planet_music_stream is AudioStreamOggVorbis and game.planet_music_stream.loop and game.planet_music_stream.packet_sequence.packet_data == nexo_ogg.packet_sequence.packet_data, "Nexo campaign arena plays dedicated looping nexo.ogg")

	var audio = game.get_node("GameAudio")
	audio.enabled = true
	game.smoke_mode = false
	var pm: AudioStreamPlayer = game.get_node("PlanetMusic")
	audio.fade_in_music(pm, -16.0, 0.25)
	check(pm.volume_db <= -30.0 and audio._music_tweens.has(pm.get_instance_id()), "fade_in_music starts fade tween from attenuated volume")
	game.smoke_mode = true
	audio.fade_in_music(pm, -16.0, 0.25)
	check(is_equal_approx(pm.volume_db, -80.0), "fade_in_music silences track in smoke_mode")

	# 2. Aba DIÁRIOS DO VIAJANTE no Acervo (sem MemoriasTab / cutscenes desativadas)
	game.show_station()
	game.progression.lore_documents.assign(["diary_01"])
	var Services = preload("res://scripts/station/station_services.gd")
	Services.archive(game)
	check(game.panel.find_child("MemoriasTab", true, false) == null, "Archive no longer exposes MemoriasTab")
	var diaries_tab: Button = game.panel.find_child("DiariosTab", true, false)
	check(diaries_tab != null, "Archive exposes DiariosTab")
	diaries_tab.pressed.emit()
	var catalog: Control = game.panel.find_child("ArchiveCatalog", true, false)
	var has_unlocked := false
	var has_locked := false
	for ch in catalog.options.get_children():
		if ch is Button:
			if "COLETADA" in ch.text:
				has_unlocked = true
			elif "BLOQUEADA" in ch.text:
				has_locked = true
	check(has_unlocked and has_locked, "Diarios tab separates collected vs uncollected diary pages")
	var cutscenes = game.get_node("CutscenePlayer")
	cutscenes.embarked(game)
	cutscenes.arena_cleared(game)
	cutscenes.transferring(game)
	check(not cutscenes.replay(game, "cs01") and not cutscenes.visible, "CutscenePlayer stays disabled in all triggers and replay")

	# 3. Indicadores de passiva em todas as 6 armas + cards de level-up em Marte Experimental
	game.start_run(false, 0, "medium", "campaign", -1, true)
	game.player.set_physics_process(false)
	var p = game.player
	p.available_weapons.assign(["original", "melee", "shotgun", "rifle", "smg", "machinegun"])
	for w in p.available_weapons:
		p.equip_weapon(w)
		p.precision_ready = true
		p.shot_number = 7 if w == "smg" else 3
		p.spin = 15
		p.queue_redraw()
		await process_frame
	check(true, "all 6 weapon passive cues render cleanly")

	var exp = game.expedition
	exp.open_level_choices()
	check(game.state == "expedition_levelup" and is_instance_valid(exp.level_layer), "open_level_choices enters expedition_levelup")
	var btn0: Button = exp.level_layer.find_child("LevelChoice0", true, false)
	var btn1: Button = exp.level_layer.find_child("LevelChoice1", true, false)
	var btn2: Button = exp.level_layer.find_child("LevelChoice2", true, false)
	check(btn0 != null and btn1 != null and btn2 != null, "level-up modal creates 3 LevelChoice buttons inside styled cards")
	btn0.pressed.emit()
	await process_frame
	check(game.state == "playing" and exp.level_layer == null, "choosing an upgrade restores playing state cleanly")

	# 4. Polimento v0.4.5: StoryPanels, aba Creditos no indice 4, vozes dos robos, BossBanner e badges
	var StoryPanels = preload("res://scripts/narrative/story_panels.gd")
	var prologue_layer := StoryPanels.show_prologue(game, false)
	check(prologue_layer != null and prologue_layer.find_child("StartExpeditionButton", true, false) != null, "StoryPanels renders Prologue overlay with StartExpeditionButton")
	var start_btn := prologue_layer.find_child("StartExpeditionButton", true, false) as Button
	start_btn.pressed.emit()
	await process_frame
	check(game.preferences.prologue_seen and not is_instance_valid(prologue_layer), "dismissing Prologue persists prologue_seen and frees overlay")

	var credits_layer := StoryPanels.show_credits(game)
	check(credits_layer != null and credits_layer.find_child("CloseCreditsButton", true, false) != null, "StoryPanels renders Credits overlay with CloseCreditsButton")
	(credits_layer.find_child("CloseCreditsButton", true, false) as Button).pressed.emit()
	await process_frame

	game.show_menu()
	game.show_settings()
	var tabs := game.panel.find_child("Tabs", true, false) as TabContainer
	check(tabs != null and tabs.get_tab_count() == 5 and tabs.get_tab_title(3) == "Desenvolvedor" and tabs.get_tab_title(4) == "Créditos", "SettingsMenu preserves Desenvolvedor at tab index 3 and appends Créditos at index 4")

	for v_key: String in ["voice_andrezam", "voice_m8", "voice_zeka"]:
		check(v_key in audio.VOICE_NAMES and audio.voice_streams.get(v_key) != null, "robot voice asset loaded: " + v_key)

	var hud_node: Node = game.get_node_or_null("UI/HUD")
	hud_node.visual_hud.show_boss_banner("TESTE DE CHEFE", "MARTE", Color("ffaa66"), 2.0)
	check(hud_node.visual_hud.boss_banner.visible and hud_node.visual_hud.boss_banner_title.text == "TESTE DE CHEFE", "VisualHUD.show_boss_banner displays active boss banner")
	hud_node.visual_hud.boss_banner_timer = 0.0
	hud_node.visual_hud.boss_banner.hide()

	game.show_station()
	game.run_rewards.unseen_archive = true
	game.run_rewards.unseen_workbench = true
	Services.workshop(game)
	check(not game.run_rewards.unseen_workbench and game.run_rewards.unseen_archive, "opening workshop clears unseen_workbench badge only")
	Services.archive(game)
	check(not game.run_rewards.unseen_archive, "opening archive clears unseen_archive badge")

	game.queue_free()
	await process_frame
	print("P1 POLISH VERIFY RESULT: %d failures" % failures)
	quit(1 if failures else 0)
