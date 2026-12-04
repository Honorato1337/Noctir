extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool,text: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+text)
	if not ok: failures += 1
func run() -> void:
	create_timer(120).timeout.connect(func(): quit(1))
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true; root.add_child(game); game.set_physics_process(false)
	game.preferences.tutorial_offer_seen = true
	game.preferences.save_path = "user://loop-test-settings.cfg"
	var profile = game.progression
	profile.save_path = "user://loop-rewards-%d.cfg" % Time.get_ticks_usec()
	profile.coins = 100; profile.space_coins = 3
	check(profile.save_profile() == OK,"baseline profile saved in isolated test storage")
	var digest := FileAccess.get_sha256(profile.save_path)
	game.start_run(false,0,"medium","campaign",-1,true)
	game.player.set_physics_process(false)
	check(game.loot.earned_coins() == 0,"the communicator's starting credit is not a reward that can be farmed")
	game.loot.coins -= 12
	game.score = 0; game.loot.coins += 101
	check(profile.run_in_progress and game.run_rewards.active,"run begins with persistence guarded")
	check(game.run_rewards.collect_material("hematite",7),"mined materials enter the in-memory run bag")
	game.run_rewards.discover("weapon_shotgun")
	check(game.loot.roll_diagram(game.player.position,1),"a successful diagram roll creates an actual loot pickup")
	var found_diagram: String = game.loot.drops[-1].key
	game.loot.collect(game.loot.drops.size()-1,false)
	check(found_diagram in game.run_rewards.diagrams and found_diagram not in profile.blueprints,"a recovered diagram waits in the run bag")
	game.contracts.enabled = true; game.contracts.kind = "bosses"; game.contracts.target = 1; game.contracts.progress = 0
	game.contracts.record("boss")
	check(game.contracts.completed and game.run_space_reward == 1 and profile.space_coins == 3,"mission completes without crediting or saving the station wallet")
	check(profile.save_profile() == ERR_BUSY and not game.retry_profile_save() and FileAccess.get_sha256(profile.save_path) == digest,"explicit save attempts cannot write a checkpoint during a run")
	game.player.health = 0; game.handle_player_death()
	check(game.state == "death" and game.run_active and FileAccess.get_sha256(profile.save_path) == digest,"a death with chances remaining does not close or save the run")
	game.continue_after_death()
	game.smoke_mode = false
	game.finish(false,"Teste de derrota",false)
	check(profile.coins == 150 and game.run_reward == 50,"defeat loses half the current run's 101 Coins and preserves the 100 banked Coins")
	check(profile.materials.get("hematite",0) == 7 and "weapon_shotgun" in profile.blueprints and profile.space_coins == 4 and profile.mission_progress.completed,"defeat retains minerals, diagrams and completed missions")
	var saved_coins: int = profile.coins
	game.settle_run(); game.retry_profile_save()
	check(profile.coins == saved_coins,"leaving or retrying an already settled result cannot duplicate Coins")
	var reloaded = load("res://scripts/core/progression.gd").new(); reloaded.save_path = profile.save_path
	check(reloaded.load_profile() == OK and reloaded.materials.hematite == 7 and reloaded.coins == 150 and reloaded.mission_progress.completed,"one final profile contains the whole run receipt after reopening")
	game.show_station(); game.start_run(); game.player.set_physics_process(false)
	game.apply_upgrade("damage"); game.apply_upgrade("health")
	game.contracts.kind = "bosses"; game.contracts.progress = 2; game.contracts.target = 4; game.contracts.completed = false
	game.run_rewards.collect_material("hematite",2); game.loot.coins = 10; game.score = 0
	var original_path: String = profile.save_path
	profile.save_path = "user://missing-loop-folder-%d/profile.cfg" % Time.get_ticks_usec()
	game.finish(false,"Falha de gravação",false)
	check(not game.run_rewards.pending.is_empty() and profile.coins == 150 and profile.materials.hematite == 7,"failed final save rolls back every reward and retains the complete receipt")
	profile.save_path = original_path
	check(game.retry_profile_save() and profile.coins == 155 and profile.materials.hematite == 9,"retry commits the receipt once after storage is restored")
	check(game.retry_profile_save() and profile.coins == 155,"repeated retry cannot pay the same receipt twice")
	game.show_station(); game.start_run(); game.player.set_physics_process(false)
	check(is_equal_approx(game.player.damage,1) and game.player.max_health == 5,"a fresh Loop resets temporary damage and health upgrades")
	check(game.contracts.kind == "bosses" and game.contracts.progress == 2 and game.contracts.target == 4,"an unfinished mission resumes its saved progress in a new Loop")
	game.score = 0; game.loot.coins = 20
	game.finish(true,"Extração",false)
	check(profile.coins > 155+20,"victory keeps all unspent run Coins plus the normal score reward")
	game.queue_free(); await process_frame
	print("LOOP REWARDS RESULT: %d failures" % failures); quit(1 if failures else 0)
