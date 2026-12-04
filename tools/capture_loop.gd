extends SceneTree
var game: Node2D
var output := "res://docs/media/loop-v4"
func _initialize() -> void: call_deferred("run")
func shot(name: String) -> void:
	if is_instance_valid(game): game.get_node("UI/HUD").update_game(game)
	for index in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(output.path_join(name+".png")))
func run() -> void:
	create_timer(180).timeout.connect(func(): quit(1))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	game = load("res://scenes/main.tscn").instantiate(); game.smoke_mode = true; root.add_child(game); game.set_physics_process(false); game.set_process(false)
	game.progression.owned_weapons.assign(["original","shotgun"]); game.progression.primary = "shotgun"; game.progression.selected_weapon = "shotgun"
	var Recipes = load("res://scripts/station/fabrication.gd")
	game.progression.blueprints.assign(Recipes.recipes().keys())
	for key in load("res://scripts/expedition/resource_catalog.gd").NAMES: game.progression.materials[key] = 100
	game.progression.lore_documents.assign(game.loot.DOCUMENTS.keys())
	game.show_station(); game.player.set_physics_process(false)
	var camera: Camera2D = game.get_node("Camera2D"); camera.limit_enabled = false; camera.position_smoothing_enabled = false; camera.zoom = Vector2.ONE*.54; camera.position = Vector2(800,560)
	await shot("01-estacao-planta")
	camera.zoom = Vector2.ONE*1.3; camera.position = Vector2(496,432)
	await shot("02-armeiro")
	camera.position = Vector2(1200,816)
	await shot("03-barman")
	for window_size in [Vector2i(1152,720),Vector2i(960,600)]:
		DisplayServer.window_set_size(window_size)
		for index in 6: await process_frame
		game.show_station(); game.open_station_service("bar")
		await shot("%d-bar" % window_size.x)
		game.show_station(); Recipes = load("res://scripts/station/fabrication_panel.gd"); Recipes.open(game,"weapon_rifle")
		await shot("%d-bancada" % window_size.x)
		game.show_station(); game.open_station_service("archive")
		await shot("%d-acervo" % window_size.x)
	game.show_station(); game.start_run(false,0,"medium","campaign",-1,true); game.player.set_physics_process(false)
	game.player.set_process(false)
	game.player.position = Vector2(3100,7120); game.configure_camera(); camera.limit_enabled = false
	for direction in [Vector2.RIGHT,Vector2.UP,Vector2.LEFT,Vector2.DOWN]:
		game.player.aim = direction; game.player.weapon_animation = .49; game.player.update_animation()
		await shot("arma-%d-%d" % [direction.x,direction.y])
	for kind in ["mine","turret","beacon"]:
		game.deployables.inventory = kind; game.deployables.place(); game.player.position.x += 96
	await shot("04-ninho-itens")
	game.expedition.dungeons.enter(0); game.player.set_physics_process(false); camera.limit_enabled = false; camera.zoom = Vector2.ONE*.28; camera.position = Vector2(512,768)
	await shot("05-dungeon")
	game.expedition.dungeons.leave(); game.show_station()
	game.queue_free(); await process_frame; await process_frame; quit()
