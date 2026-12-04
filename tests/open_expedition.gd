extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func run() -> void:
	create_timer(120).timeout.connect(func(): push_error("OPEN EXPEDITION TIMEOUT"); quit(1))
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.start_run(false,0,"medium","campaign",-1,true)
	game.player.set_physics_process(false)
	var exp = game.expedition
	var canyon = game.get_node("Arena")
	check(game.arena.size.y >= 6000 and game.arena.size.x >= 3000,"expanded corridor dimensions")
	check(exp.nests.size() == 20,"twenty fixed nests coexist with horde flow")
	check(game.enemies.get_child_count() == 0,"static targets do not consume mobile enemy capacity")
	check(exp.targets.get_child_count() > 70,"mineral deposits distributed throughout routes")
	for nest in exp.nests:
		check(not canyon.route(game.player.position,nest.position).is_empty(),"nest reachable: "+str(nest.position))
	check(game.blocked(exp.GATE.get_center(),16),"boss gate starts closed")
	var nest = exp.nests[0]
	var original_position: Vector2 = nest.position
	var health: float = nest.health
	var shot = game.shoot(nest.position-Vector2(70,0),Vector2.RIGHT,5,false)
	shot.set_physics_process(false)
	shot.knockback = 90
	shot._physics_process(.05)
	check(nest.health == health-5 and nest.position == original_position,"shots damage fixed nest without knockback")
	game.clear_container(game.bullets)
	var ore: Node2D
	for prop in exp.targets.get_children():
		if prop.kind == "ore":
			ore = prop
			break
	var mineral_shot = game.shoot(ore.position-Vector2(50,0),Vector2.RIGHT,20,false)
	mineral_shot.set_physics_process(false)
	mineral_shot._physics_process(.04)
	check(ore.is_queued_for_deletion(),"ore destroyed through real projectile collision")
	check(game.loot.drops.size() == 1,"destroyed ore drops collectible resource")
	game.loot.collect(0,false)
	check(exp.minerals == 2 and game.loot.coins == 40 and game.run_rewards.materials.get(ore.resource_key,0) == 2,"mineral pickup enters the run's crafting bag without directly crediting the station")
	exp.tick(1.1)
	check(not exp.warnings.is_empty(),"nearby nest telegraphs spawn")
	exp.tick(1)
	check(game.enemies.get_child_count() > 0,"local nest emits mobile enemy")
	for target in exp.nests:
		if target.required: target.hurt(1000)
	game.clear_container(game.enemies)
	exp.warnings.clear()
	exp.tick(.01)
	check(exp.gate_open,"seven main nests unlock final confrontation")
	check(not canyon.route(game.player.position,exp.EXIT).is_empty(),"boss route connected after gate opens")
	game.player.position = exp.EXIT
	exp.tick(.01)
	check(exp.boss_started and is_instance_valid(exp.final_boss) and exp.final_boss.superboss,"final confrontation starts at top of route")
	game.show_station()
	var normal_profile = game.progression
	var normal_coins: int = normal_profile.coins
	var before_file := FileAccess.get_sha256(ProjectSettings.globalize_path(normal_profile.save_path)) if FileAccess.file_exists(normal_profile.save_path) else "absent"
	game.developer_unlocked = true
	game.developer_session.sync()
	check(game.progression != normal_profile and game.progression.developer_mode,"developer mode uses separate in-memory profile")
	check(game.progression.owned_weapons.size() == game.progression.Weapons.DATA.size() and game.progression.owned_skins.size() == game.progression.Skins.DATA.size(),"developer unlocks every weapon and skin")
	for key in game.progression.levels: check(game.progression.levels[key] == game.progression.max_level(key),"developer max attribute "+key)
	game.progression.coins -= 100
	game.progression.space_coins -= 5
	game.progression.prestige -= 1
	check(game.progression.save_profile() == OK and game.progression.coins == 1000000000000 and game.progression.space_coins == 1000000000000 and game.progression.prestige == 1000000000000,"all persistent wallets replenish without saving")
	game.developer_session._process(0)
	check(game.loot.coins == 1000000000000 and game.progression.currency_text("coins") == "∞","run currency infinite and displayed as infinity")
	game.start_run(false,0,"medium","campaign",-1,true)
	game.player.set_physics_process(false)
	check(game.loot.coins == 1000000000000,"new expedition immediately has unlimited run funds")
	game.loot.coins = 0
	game.loot.slots.assign(["",""])
	game.expedition.radio.open_menu()
	game.expedition.radio.select_category("consumiveis")
	check(game.expedition.radio.request("medkit") and game.loot.coins == 0,"developer order bypasses finite balance and never charges")
	game.start_run()
	game.player.set_physics_process(false)
	var record: int = game.best
	game.score = record+100000
	game.finish(true,"Developer test",false)
	check(game.best == record,"developer run cannot replace normal record")
	var after_file := FileAccess.get_sha256(ProjectSettings.globalize_path(normal_profile.save_path)) if FileAccess.file_exists(normal_profile.save_path) else "absent"
	check(before_file == after_file,"developer transactions leave real profile file unchanged")
	game.lock_developer()
	check(game.progression == normal_profile and game.progression.coins == normal_coins,"locking restores original profile")
	game.start_run()
	game.player.set_physics_process(false)
	check(not game.experimental_mode and game.pending == 36,"normal campaign retains wave spawner")
	game.queue_free()
	await process_frame
	print("OPEN EXPEDITION RESULT: %d failures" % failures)
	quit(1 if failures else 0)
