extends SceneTree
var game: Node2D
var output_dir := "res://docs/media/training"
func _initialize() -> void: call_deferred("run")
func shot(name: String) -> void:
	for index in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(output_dir.path_join(name+".png")))
func run() -> void:
	if "--capture-exported" in OS.get_cmdline_user_args(): output_dir = "user://training-captures"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))
	game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.preferences.tutorial_offer_seen = false
	game.preferences.tutorial_completed = false
	game.smoke_mode = false
	game.start_run()
	game.smoke_mode = true
	await shot("01-offer")
	game.start_training()
	game.player.set_physics_process(false)
	for window_size in [Vector2i(1152,720),Vector2i(960,600)]:
		DisplayServer.window_set_size(window_size)
		for index in 6: await process_frame
		for step in [0,1,3,4,5]:
			game.training.enter_step(step)
			await shot("%dx%d-step%d" % [window_size.x,window_size.y,step+1])
	game.training.finish_training()
	await shot("12-complete")
	game.show_menu()
	await shot("13-menu")
	game.start_run(false,0,"easy","campaign",-1,true)
	game.player.set_physics_process(false)
	game.player.position = Vector2(3300,7450)
	game.configure_camera()
	await shot("14-canyon")
	game.queue_free()
	await process_frame
	quit()
