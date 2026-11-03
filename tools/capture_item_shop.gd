extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
	create_timer(60).timeout.connect(func(): push_error("ITEM SHOP CAPTURE TIMEOUT"); quit(1))
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.start_run()
	game.player.set_physics_process(false)
	game.player.health = 3
	game.loot.coins = 500
	game.loot.slots.assign(["",""])
	game.deployables.inventory = ""
	game.open_shop()
	for index in 2:
		game.set_resolution(index)
		for frame in 8: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/legibility-shop-"+str(index)+".png"))
	game.queue_free()
	await process_frame
	print("ITEM SHOP CAPTURES COMPLETE")
	quit()
