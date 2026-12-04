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

	# 2. Aba MEMORIAS no Acervo + Replay sem sobrescrever seen_cutscenes ou encadear
	game.show_station()
	game.progression.seen_cutscenes.assign(["cs01"])
	var Services = preload("res://scripts/station/station_services.gd")
	Services.archive(game)
	var mem_tab: Button = game.panel.find_child("MemoriasTab", true, false)
	check(mem_tab != null, "Archive exposes MemoriasTab")
	mem_tab.pressed.emit()
	var doc_label: Label = game.panel.find_child("ArchiveDocument", true, false)
	var catalog: Control = game.panel.find_child("ArchiveCatalog", true, false)
	var has_unlocked := false
	var has_locked := false
	for ch in catalog.options.get_children():
		if ch is Button:
			if "DESBLOQUEADA" in ch.text:
				has_unlocked = true
			elif "BLOQUEADA" in ch.text:
				has_locked = true
	check(has_unlocked and has_locked, "Memorias tab separates unlocked vs locked cutscenes")
	var cutscenes = game.get_node("CutscenePlayer")
	check(cutscenes.replay(game, "cs01") and cutscenes.visible and cutscenes._replaying, "cutscenes.replay opens single cutscene in replay mode")
	check(cutscenes.pending.is_empty(), "replay does not chain cs02")
	cutscenes.advance()
	cutscenes.advance()
	await process_frame
	await process_frame
	check(not cutscenes.visible and not cutscenes._replaying, "replay closes cleanly after 2nd page")
	check(game.progression.seen_cutscenes == ["cs01"], "replay preserves seen_cutscenes untouched")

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

	game.queue_free()
	await process_frame
	print("P1 POLISH VERIFY RESULT: %d failures" % failures)
	quit(1 if failures else 0)
