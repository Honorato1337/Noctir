extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.start_run(false,0,"medium","campaign",-1,true)
	game.set_physics_process(false)
	game.player.set_physics_process(false)
	for index in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/canyon-gameplay.png"))
	game.set_process(false)
	game.get_node("UI/HUD").hide()
	var camera: Camera2D = game.get_node("Camera2D")
	camera.position_smoothing_enabled = false
	camera.zoom = Vector2.ONE*.075
	camera.position = Vector2(3300,4224)
	camera.reset_smoothing()
	camera.force_update_scroll()
	for index in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/canyon-overview.png"))
	for site in game.get_node("Arena").colony.SITES:
		game.player.position = site.center
		camera.zoom = Vector2.ONE
		camera.position = site.pos
		camera.reset_smoothing()
		camera.force_update_scroll()
		for index in 3: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/colony-"+site.id+".png"))
	print("CANYON PREVIEWS CAPTURED")
	game.queue_free()
	await process_frame
	quit()
