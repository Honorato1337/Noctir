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

	# 1. Perfis de audio distintos por arma + reset de pitch em outros SFX
	var audio = game.get_node("GameAudio")
	audio.enabled = true
	audio.last_played.clear()
	check(audio.play_weapon_shot("melee"), "melee shot plays")
	var p_melee: float = audio.last_voice_pitch
	audio.last_played.clear()
	check(audio.play_weapon_shot("shotgun"), "shotgun shot plays")
	var p_shotgun: float = audio.last_voice_pitch
	audio.last_played.clear()
	check(audio.play_weapon_shot("rifle"), "rifle shot plays")
	var p_rifle: float = audio.last_voice_pitch
	audio.last_played.clear()
	check(audio.play_weapon_shot("original"), "original shot plays")
	var p_orig: float = audio.last_voice_pitch
	audio.last_played.clear()
	check(audio.play_weapon_shot("machinegun", Vector2.INF, 1.0), "machinegun full spin shot plays")
	var p_mg: float = audio.last_voice_pitch
	audio.last_played.clear()
	check(audio.play_weapon_shot("smg"), "smg shot plays")
	var p_smg: float = audio.last_voice_pitch
	check(p_melee < 0.70 and p_shotgun < 0.75 and p_rifle < 0.92 and p_orig >= 0.94 and p_mg > 1.02 and p_smg > 1.24, "distinct pitch ranges across weapon classes")
	audio.last_played.clear()
	check(audio.play_event("ui_click"), "ui_click plays after weapons")
	check(is_equal_approx(audio.last_voice_pitch, 1.0), "ui_click resets voice pitch_scale to 1.0")

	# 2 & 3. Peso de dano (flash vermelho + ScreenFlash), hitstop e aviso contextual do Eco
	game.start_run(false, 0, "medium", "campaign", -1, false)
	game.player.set_physics_process(false)
	game.smoke_mode = false
	game.flash = 0.0
	game.message = ""
	game.message_time = 0.0
	game.player.health = 3
	game.player.immunity = 0.0
	game.player.rewind_ready = true
	game.player.history.clear()
	for i in 65:
		game.player.history.append({"t": float(i) * 0.016, "pos": game.player.position, "health": 5, "shots": [], "damage": 1.0, "shot_number": 0, "berserk": false, "visual_frame": 0, "visual_animation": &"walk", "weapon_frame": 0, "weapon_id": "original", "flip_h": false, "aim": Vector2.RIGHT})
	game.player.hurt(1)
	check(game.fx.hurt_flash > 0.5 and is_equal_approx(game.flash, 0.0), "player hurt sets red hurt_flash without cyan flash")
	var hud = game.get_node("UI/HUD")
	hud.update_game(game)
	var sf: ColorRect = hud.get_node("%ScreenFlash")
	check(sf.visible and sf.color.r > sf.color.b, "HUD ScreenFlash renders dominant red on hurt")
	check(game.player._echo_hint_shown and game.message.find("ECO") != -1, "contextual Echo hint fires at critical HP with rewind ready")

	game.fx.trigger_hitstop(0.035)
	check(Engine.time_scale < 0.2 and game.fx._hitstop_active, "hitstop lowers Engine.time_scale safely")
	game.fx.clear_all()
	check(is_equal_approx(Engine.time_scale, 1.0) and not game.fx._hitstop_active, "clear_all restores Engine.time_scale cleanly")

	# 4. Radar tatico de Marte Experimental + estado visual do bueiro ao entrar na dungeon
	game.smoke_mode = true
	game.start_run(false, 0, "medium", "campaign", -1, true)
	game.player.set_physics_process(false)
	game.smoke_mode = false
	var exp = game.expedition
	check(is_instance_valid(exp.radar), "expedition radar is instantiated")
	exp.radar.sync_visibility()
	check(exp.radar.visible, "radar is visible outside dungeon in Mars Experimental")
	var dungeon = exp.dungeons
	check(not dungeon.entry_markers[0].explored, "sewer entry starts unexplored")
	check(dungeon.enter(0), "enters first sewer dungeon")
	check(dungeon.entry_markers[0].explored, "sewer entry marker becomes explored on enter")
	exp.radar.sync_visibility()
	check(not exp.radar.visible, "radar hides inside dungeon")

	# 5. Clareza da Doca Experimental (EM BREVE em vez de BLOQUEADO)
	game.smoke_mode = true
	game.show_station()
	preload("res://scripts/station/station_services.gd").destinations(game)
	var d0: Button = game.panel.find_child("Destination0", true, false)
	var d1: Button = game.panel.find_child("Destination1", true, false)
	var d2: Button = game.panel.find_child("Destination2", true, false)
	var d3: Button = game.panel.find_child("Destination3", true, false)
	check(not d0.disabled and d0.text == "ESCOLHER", "Mars destination is selectable")
	check(d1.disabled and d1.text == "EM BREVE" and d2.disabled and d2.text == "EM BREVE" and d3.disabled and d3.text == "EM BREVE", "locked Experimental destinations display EM BREVE cleanly")

	game.queue_free()
	await process_frame
	print("P0 UX VERIFY RESULT: %d failures" % failures)
	quit(1 if failures else 0)
