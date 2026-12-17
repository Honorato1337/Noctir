extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func run() -> void:
	create_timer(90).timeout.connect(func(): push_error("TRAINING TIMEOUT"); quit(1))
	if "--verify-pack" in OS.get_cmdline_user_args():
		check(not FileAccess.file_exists("res://tests/training_session.gd"),"validation uses the exported pack, with test sources excluded")
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.preferences.save_path = "user://training-test-settings.cfg"
	game.preferences.tutorial_completed = false
	game.preferences.tutorial_offer_seen = false
	var profile = game.progression
	var balances: Array = [profile.coins,profile.space_coins,profile.prestige]
	var path: String = profile.save_path
	var digest := FileAccess.get_sha256(path) if FileAccess.file_exists(path) else "absent"
	game.show_menu()
	check(game.panel.find_child("TrainingButton",true,false) != null,"training can be replayed from the main menu")
	game.smoke_mode = false
	game.start_run(false,0,"easy","campaign",-1,true)
	check(game.state == "training_offer" and not game.run_active,"first expedition offers training before starting combat")
	game.panel.find_child("BeginTraining",true,false).pressed.emit()
	game.smoke_mode = true
	var session = game.training
	game.player.set_physics_process(false)
	check(is_instance_valid(session) and game.state == "playing" and game.practice_invincible,"offer opens safe interactive training")
	check(game.progression != profile and game.progression.store.temporary and not game.run_active,"training uses a disposable profile and cannot bank run rewards")
	check(not game.blocked(session.goal,13),"movement goal is reachable without crossing terrain")
	session.tick(1)
	check(session.step == 0,"waiting does not complete a real action")
	game.player.position = session.goal
	session.tick(.25)
	check(session.step == 1 and is_instance_valid(session.target),"reaching the marker creates the combat target")
	game.preferences.access.auto_attack = 1
	for frame in 90:
		game.player._physics_process(1.0 / 60.0)
	check(game.bullets.get_child_count() == 0 and session.waiting_for_approach(), "Auto attack waits for deliberate approach")
	game.player.position = game.player.position.move_toward(session.target.position, 60)
	game.player._physics_process(0.016)
	check(game.bullets.get_child_count() > 0, "Approaching the target enables assisted fire")
	game.clear_container(game.bullets)
	game.preferences.access.auto_attack = 0
	game.player.cooldown = 0
	game.player._physics_process(0.016)
	check(game.bullets.get_child_count() == 0, "Manual lesson waits for the trigger")
	var target = session.target
	var origin: Vector2 = target.position-Vector2(50,0)
	var shot = game.shoot(origin,Vector2.RIGHT,3,false)
	shot.set_physics_process(false)
	shot._physics_process(.04)
	session.tick(.25)
	check(session.step == 2,"real projectile damage completes target practice")
	game.preferences.keybinds["dash"] = KEY_SHIFT
	session.refresh_instruction()
	check(session.instruction.text.contains("Shift"),"training instructions use the player's remapped controls")
	await process_frame
	Input.action_press("dash")
	game.player._physics_process(1.0/60)
	Input.action_release("dash")
	session.tick(.25)
	check(session.step == 3,"actual dash advances the tutorial")
	check(game.loot.use_slot(0),"training medkit works through the existing inventory")
	session.tick(.25)
	check(session.step == 4,"healing with the consumable advances the tutorial")
	check(game.deployables.place(),"training equipment uses the existing placement rules")
	session.tick(.25)
	check(session.step == 5,"placing equipment advances the tutorial")
	game.player.rewind()
	session.tick(.25)
	check(session.step == 5 and not session.completed,"Echo cannot pass before a real history exists")
	for index in 65: game.player._physics_process(1.0/60)
	game.player.rewind()
	session.tick(.25)
	check(session.step == 6 and not game.player.echo_frames.is_empty(),"actual Echo playback unlocks collection")
	game.loot._physics_process(.1)
	session.tick(1)
	check(session.step == 6 and not game.blocked(session.goal,14),"coin requires moving to a reachable location")
	game.player.position = session.goal
	game.loot._physics_process(.1)
	session.tick(.25)
	check(session.step == 7 and game.loot.coins == 21,"quick collection with bonus unlocks weapon switching")
	game.player.switch_weapon()
	session.tick(.25)
	check(session.step == 8 and session.answers.visible,"switching to shotgun opens the evolution lesson")
	session.answers.get_child(0).pressed.emit()
	check(session.step == 8 and session.help_shown and game.player.spread == 0,"incorrect module gives guidance without spending coins")
	session.answers.get_child(1).pressed.emit()
	check(session.step == 9 and game.player.spread == 1 and "spread" in game.chosen_upgrades,"choosing Prism applies the real upgrade")
	check(game.activate_berserk(),"Fury can be tried without owning the unlock")
	for i in 365: game.player._physics_process(1.0/60)
	session.tick(.25)
	session.tick(3.1)
	check(session.step == 10 and session.help_shown,"standing inside the warning lets the player retry")
	game.player.position = session.reachable_point(120)
	session.tick(3.1)
	check(session.step == 11 and game.director.signal_at.is_finite(),"escaping the danger zone activates a real radio signal")
	session.tick(19)
	check(session.step == 11 and game.director.clock == 0 and not game.director.reward,"expired signal restarts without granting a reward")
	game.player.position = game.director.signal_at
	session.tick(.25)
	check(session.step == 12 and game.director.reward,"reaching the signal secures the directed offer")
	for correct in [0,1,0]:
		var previous: int = session.step
		session.answers.get_child(1-correct).pressed.emit()
		check(session.step == previous and session.help_shown,"wrong answer provides a contextual hint")
		session.answers.get_child(correct).pressed.emit()
	check(session.completed and session.progress.value == 15 and not session.answers.visible,"all lessons complete")
	check(game.preferences.tutorial_completed and session.complete_button.visible,"completion is remembered and offers departure")
	game.pause_run()
	check(game.state == "paused" and game.panel.find_child("RestartButton",true,false).text == "RECOMEÇAR TREINO","training supports pause and an explicit restart")
	game.panel.find_child("MenuButton",true,false).pressed.emit()
	check(game.state == "station" and not is_instance_valid(game.training) and game.progression == profile,"returning to the station restores the original profile")
	check([profile.coins,profile.space_coins,profile.prestige] == balances,"training cannot change real wallet balances")
	check((FileAccess.get_sha256(path) if FileAccess.file_exists(path) else "absent") == digest,"training leaves the original profile file unchanged")
	game.start_training()
	game.training.enter_step(game.training.TITLES.size())
	game.training.drill_button.pressed.emit()
	check(game.state == "cleared" and game.collection_left == 15 and game.loot.coins == 120, "Training uses the live extraction deadline with practice coins")
	game._physics_process(15)
	check(game.state == "shop" and game.shop_left == 20 and game.loot.coins == 80, "Training applies the real missed boarding penalty")
	check(game.buy_supply("shield") and game.shop_left == 20, "Practice purchase keeps the deadline")
	game._physics_process(20)
	check(game.state == "station" and game.progression == profile and not is_instance_valid(game.training), "Timed practice restores the station and profile")
	check([profile.coins,profile.space_coins,profile.prestige] == balances, "Practice shop cannot spend persistent funds")
	game.start_training()
	game.training.enter_step(game.training.TITLES.size())
	game.training.drill_button.pressed.emit()
	game.player.position = game.portal
	check(game.board_after_clear() and game.loot.coins == 120 and game.loot.slots[0] == "medkit","boarding at the portal keeps practice items and coins")
	game.leave_shop()
	check(game.state == "station" and game.progression == profile,"manual departure also restores the profile")
	game.contracts.enabled = true
	game.contracts.kind = "bosses"
	game.contracts.progress = 1
	game.contracts.target = 1
	game.contracts.save_pending = true
	game.contracts.retry_clock = 999
	game.start_training()
	check(not game.contracts.save_pending,"a pending real contract is suspended while using the training profile")
	var settings_path: String = game.preferences.save_path
	game.preferences.save_path = "user://missing-training-folder/settings.cfg"
	game.preferences.tutorial_completed = false
	game.smoke_mode = false
	game.training.finish_training()
	game.smoke_mode = true
	check(not game.preferences.tutorial_completed and game.training.instruction.text.contains("Não foi possível"),"failed completion saves do not claim persistent success")
	game.preferences.save_path = settings_path
	game.restart_current_run()
	check(is_instance_valid(game.training) and game.training.step == 0,"restart creates a clean training session")
	game.training.leave()
	check(game.state == "station" and game.progression == profile,"skipping replay returns to the station safely")
	check(game.contracts.save_pending and game.contracts.progress == 1 and game.contracts.kind == "bosses","leaving training preserves an unpaid real contract")
	game.start_training()
	game.quit_game()
	check(game.state == "paused" and is_instance_valid(game.player) and game.progression == profile,"an exit confirmation from training keeps a valid restored player")
	game.save_status.exit_dialog.hide()
	game.save_status.exit_dialog.canceled.emit()
	check(game.state == "station" and game.contracts.save_pending,"canceling exit safely resumes the station with pending rewards intact")
	game.contracts.save_pending = false
	game.contracts.kind = ""
	game.contracts.progress = 0
	game.developer_unlocked = true
	game.developer_session.sync()
	var developer_profile = game.progression
	game.start_training()
	check(game.developer_session.suspended and not game.developer_unlocked and game.loot.coins == 0,"developer resources are suspended during training")
	game.show_menu()
	check(game.progression == developer_profile and game.developer_unlocked and not game.developer_session.suspended,"leaving training restores the developer session")
	game.lock_developer()
	game.preferences.tutorial_completed = false
	game.preferences.tutorial_offer_seen = false
	game.smoke_mode = false
	game.start_run()
	game.panel.find_child("SkipTraining",true,false).pressed.emit()
	game.smoke_mode = true
	check(game.state == "playing" and game.run_active and game.preferences.tutorial_offer_seen,"skipping the first offer starts the requested expedition")
	game.show_station()
	game.start_run()
	check(game.state == "playing","the offer is not repeated after skipping")
	game.queue_free()
	await process_frame
	print("TRAINING RESULT: %d failures" % failures)
	quit(1 if failures else 0)
