extends SceneTree

func _initialize() -> void: call_deferred("run")

func shot(name: String) -> void:
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/media/station/"+name+".png")

func run() -> void:
	DirAccess.make_dir_recursive_absolute("res://docs/media/station")
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	await shot("01-menu")
	game.show_station()
	game.player.set_physics_process(false)
	var camera: Camera2D = game.get_node("Camera2D")
	camera.limit_enabled = false
	camera.position_smoothing_enabled = false
	camera.zoom = Vector2.ONE * 0.43
	camera.position = Vector2(960,720)
	await shot("02-overview")
	for i in game.station.SERVICES.size():
		var service: Dictionary = game.station.SERVICES[i]
		game.player.position = service.at
		camera.zoom = Vector2.ONE * 1.2
		camera.position = service.robot + Vector2(0,70)
		await shot("%02d-%s" % [i+3, service.id])
	game.queue_free()
	await process_frame
	quit()
