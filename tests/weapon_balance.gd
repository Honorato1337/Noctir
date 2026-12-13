extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func stationary_target(game: Node2D, at: Vector2) -> Node2D:
	game.spawn_enemy(false, at)
	var target := game.enemies.get_child(-1) as Node2D
	target.set_physics_process(false)
	target.health = 100.0
	target.max_health = 100.0
	return target

func check_new_attacks(game: Node2D, origin: Vector2) -> void:
	var player: Node2D = game.player
	player.available_weapons.assign(player.Weapons.DATA.keys())
	game.clear_container(game.enemies)
	game.clear_container(game.bullets)
	if is_instance_valid(game.resource_nodes):
		game.clear_container(game.resource_nodes)
	player.position = origin
	player.aim = Vector2.RIGHT
	player.spread = 0
	player.spread_damage_factor = 1.0
	player.equip_weapon("laser")
	var first := stationary_target(game, origin + Vector2(85, 0))
	var second := stationary_target(game, origin + Vector2(155, 0))
	var miss := stationary_target(game, origin + Vector2(105, 32))
	player.fire(origin, Vector2.RIGHT, false)
	check(first.health < 100 and second.health == 100 and miss.health == 100
		and game.bullets.get_child_count() == 0 and not game.fx.laser_beams.is_empty()
		and not game.fx.laser_beams.back().piercing,
		"laser draws a beam and hits only the first aligned target immediately")
	player.shot_number = 3
	player.fire(origin, Vector2.RIGHT, false)
	check(second.health < 100 and miss.health == 100 and game.fx.laser_beams.back().piercing,
		"fourth laser shot pierces the first target and uses the piercing visual")
	var wall := Rect2(origin + Vector2(36, -24), Vector2(10, 48))
	game.obstacles.append(wall)
	var first_health: float = first.health
	player.fire(origin, Vector2.RIGHT, false)
	var end: Vector2 = game.fx.laser_beams.back().end
	check(first.health == first_health and end.x < wall.end.x, "laser stops at a wall")
	game.obstacles.erase(wall)
	player.echo_frames.assign([{"t":0.0,"pos":origin,"shots":[Vector2.RIGHT],"damage":1.0,"weapon_id":"laser","shot_number":1},
		{"t":99.0}])
	player.echo_clock = 0.0
	player._physics_process(0.01)
	check(first.health == first_health - 1.0 and game.bullets.get_child_count() == 0, "Echo replays a real laser beam")
	player.echo_frames.clear()

	game.clear_container(game.enemies)
	var behind := stationary_target(game, origin - Vector2(18, 0))
	first = stationary_target(game, origin + Vector2(58, 0))
	second = stationary_target(game, origin + Vector2(130, 0))
	player.equip_weapon("chainsaw")
	player.cooldown = 0.0
	game.controls.last_device = "joypad"
	player.aim = Vector2.RIGHT
	Input.action_press("fire")
	player._physics_process(0.04)
	var after_first_cut: float = first.health
	for index in 12:
		player._physics_process(0.04)
	check(behind.health == 100 and after_first_cut < 100 and first.health < after_first_cut and second.health == 100
		and game.bullets.get_child_count() == 0, "holding the chainsaw deals repeated contact damage at short range")
	first.position = origin + Vector2(75, 0)
	game.obstacles.append(wall)
	var after_contact: float = first.health
	for index in 6:
		player._physics_process(0.04)
	# The target for this check stands fully behind the obstacle.
	check(first.health == after_contact, "cover blocks chainsaw damage")
	game.obstacles.erase(wall)
	Input.action_release("fire")
	for index in 12:
		player._physics_process(0.04)
	check(first.health == after_contact and player.weapon_animation == 0.0, "chainsaw stops cutting when fire is released")

func check_minigun(game: Node2D) -> void:
	var player: Node2D = game.player
	game.clear_container(game.enemies)
	game.clear_container(game.bullets)
	player.equip_weapon("minigun")
	player.interval = 0.18
	player.overdrive_time = 0.0
	player.cooldown = 0.0
	player.aim = Vector2.RIGHT
	game.controls.last_device = "joypad"
	var base_interval: float = player.fire_interval()
	const STEP := 1.0 / 60.0
	Input.action_press("fire")
	for tick in 12:
		player._physics_process(STEP)
	player.update_animation()
	check(player.shot_number == 0 and game.bullets.get_child_count() == 0
		and player.weapon_sprite.texture != player.Weapons.icon("minigun"),
		"Minigun animates the barrels before the first shot")
	var spin_time: float = player.minigun_spin_time
	game.state = "paused"
	player._physics_process(0.4)
	check(player.minigun_spin_time == spin_time and player.shot_number == 0, "pause freezes Minigun spin-up")
	game.state = "playing"

	var shot_times: Array[float] = []
	var previous_shots := 0
	for tick in range(12, 150):
		player._physics_process(STEP)
		if player.shot_number > previous_shots:
			shot_times.append((tick + 1) * STEP)
			previous_shots = player.shot_number
	check(shot_times.size() > 4 and shot_times[0] >= player.MINIGUN_WINDUP
		and shot_times[0] <= player.MINIGUN_WINDUP + STEP,
		"Minigun starts firing when its spin-up ends")
	check(shot_times.size() > 4 and shot_times[-1] - shot_times[-2] < shot_times[1] - shot_times[0]
		and is_equal_approx(base_interval / player.fire_interval(), 1.5),
		"holding fire shortens the shot intervals up to 50 percent faster")

	Input.action_release("fire")
	for tick in 24:
		player._physics_process(STEP)
	check(player.shot_number == previous_shots and player.minigun_spin_time == 0.0,
		"releasing fire stops shots and lets the barrels slow to a stop")
	Input.action_press("fire")
	for tick in 12:
		player._physics_process(STEP)
	Input.action_release("fire")
	check(player.shot_number == previous_shots, "a cold Minigun must spin up again")
	player.equip_weapon("original")
	check(player.minigun_spin_time == 0.0, "switching weapons resets the Minigun spin")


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
				var next_shot: float = player.MINIGUN_WINDUP if key == "minigun" else 0.0
				var shots := 0
				while target.health > 0 and seconds < 30:
					target.position = game.arena.get_center()
					game.target_grid_frame = -1
					if key == "minigun":
						player._update_minigun_spin(1.0 / 60.0, true)
					if seconds >= next_shot:
						player.fire(player.position,Vector2.RIGHT,false)
						next_shot = seconds+player.fire_interval()
						shots += 1
					for bullet in game.bullets.get_children():
						if not bullet.is_queued_for_deletion(): bullet._physics_process(1.0/60)
					seconds += 1.0/60
				check(target.health <= 0, "controlled combat completes: %s build=%d boss=%s" % [key,build,boss])
				if boss and build == 0 and key in player.Weapons.ARCHETYPES:
						check(seconds >= 7.5 and seconds <= 12.5, "base boss time within reference range: " + key)
				print("BALANCE_SAMPLE ", JSON.stringify({"weapon":key,"build":build,"boss":boss,"seconds":snappedf(seconds,.001),"attacks":shots}))
	check_new_attacks(game, Vector2(920, 680))
	game.start_run(false, 0, "medium", "campaign", -1, true)
	game.player.set_physics_process(false)
	check_new_attacks(game, Vector2(1600, 5500))
	check_minigun(game)
	game.queue_free()
	await process_frame
	print("WEAPON BALANCE RESULT: %d failures" % failures)
	quit(1 if failures else 0)
