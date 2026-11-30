extends SceneTree
var game: Node2D
func _initialize() -> void: call_deferred("run")
func capture(name: String) -> void:
	for index in 5: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/"+name+".png"))
func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	await capture("visual-menu")
	game.show_station()
	game.player.set_physics_process(false)
	await capture("visual-station")
	game.developer_unlocked = true
	game.developer_session.sync()
	game.open_station_service("shop")
	await capture("visual-arsenal")
	game.show_station()
	game.open_station_service("bar")
	var previous: String = game.panel.find_child("BarStory",true,false).text
	game.panel.find_child("TalkButton",true,false).pressed.emit()
	print("INTERACTION BAR: ",game.panel.find_child("BarStory",true,false).text != previous)
	await capture("visual-bar")
	game.show_station()
	game.start_run(false,0,"medium","campaign",-1,true)
	game.player.set_physics_process(false)
	game.progression.sidearm = "original"
	game.progression.primary = "shotgun"
	game.progression.apply_to(game.player)
	game.player.position = Vector2(3350,4350)
	game.configure_camera()
	game.player.immunity = 1000
	for pair in [["medkit",Vector2(-140,-80)],["bomb",Vector2(80,-60)],["shield",Vector2(160,-70)],["mine",Vector2(-140,90)],["turret",Vector2(80,90)],["beacon",Vector2(170,90)]]:
		game.loot.drop_item(game.player.position+pair[1],pair[0])
	game.loot.slots.assign(["medkit","bomb"])
	game.deployables.inventory = "turret"
	game.get_node("UI/HUD").update_game(game)
	await capture("visual-hud")
	var hud = game.get_node("UI/HUD").visual_hud
	hud.weapon_buttons[1].mouse_entered.emit()
	await capture("visual-hud-inspection")
	hud.info_button.pressed.emit()
	await capture("visual-hud-details")
	game.pause_run()
	game.panel.find_child("MenuButton",true,false).pressed.emit()
	print("INTERACTION PAUSE TO STATION: ",game.state == "station" and not game.run_active)
	game.queue_free()
	await process_frame
	print("VISUAL REVIEW CAPTURE COMPLETE")
	quit()
