extends SceneTree

const OUTPUT := "res://docs/media/station-npcs"
var game: Node2D

func _initialize() -> void: call_deferred("run")

func shot(name: String) -> void:
	for frame in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUTPUT.path_join(name+".png"))

func run() -> void:
	create_timer(60).timeout.connect(func(): quit(1))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.show_station()
	game.player.set_physics_process(false)
	var camera: Camera2D = game.get_node("Camera2D")
	camera.limit_enabled = false
	camera.position_smoothing_enabled = false
	camera.zoom = Vector2.ONE*.86
	camera.position = Vector2(576,398)
	await shot("estacao")
	camera.zoom = Vector2.ONE*1.25
	camera.position = Vector2(902,414)
	game.player.position = game.station.service_points.get_node("Bar").position
	await shot("bar-na-estacao")
	camera.position = Vector2(272,411)
	game.player.position = game.station.service_points.get_node("Armorer").position
	await shot("oficina-na-estacao")
	game.station.interact()
	await shot("conversa-armeiro")
	game.show_station()
	game.open_station_service("bar")
	await shot("conversa-barman")
	DisplayServer.window_set_size(Vector2i(960,600))
	await shot("conversa-barman-960")
	game.show_station()
	game.player.position = game.station.service_points.get_node("Armorer").position
	game.station.interact()
	await shot("conversa-armeiro-960")
	game.queue_free()
	await process_frame
	quit()
