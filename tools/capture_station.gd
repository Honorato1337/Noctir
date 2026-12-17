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
	camera.zoom = Vector2.ONE * 0.60
	camera.position = Vector2(640,525)
	await shot("02-overview")
	var services: Array[Node] = game.station.service_points.get_children()
	for i in services.size():
		var service = services[i]
		game.player.position = service.position
		camera.zoom = Vector2.ONE * 1.2
		camera.position = service.position
		await shot("%02d-%s" % [i + 3, service.service_id])
	game.show_station()
	game.open_station_service("launch")
	await shot("07-destinations")
	game.show_station()
	game.open_station_service("shop")
	await shot("08-arsenal")
	game.show_station()
	game.open_station_service("upgrades")
	await shot("09-workshop")
	game.show_station()
	game.open_station_service("bar")
	game.bartender_story("talk")
	await shot("10-bartender")
	game.queue_free()
	await process_frame
	quit()
