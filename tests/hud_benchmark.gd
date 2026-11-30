extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.start_run()
	game.player.set_physics_process(false)
	var hud = game.get_node("UI/HUD")
	for i in 20: hud.update_game(game)
	var times: Array[int] = []
	for batch in 5:
		var start := Time.get_ticks_usec()
		for i in 500: hud.update_game(game)
		times.append(Time.get_ticks_usec()-start)
	times.sort()
	print("HUD BENCHMARK median_us_per_update=",float(times[2])/500," batches=",times)
	game.queue_free()
	await process_frame
	quit()
