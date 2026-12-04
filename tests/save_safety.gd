extends SceneTree

const Profile = preload("res://scripts/core/progression.gd")
var failures := 0
var base := ""

func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + detail)
	if not ok: failures += 1

func write_text(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()

func fresh(path: String) -> RefCounted:
	var profile = Profile.new()
	profile.save_path = path
	return profile

func run() -> void:
	create_timer(45).timeout.connect(func(): push_error("SAVE SAFETY TIMEOUT"); quit(1))
	base = "res://tmp/save-safety-%d/" % Time.get_ticks_usec()
	DirAccess.make_dir_recursive_absolute(base)
	var path := base + "profile.cfg"
	var profile = fresh(path)
	check(profile.load_profile() == ERR_FILE_NOT_FOUND and not profile.store.temporary, "first launch permits a new profile")
	for amount in [10, 20, 30]:
		profile.coins = amount
		check(profile.save_profile() == OK, "versioned profile writes and validates")
	var backup1 = fresh(path + ".bak1")
	var backup2 = fresh(path + ".bak2")
	check(backup1.load_profile() == OK and backup1.coins == 20, "first backup retains previous confirmed state")
	check(backup2.load_profile() == OK and backup2.coins == 10, "second backup retains older confirmed state")
	profile.save_profile()
	var unchanged_backup = fresh(path + ".bak2")
	check(unchanged_backup.load_profile() == OK and unchanged_backup.coins == 10, "saving unchanged state preserves useful backup history")
	var text := FileAccess.get_file_as_string(path)
	write_text(path, text.replace("coins=30", "coins=900"))
	var recovered = fresh(path)
	check(recovered.load_profile() == OK and recovered.coins == 20 and not recovered.store.notice.is_empty(), "checksum mismatch recovers latest valid backup")
	check(FileAccess.get_file_as_string(path + ".invalid.cfg").contains("coins=900"), "damaged original is preserved before repair")
	check(recovered.store.inspect(path).error == OK, "recovery repairs primary with a validated profile")
	write_text(path, "[wallet]\ncoins=")
	write_text(path + ".bak1", "broken")
	var fallback = fresh(path)
	check(fallback.load_profile() == OK and fallback.coins == 10, "truncated primary and invalid first backup recover second backup")

	var invalid_path := base + "unrecoverable.cfg"
	write_text(invalid_path, "[unrelated]\nvalue=1\n")
	var original_hash := FileAccess.get_sha256(invalid_path)
	var temporary = fresh(invalid_path)
	check(temporary.load_profile() != OK and temporary.store.temporary, "unrecognized profile offers a protected temporary session")
	temporary.coins = 500
	check(not temporary.buy(0) and temporary.coins == 500, "temporary session cannot confirm permanent purchases")
	check(temporary.save_profile() != OK and FileAccess.get_sha256(invalid_path) == original_hash, "temporary session never replaces original with a blank profile")

	var future_path := base + "future.cfg"
	write_text(future_path, "[meta]\nversion=99\n[wallet]\ncoins=500\n")
	var old_backup = fresh(future_path + ".bak1")
	old_backup.coins = 10
	old_backup.save_profile()
	var future = fresh(future_path)
	var future_hash := FileAccess.get_sha256(future_path)
	check(future.load_profile() == ERR_UNAVAILABLE and future.store.temporary and future.coins == 0, "future format is not downgraded through an older backup")
	check(future.save_profile() != OK and FileAccess.get_sha256(future_path) == future_hash, "future profile remains byte-for-byte intact")

	var legacy_path := base + "legacy.cfg"
	write_text(legacy_path, "[wallet]\ncoins=123\nspace_coins=7\n[upgrades]\ndamage=2\n")
	var legacy_hash := FileAccess.get_sha256(legacy_path)
	var migrated = fresh(legacy_path)
	check(migrated.load_profile() == OK and migrated.coins == 123 and migrated.space_coins == 7 and migrated.levels.damage == 2, "legacy profile migrates without losing progress")
	check(FileAccess.get_sha256(legacy_path + ".pre-v1.cfg") == legacy_hash and migrated.store.inspect(legacy_path).version == Profile.Store.VERSION, "migration preserves exact legacy source and writes current format")
	var v1_path := base+"version-one.cfg"
	var v1 := ConfigFile.new(); v1.set_value("wallet","coins",77); v1.set_value("meta","version",1); v1.set_value("meta","checksum",v1.encode_to_text().sha256_text()); v1.save(v1_path)
	var v1_hash := FileAccess.get_sha256(v1_path)
	var previous_format = fresh(v1_path)
	check(previous_format.load_profile() == OK and previous_format.coins == 77 and previous_format.blueprints.is_empty() and FileAccess.get_sha256(v1_path) == v1_hash,"version 1 is checked and read without changing its data before a confirmed save")

	var failure_path := base + "missing/profile.cfg"
	var pending = fresh(failure_path)
	pending.coins = 10
	pending.remainder = 90
	check(pending.award_score(120) == 0 and pending.coins == 10 and pending.remainder == 90 and pending.pending_score_points == 120, "failed score payment queues points and rolls back wallet and remainder")
	pending.retry_score_reward()
	check(pending.pending_score_points == 120, "repeated failed retry cannot multiply queued points")
	pending.save_path = base + "repaired.cfg"
	check(pending.retry_score_reward() == 2 and pending.coins == 12 and pending.remainder == 10 and pending.pending_score_points == 0, "recovered storage confirms exact pending reward and remainder")
	check(pending.retry_score_reward() == 0 and pending.coins == 12, "confirmed score payment is idempotent")
	var diagnostic := ConfigFile.new()
	diagnostic.load(pending.save_path + ".diagnostic.cfg")
	check(diagnostic.get_section_keys("save").size() == 4 and not FileAccess.get_file_as_string(pending.save_path + ".diagnostic.cfg").contains("res://"), "diagnostic contains only format, engine, error and session flag")
	var blocked_path := base + "blocked-backup.cfg"
	var blocked = fresh(blocked_path)
	blocked.coins = 100
	blocked.save_profile()
	var confirmed_hash := FileAccess.get_sha256(blocked_path)
	DirAccess.make_dir_absolute(blocked_path + ".bak1")
	check(not blocked.buy(0) and blocked.coins == 100 and blocked.levels.health == 0, "backup rotation failure rolls back purchase")
	check(FileAccess.get_sha256(blocked_path) == confirmed_hash, "backup rotation failure leaves confirmed primary unchanged")

	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.progression.save_path = failure_path
	game.start_run()
	game.player.set_physics_process(false)
	game.smoke_mode = false
	game.score = 400
	game.quit_game()
	check(not game.run_active and game.state == "paused" and game.save_status.exit_dialog.visible and is_instance_valid(game.player), "exit closes the Loop and preserves a failed receipt behind confirmation")
	check(not game.save_status.indicator.visible,"failed autosaves do not show the confirmation helmet")
	var pause_buttons: Array[Node] = game.panel.find_children("*","Button",true,false)
	check(not pause_buttons.any(func(button): return button.text in ["TENTAR SALVAR","PASTA DO SAVE"]),"pause has no manual save controls")
	game.save_status.exit_dialog.hide()
	game.save_status.exit_dialog.canceled.emit()
	check(not game.run_active and game.state == "station", "canceling exit resumes the station without a mid-run checkpoint")
	game.bank_run_score()
	check(game.run_rewards.pending.get("coins",0) == 2, "canceling exit cannot duplicate the half-Coins receipt")
	game.progression.save_path = base + "game.cfg"
	check(game.retry_profile_save() and game.progression.coins == 2 and game.run_reward == 2, "automatic save confirms the exact queued receipt")
	check(game.save_status.indicator.visible,"a confirmed profile write starts the helmet animation")
	game.score = 220
	game.settle_run()
	check(game.progression.coins == 2 and game.progression.remainder == 0, "a closed Loop cannot credit later mutations of its score")
	game.smoke_mode = true
	game.queue_free()
	await process_frame
	print("SAVE SAFETY RESULT: %d failures" % failures)
	quit(1 if failures else 0)
