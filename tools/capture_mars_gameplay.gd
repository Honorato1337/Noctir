extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.start_run()
	game.set_physics_process(false)
	game.player.set_physics_process(false)
	game.player.position = Vector2(820, 650)
	game.player.immunity = 0
	game.player.aim = Vector2.RIGHT
	game.message = ""
	game.get_node("Camera2D").position = game.player.position
	game.get_node("Camera2D").reset_smoothing()
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/media/mars-expanded/05-gameplay.png")
	game.queue_free()
	await process_frame
	quit()
