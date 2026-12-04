extends SceneTree

const DEST := "res://docs/media/gallery/"
var game: Node2D
var records: Array[Dictionary] = []


func _initialize() -> void:
	call_deferred("run")


func shot(file: String, caption: String) -> void:
	if game.state in ["playing", "station"]:
		game.fx._process(0.12)
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var err := img.save_png(DEST + file + ".png")
	assert(err == OK)
	records.append({"file": file + ".png", "caption": caption, "width": img.get_width(), "height": img.get_height()})
	print("CAPTURED ", file, " (", img.get_width(), "x", img.get_height(), ")")


func prepare_classic(room_idx: int, endless: bool = false, mobile: bool = false, touch_mode: int = 2) -> void:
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
	create_timer(90.0).timeout.connect(func(): push_error("CAPTURE TIMEOUT"); quit(1))
	DirAccess.make_dir_recursive_absolute(DEST)
	game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = false
	game.developer_unlocked = true
	game.preferences.tutorial_offer_seen = true
	game.preferences.tutorial_completed = true
	root.add_child(game)
	root.size = Vector2i(1920, 1080)
	game.rng.seed = 20261204

	# 01 - Menu Principal
	game.preferences.touch_mode = 2
	game.progression = load("res://scripts/core/progression.gd").new()
	for i in range(1, 10):
		game.progression.seen_cutscenes.append("cs0%d" % i)
	game.progression.abilities.berserk = 1
	game.progression.selected_skin = "steampunk"
	await shot("01-menu", "Menu principal atualizado")

	# 02 - Estação Última Órbita com iluminação global
	game.show_station()
	game.set_physics_process(false)
	game.player.set_physics_process(false)
	game.player.position = Vector2(576, 464)
	game.get_node("Camera2D").zoom = Vector2(1.05, 1.05)
	game.configure_camera()
	await shot("02-estacao", "Estação Última Órbita com ANDR-É, M-8, ZÉ-K, Doca e iluminação global")
	game.get_node("Camera2D").zoom = Vector2.ONE

	# 03 - Marte (Ato 1, arena orgânica curva)
	await prepare_classic(3, false, false, 2)
	populate(18)
	boss_at()
	fire_demo(false)
	await shot("03-marte", "Marte (Ato 1) — arena orgânica curva com Godot Terrains e iluminação atmosférica")

	# 04 - Júpiter (Ato 2, pt. 1)
	await prepare_classic(7, false, false, 2)
	populate(20)
	boss_at()
	fire_demo(false)
	await shot("04-jupiter", "Júpiter (Ato 2, pt. 1) — arena orgânica com Titã de Íons e shaders ativos")

	# 05 - Netuno (Ato 2, pt. 2)
	await prepare_classic(11, false, false, 2)
	populate(20)
	boss_at()
	fire_demo(false)
	await shot("05-netuno", "Netuno (Ato 2, pt. 2) — arena abissal orgânica com Cervo Abissal")

	# 06 - Nexo / Argos (Ato 3)
	await prepare_classic(12, false, false, 2)
	populate(22, true)
	boss_at(Vector2(290, -50))
	fire_demo(true)
	await shot("06-nexo-argos", "Nexo (Ato 3) — confronto final contra Argos, o Olho do Caos")

	# 07 - Marte Experimental (borda lava + prédios externos + esgoto + cristais + ninho)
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
	await shot("07-marte-experimental", "Marte Experimental — bordas incandescentes, silos externos, minérios, ninhos e entrada de esgoto")

	# 08 - Dungeon de Esgoto Subterrâneo
	game.get_node("Camera2D").zoom = Vector2.ONE
	game.expedition.dungeons.enter(0)
	game.player.position = Vector2(512, 1780)
	game.configure_camera()
	populate(16)
	game.message_time = 0.0
	await shot("08-dungeon-esgoto", "Dungeon de Esgoto Subterrâneo — lanterna focada, canais tóxicos e itens espalhados")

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

	game.queue_free()
	await process_frame
	print("SHOWCASE CAPTURE COMPLETE: ", records.size(), " images")
	quit(0)
