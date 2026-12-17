extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, message: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+message)
	if not ok: failures += 1
func reachable(game: Node2D, goal: Vector2) -> bool:
	var target := Vector2i(goal/32)
	var start := Vector2i(game.station.spawn.position/32)
	var queue: Array[Vector2i] = [start]
	var seen := {start:true}
	var index := 0
	while index < queue.size():
		var cell := queue[index]
		index += 1
		if cell == target: return true
		for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var next: Vector2i = cell+offset
			var at := Vector2(next)*32+Vector2(16,16)
			if not seen.has(next) and not game.station.blocked(at,13) and not game.blocked(at,13):
				seen[next] = true
				queue.append(next)
	return false
func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.show_station()
	game.player.set_physics_process(false)
	var station = game.station
	check(station.service_points.get_child_count() == 4,"four service areas are present")
	check(station.get_node("Deck") is Sprite2D and station.get_node("Rocket") is Sprite2D and station.get_node("Robots").get_child_count() == 2,
		"deck, rocket and both robots are scene nodes")
	station._process(.016)
	check(not station.prompt.visible and not station.use_button.visible,"no idle interaction text over the hub")
	for service in station.service_points.get_children():
		check(reachable(game,service.position),"clear route to "+service.service_id)
		game.player.position = service.position
		station._process(.016)
		check(station.prompt.visible and not station.use_button.disabled,"contextual interaction remains available: "+service.service_id)
		check(station.prompt.text.contains(game.controls.hint("interact")) and station.prompt.tooltip_text == service.hint,"mapped action and optional detail: "+service.service_id)
	var workbench: Area2D = station.service_points.get_node("Armorer")
	var old_position := workbench.position
	workbench.position = station.spawn.position
	game.player.position = station.spawn.position
	check(station.nearest_service() == workbench, "moving the service in the scene moves its interaction")
	workbench.position = old_position
	var counter: CollisionShape2D = station.get_node("Obstacles/WorkshopCounter")
	var old_counter_position := counter.position
	counter.position = station.spawn.position
	game.show_station()
	check(game.blocked(counter.position, 13), "moving the collision shape changes the obstacle in gameplay")
	counter.position = old_counter_position
	game.show_station()
	game.player.position = workbench.position
	game.move_actor(game.player,Vector2(0,-200),13)
	check(game.player.position.y >= station.obstacle_rects()[0].end.y+13,"workbench counter collision is shared with the new layout")
	game.player.position = station.service_points.get_node("Armorer").position
	station.interact()
	var equipment: Button = game.panel.find_child("OpenEquipmentButton",true,false)
	check(equipment != null and game.panel.find_child("OpenWorkbenchButton",true,false) != null and game.panel.find_child("ArmorerLine",true,false) != null,"interacting with the armorer opens the illustrated conversation")
	if equipment != null:
		equipment.pressed.emit()
		check(game.panel.find_child("ArsenalPanel",true,false) != null,"the armorer opens the existing equipment screen")
	game.show_station()
	if DisplayServer.get_name() != "headless":
		game.player.position = station.spawn.position
		game.get_node("Camera2D").zoom = Vector2.ONE*.7
		game.configure_camera()
		for frame in 4: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../station-visual-preview.png"))
	game.queue_free()
	await process_frame
	print("STATION VISUAL RESULT: %d failures" % failures)
	quit(1 if failures else 0)
