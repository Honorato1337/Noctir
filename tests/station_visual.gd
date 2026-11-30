extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, message: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+message)
	if not ok: failures += 1
func reachable(game: Node2D, goal: Vector2) -> bool:
	var target := Vector2i(goal/32)
	var start := Vector2i(game.station.SPAWN/32)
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
	check(station.SERVICES.size() == 5,"four functional station services preserved with the new archive")
	station._process(.016)
	check(not station.prompt.visible and not station.use_button.visible,"no idle interaction text over the hub")
	for service in station.SERVICES:
		check(reachable(game,service.at),"clear route to "+service.id)
		game.player.position = service.at
		station._process(.016)
		check(station.prompt.visible and not station.use_button.disabled,"contextual interaction remains available: "+service.id)
		check(station.prompt.text.contains(game.controls.hint("interact")) and station.prompt.tooltip_text == service.hint,"mapped action and optional detail: "+service.id)
	game.player.position = station.SERVICES[0].at
	game.move_actor(game.player,Vector2(0,-200),13)
	check(game.player.position.y >= station.SOLIDS[0].end.y+13,"workbench counter collision is shared with the new layout")
	game.player.position = station.SERVICES[1].at
	station.interact()
	var equipment: Button = game.panel.find_child("OpenEquipmentButton",true,false)
	check(equipment != null and game.panel.find_child("ArmorerLine",true,false) != null,"interacting with M-8 opens the illustrated conversation")
	if equipment != null:
		equipment.pressed.emit()
		check(game.panel.find_child("ArsenalPanel",true,false) != null,"M-8 opens the existing equipment screen")
	game.show_station()
	if DisplayServer.get_name() != "headless":
		game.player.position = station.SPAWN
		game.get_node("Camera2D").zoom = Vector2.ONE*.7
		game.configure_camera()
		for frame in 4: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../station-visual-preview.png"))
	game.queue_free()
	await process_frame
	print("STATION VISUAL RESULT: %d failures" % failures)
	quit(1 if failures else 0)
