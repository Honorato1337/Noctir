extends SceneTree

var failures := 0
const TEST_PATH := "res://tmp/route-contracts.cfg"

func _initialize() -> void: call_deferred("run")

func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + detail)
	if not ok: failures += 1

func run() -> void:
	DirAccess.make_dir_recursive_absolute("res://tmp")
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.progression.save_path = TEST_PATH
	game.preferences.tutorial_offer_seen = true
	var contracts = game.contracts
	for destination in 4:
		game.show_station()
		game.progression.mission_progress.clear()
		game.smoke_mode = false
		game.start_run(false,destination*4,"medium","campaign",mini(destination*4+3,game.total_rooms()-1))
		game.smoke_mode = true
		game.player.set_physics_process(false)
		check(contracts.target == (1 if destination == 3 or contracts.kind == "superbosses" else 4), "launch draws an attainable contract before the first arena")
		# Smoke disables rewards by default; exercise the production route policy explicitly.
		contracts.enabled = true
		var previous := ""
		for attempt in 12:
			contracts.reset_run()
			if destination == 3:
				check(contracts.kind == "superbosses" and contracts.target == 1, "Nexo offers its final boss, never an impossible streak")
			else:
				check(contracts.target == (1 if contracts.kind == "superbosses" else 4), "planet route goals fit its four encounters")
				check(contracts.kind != previous, "eligible contracts do not repeat consecutively")
			previous = contracts.kind
		game.restart_current_run()
		contracts.enabled = true
		contracts.reset_run()
		check(game.station_expedition and contracts.target <= (1 if destination == 3 else 4), "restart retains route context before drawing its contract")

	game.show_station(); game.progression.mission_progress.clear()
	game.start_run()
	game.player.set_physics_process(false)
	contracts.enabled = true
	contracts.reset_run()
	check(contracts.target == contracts.GOALS[contracts.kind], "full campaign retains original goals")
	game.show_station(); game.progression.mission_progress.clear()
	game.start_run(false, 0, "medium", "endless")
	game.player.set_physics_process(false)
	contracts.enabled = true
	contracts.reset_run()
	check(contracts.target == contracts.GOALS[contracts.kind], "endless retains original goals")

	game.start_run()
	game.player.set_physics_process(false)
	contracts.enabled = true
	contracts.kind = "bosses"
	contracts.target = 2
	contracts.record("boss")
	contracts.record("death")
	check(contracts.progress == 1, "ordinary contract retains progress on death")
	contracts.kind = "survivor"
	contracts.record("death")
	check(contracts.progress == 0, "no-death contract resets its streak")
	contracts.kind = "superbosses"
	contracts.target = 1
	game.progression.save_path = "res://tmp/nonexistent-contracts-dir/profile.cfg"
	var balance: int = game.progression.space_coins
	game.smoke_mode = false
	contracts.record("superboss")
	check(contracts.completed and game.run_space_reward == 1 and game.progression.space_coins == balance, "completion stages SpaceCoin without attempting a mid-run save")
	contracts.record("death")
	check(contracts.progress == 1, "earned but unpaid contract survives subsequent death")
	game.finish(false, "Teste de pagamento pendente")
	check(not game.run_rewards.pending.is_empty() and game.progression.space_coins == balance, "failed final save retains the complete unpaid receipt")
	check(game.panel.find_child("RewardValue", true, false).text.contains("PAGAMENTO PENDENTE / +0 SPACECOIN"), "final report never presents a failed payment as paid")
	game.smoke_mode = false
	game.progression.save_path = TEST_PATH
	check(game.retry_profile_save() and contracts.completed, "pending payment retries after storage recovers")
	check(contracts.completed and not contracts.save_pending and game.run_space_reward == 1 and game.progression.space_coins == balance + 1, "successful retry grants exactly one currency unit")
	check(contracts.claim_reward() and game.progression.space_coins == balance + 1, "repeated claim cannot duplicate payment")
	var restored = load("res://scripts/core/progression.gd").new()
	restored.save_path = TEST_PATH
	restored.load_profile()
	check(restored.space_coins == balance + 1, "confirmed reward exists on disk")
	game.smoke_mode = true
	check(game.panel.find_child("RewardValue", true, false).text.contains("CONCLUÍDO / +1 SPACECOIN"), "final report includes paid contract and progress")
	game.start_run(false, 0, "easy")
	game.player.set_physics_process(false)
	check(contracts.kind.is_empty() and contracts.status_text().contains("FÁCIL"), "easy explains why no contract is offered")
	game.pause_run()
	var pause_contract: Label = game.panel.find_child("PauseList", true, false).get_child(0).get_child(1)
	check(pause_contract.text.contains("FÁCIL"), "pause shows why no contract is available in its summary list")
	game.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PATH))
	print("ROUTE CONTRACTS RESULT: %d failures" % failures)
	quit(1 if failures else 0)
