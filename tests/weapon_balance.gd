extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.start_run()
	var player = game.player
	player.set_physics_process(false)
	player.available_weapons.assign(player.Weapons.DATA.keys())
	player.sidearm = "melee"
	player.primary = ""
	player.equip_weapon("melee")
	check(not game.upgrade_compatible("spread"), "melee-only loadout excludes Prisma")
	var before: float = player.shot_damage()
	game.apply_upgrade("spread")
	check(is_equal_approx(player.shot_damage(),before), "Prisma never penalizes melee")
	player.primary = "rifle"
	check(game.upgrade_compatible("spread"), "secondary melee with primary rifle permits Prisma")
	player.equip_weapon("rifle")
	check(is_equal_approx(player.shot_damage(),1.65*.85), "Prisma keeps ranged damage tradeoff")
	player.spread = 3
	check(not game.upgrade_compatible("spread"), "Prisma cap excludes useless offers")
	player.interval = .07
	check(not game.upgrade_compatible("rate"), "cadence cap excludes penalty-only offer")
	player.interval = .18
	player.equip_weapon("machinegun")
	player.spin = 0
	var cold: float = player.fire_interval()
	player.spin = 15
	check(is_equal_approx(cold/player.fire_interval(),1.5), "sustained machinegun reaches 50 percent cadence bonus")
	check(game.progression.upgrade_preview("damage").contains("0% → +10%"), "permanent shop exposes next damage benefit")
	check(game.upgrade_comparison("spread").contains("Corpo a corpo não é afetado"), "module comparison identifies affected weapons")
	for key: String in player.Weapons.DATA:
		check(player.Weapons.stats(key).contains("munição ilimitada"), "catalog shows comparable stats: "+key)
	# Controlled actual hit simulation: stationary targets, unobstructed close range.
	for key: String in player.Weapons.DATA:
		for build in 2:
			for boss in [false,true]:
				game.clear_container(game.enemies)
				game.clear_container(game.bullets)
				player.equip_weapon(key)
				player.damage = 1.0 if build == 0 else 1.4*1.35
				player.interval = .18 if build == 0 else .18/1.08*.8
				player.spread = build
				player.spread_damage_factor = 1.0 if build == 0 else .85
				player.weapon_levels[key] = build
				player.shot_number = 0
				player.spin = 0
				player.precision_ready = false
				game.spawn_enemy(boss)
				var target = game.enemies.get_child(0)
				target.set_physics_process(false)
				target.position = game.arena.get_center()
				target.health = 64.0 if boss else 2.8
				target.max_health = target.health
				target.shield = 0
				player.position = target.position-Vector2(70,0)
				game.target_grid_frame = -1
				var seconds := 0.0
				var next_shot := 0.0
				var shots := 0
				while target.health > 0 and seconds < 30:
					target.position = game.arena.get_center()
					game.target_grid_frame = -1
					if seconds >= next_shot:
						player.fire(player.position,Vector2.RIGHT,false)
						next_shot = seconds+player.fire_interval()
						shots += 1
					for bullet in game.bullets.get_children():
						if not bullet.is_queued_for_deletion(): bullet._physics_process(1.0/60)
					seconds += 1.0/60
				check(target.health <= 0, "controlled combat completes: %s build=%d boss=%s" % [key,build,boss])
				print("BALANCE_SAMPLE ", JSON.stringify({"weapon":key,"build":build,"boss":boss,"seconds":snappedf(seconds,.001),"attacks":shots}))
	game.queue_free()
	await process_frame
	print("WEAPON BALANCE RESULT: %d failures" % failures)
	quit(1 if failures else 0)
