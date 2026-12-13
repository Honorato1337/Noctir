extends SceneTree

const DEST := "res://docs/media/gallery/"
var game: Node2D
var records: Array[Dictionary] = []


func _initialize() -> void:
	call_deferred("run")


func shot(file: String, caption: String) -> void:
	if game.state in ["playing", "station"]:
		game.fx._process(0.12)
	for _i in 4:
		await process_frame
	RenderingServer.force_draw(false)
	var img := root.get_texture().get_image()
	var err := img.save_png(ProjectSettings.globalize_path(DEST + file + ".png"))
	assert(err == OK)
	records.append({"file": file + ".png", "caption": caption, "width": img.get_width(), "height": img.get_height()})
	print("CAPTURED ", file, " (", img.get_width(), "x", img.get_height(), ")")


func prepare_classic(room_idx: int, endless: bool = false, mobile: bool = false, touch_mode: int = 2) -> void:
	var hud_node := game.get_node_or_null("UI/HUD")
	if is_instance_valid(hud_node) and is_instance_valid(hud_node.get("visual_hud")) and is_instance_valid(hud_node.visual_hud.boss_banner):
		hud_node.visual_hud.boss_banner_timer = 0.0
		hud_node.visual_hud.boss_banner.hide()
	game.mobile_profile_override = mobile
	game.preferences.touch_mode = touch_mode
	game.smoke_mode = true
	game.start_run(false, room_idx, "hard", "endless" if endless else "campaign")
	game.smoke_mode = false
	game.get_node("Arena").apply_to(game)
	game.set_physics_process(false)
	game.player.set_physics_process(false)
	game.loot.set_physics_process(false)
	game.weather.set_physics_process(false)
	game.player.position = game.arena.get_center()
	if game.blocked(game.player.position, 24):
		game.player.position += Vector2(0, 140)
	game.player.immunity = 999.0
	game.player.aim = Vector2.RIGHT
	game.loot.slots.assign(["bomb", "shield"])
	game.deployables.inventory = "mine"
	game.time_left = 73.0
	game.elapsed = 127.0
	game.message_time = 0.0
	game.configure_camera()


func populate(count: int, mixed: bool = false) -> void:
	for i in count:
		game.spawn_enemy()
		var mob = game.enemies.get_child(-1)
		mob.set_physics_process(false)
		if mixed:
			mob.kind = i % 3
		for _attempt in 80:
			var at: Vector2 = game.player.position + Vector2.from_angle(game.rng.randf() * TAU) * game.rng.randf_range(160.0, 520.0)
			if game.arena.grow(-50).has_point(at) and not game.blocked(at, mob.radius + 8):
				mob.position = at
				break
		mob.age = float(i) * 0.2
		mob.charge_phase = fmod(float(i) * 0.2, 2.7)
		mob.attack_visual_time = 0.3 if i % 3 == 0 else 0.0
		mob.update_visual()
	game.pending = maxi(0, game.wave_total - count)


func boss_at(offset: Vector2 = Vector2(280, -80)) -> void:
	game.begin_boss()
	game.boss_ref.set_physics_process(false)
	game.boss_ref.position = game.player.position + offset
	game.boss_ref.health = game.boss_ref.max_health * 0.65
	game.boss_ref.update_visual()
	game.message_time = 0.0


func fire_demo(radial: bool = false) -> void:
	if radial:
		for _i in 3:
			game.player.clock += 0.07
			game.player.fire_berserk()
	else:
		game.player.fire(game.player.position, Vector2.RIGHT, false)
		game.player.weapon_animation = 0.4
	if is_instance_valid(game.boss_ref):
		game.boss_ref.super_aim = game.boss_ref.position.direction_to(game.player.position)
		game.boss_ref.super_gap_angle = 2.4
		game.boss_ref.fire_super_attack()
		game.boss_ref.final_rotation = 0.65 if game.boss_ref.god else 0.0
		game.boss_ref.update_visual()


func run() -> void:
	create_timer(85.0).timeout.connect(func(): push_error("CAPTURE TIMEOUT"); quit(1))
	DirAccess.make_dir_recursive_absolute(DEST)
	DirAccess.make_dir_recursive_absolute("res://tmp")
	game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	game.developer_unlocked = true
	game.preferences.save_path = "res://tmp/cap-settings.cfg"
	game.progression.save_path = "res://tmp/cap-profile.cfg"
	game.preferences.language = "pt"
	game.preferences.language_chosen = true
	game.preferences.apply_language()
	game.preferences.tutorial_offer_seen = true
	game.preferences.tutorial_completed = true
	game.preferences.prologue_seen = true
	root.add_child(game)
	game.smoke_mode = false
	root.size = Vector2i(1920, 1080)
	game.rng.seed = 20261213

	# 01 - Menu Principal com novo backdrop pixel-art
	game.preferences.touch_mode = 2
	game.progression = load("res://scripts/core/progression.gd").new()
	game.progression.save_path = "res://tmp/cap-profile.cfg"
	for i in range(1, 10):
		game.progression.seen_cutscenes.append("cs0%d" % i)
	game.progression.lore_documents.assign(["diary_01", "doc_01"])
	game.progression.abilities.berserk = 1
	game.progression.selected_skin = "default"
	game.show_menu()
	await shot("01-menu", "Menu principal orgânico v0.4.7 com cenário espacial pixel-art e astronauta autoral")

	# 02 - Estação Última Órbita (Space Rig + badges ! NOVO)
	game.show_station()
	game.run_rewards.unseen_workbench = true
	game.run_rewards.unseen_archive = true
	game.station.queue_redraw()
	game.set_physics_process(false)
	game.player.set_physics_process(false)
	game.player.position = Vector2(576, 464)
	game.get_node("Camera2D").zoom = Vector2(1.05, 1.05)
	game.configure_camera()
	await shot("02-estacao", "Estação Última Órbita (Space Rig) com Andrezam, M8 e Zeka")
	game.get_node("Camera2D").zoom = Vector2.ONE
	game.run_rewards.unseen_workbench = false
	game.run_rewards.unseen_archive = false

	# 03 - Marte (Ato I) com Laser ciano 4o feixe, Torreta 14 frames e novos minérios
	await prepare_classic(3, false, false, 2)
	game.player.equip_weapon("laser")
	game.player.shot_number = 3
	game.deployables.inventory = "turret"
	game.deployables.place()
	populate(18)
	boss_at()
	fire_demo(false)
	await shot("03-marte", "Marte (Ato I) — 4º feixe ciano do Laser, torreta animada, novos minérios e PropsManuais")

	# 04 - Júpiter (Ato II, pt. 1)
	await prepare_classic(7, false, false, 2)
	populate(20)
	boss_at()
	fire_demo(false)
	await shot("04-jupiter", "Júpiter (Ato II, pt. 1) — Titã de Íons e tempestade energética")

	# 05 - Netuno (Ato II, pt. 2)
	await prepare_classic(11, false, false, 2)
	populate(20)
	boss_at()
	fire_demo(false)
	await shot("05-netuno", "Netuno (Ato II, pt. 2) — arena abissal glacial e Cervo Abissal")

	# 06 - Nexo / Argos (Ato III) com banner de chefe
	await prepare_classic(12, false, false, 2)
	populate(22, true)
	boss_at(Vector2(290, -50))
	fire_demo(true)
	await shot("06-nexo-argos", "Nexo (Ato III) — confronto final contra Argos com banner de chefe")

	# 07 - Marte Experimental (cânion, marcadores pixel-art, minérios)
	var hud_node := game.get_node_or_null("UI/HUD")
	if is_instance_valid(hud_node) and is_instance_valid(hud_node.get("visual_hud")) and is_instance_valid(hud_node.visual_hud.boss_banner):
		hud_node.visual_hud.boss_banner_timer = 0.0
		hud_node.visual_hud.boss_banner.hide()
	game.mobile_profile_override = false
	game.preferences.touch_mode = 2
	game.smoke_mode = true
	game.start_run(false, 0, "hard", "campaign", -1, true)
	game.smoke_mode = false
	game.get_node("Arena").apply_to(game)
	game.set_physics_process(false)
	game.player.set_physics_process(false)
	game.loot.set_physics_process(false)
	game.player.immunity = 999.0
	game.player.position = Vector2(920, 4600)
	game.get_node("Camera2D").zoom = Vector2(0.85, 0.85)
	game.configure_camera()
	populate(18)
	game.message_time = 0.0
	await shot("07-marte-experimental", "Marte Experimental — cânion das bifurcações, minérios e marcadores pixel-art")

	# 08 - Dungeon de Esgoto Subterrâneo
	game.get_node("Camera2D").zoom = Vector2.ONE
	game.expedition.dungeons.enter(0)
	game.player.position = Vector2(512, 1780)
	game.configure_camera()
	populate(16)
	game.message_time = 0.0
	await shot("08-dungeon-esgoto", "Dungeon de Esgoto Subterrâneo — lanterna focada e canais tóxicos")

	# 09 - Sobrevivência em Plutão
	await prepare_classic(0, true, false, 2)
	game.survival.wave = 5
	populate(24, true)
	fire_demo(false)
	await shot("09-sobrevivencia-plutao", "Plutão — modo sobrevivência infinita na arena orgânica")

	# 10 - Controles Touch Ergonômicos (Mobile HUD)
	await prepare_classic(1, false, true, 1)
	game.preferences.touch_preset = 0
	populate(14)
	game.touch_controls._process(0.016)
	await shot("10-mobile-touch", "HUD Mobile com controles touch ergonômicos personalizáveis")

	# 11 - Acervo da Expedição (Diários & Pergaminhos)
	game.show_station()
	game.open_station_service("archive")
	await shot("11-acervo-diario", "Acervo da Expedição com Diários do Viajante e Documentos de Urano")

	# 12 - Prólogo Narrativo
	game.show_station()
	var prologue := preload("res://scripts/narrative/story_panels.gd").show_prologue(game, false)
	await shot("12-prologo", "Prólogo Narrativo — Transmissão Orbital da Missão Horizonte")
	if is_instance_valid(prologue):
		prologue.queue_free()

	var manifest_file := FileAccess.open(DEST + "manifest.json", FileAccess.WRITE)
	manifest_file.store_string(JSON.stringify({
		"source": "Godot 4.8 Standard, versão 0.4.11",
		"staged": true,
		"note": "Capturas oficiais da build 0.4.11 geradas via script no runtime gráfico gl_compatibility.",
		"screenshots": records
	}, "\t"))
	manifest_file.close()
	game.queue_free()
	await process_frame
	print("V045 MEDIA CAPTURE COMPLETE: ", records.size(), " images")
	quit(0)
