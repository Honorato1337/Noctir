extends SceneTree

var failures := 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + detail)
	if not ok: failures += 1

func reachable(game: Node2D, goal: Vector2) -> bool:
	var start := Vector2i(game.station.SPAWN / 32)
	var target := Vector2i(goal / 32)
	var visited := {start:true}
	var queue: Array[Vector2i] = [start]
	var index := 0
	while index < queue.size():
		var cell := queue[index]
		index += 1
		if cell == target: return true
		for offset in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var next: Vector2i = cell + offset
			var at := Vector2(next)*32 + Vector2(16,16)
			if not visited.has(next) and not game.station.blocked(at,13) and not game.blocked(at,13):
				visited[next] = true
				queue.append(next)
	return false

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	check(game.panel.find_children("*","Button",true,false).size() == 3, "menu has exactly three actions")
	check(game.panel.find_child("Version",true,false).text == "v0.3.3", "menu reports the actual source version")
	game.panel.find_child("StartButton",true,false).pressed.emit()
	game.player.set_physics_process(false)
	check(game.state == "station" and not game.run_active and not game.get_node("Arena").visible, "start enters a safe station, not combat")
	check(not game.get_node("UI/HUD").visible, "combat HUD is hidden immediately in the station")
	for service in game.station.SERVICES:
		check(reachable(game,service.at), "walkable route to " + service.id)
	var workshop_at: Vector2 = game.station.SERVICES[0].at
	game.player.position = workshop_at
	game.move_actor(game.player,Vector2(0,-200),13)
	check(game.player.position.y >= 333, "service counter blocks the player")
	game.player.position = workshop_at
	game.station.interact()
	check(game.state == "station_workshop", "repair robot welcomes the player")
	game.panel.find_child("CharacterWorkshop",true,false).pressed.emit()
	check(game.state == "permanent" and game.permanent_tab == "attributes", "repair robot opens functional upgrades")
	game.progression.coins = 1000
	check(game.buy_permanent(0), "robot upgrades use existing progression economy")
	game.panel.find_child("BackButton",true,false).pressed.emit()
	check(game.state == "station" and game.player.position == workshop_at, "closing a service returns to the same station location")
	game.open_station_service("shop")
	check(game.state == "station_arsenal" and is_instance_valid(game.panel.find_child("Equip_machinegun",true,false)), "arsenal offers all six classes")
	game.panel.find_child("BackButton",true,false).pressed.emit()
	game.open_station_service("bar")
	check(game.state == "station_bar" and is_instance_valid(game.panel.find_child("BackButton",true,false)), "bartender has a working conversation")
	game.panel.find_child("BackButton",true,false).pressed.emit()
	game.pause_run()
	check(game.state == "paused" and game.paused_from == "station", "station can be paused")
	game.panel.find_child("ResumeButton",true,false).pressed.emit()
	game.open_station_service("launch")
	check(game.state == "destinations" and is_instance_valid(game.panel.find_child("Destination3",true,false)), "rocket opens four illustrated destinations")
	var route := ["MARTE", "JÚPITER", "NETUNO", "NEXO"]
	var portrait_ids := ["mars", "jupiter", "neptune", "nexo"]
	for index in route.size():
		var launch: Button = game.panel.find_child("Destination%d" % index, true, false)
		var heading: Label = launch.get_parent().get_child(0)
		check(heading.text == "0%d / %s" % [index + 1, route[index]], "dock route card for " + route[index])
		var portrait: TextureRect = launch.get_parent().get_child(1)
		var expected := preload("res://scripts/destination_art.gd").portrait(portrait_ids[index])
		check(portrait.texture.get_image().get_data() == expected.get_image().get_data(), "dock portrait for " + route[index])
	game.panel.find_child("BackButton",true,false).pressed.emit()
	check(game.state == "station", "canceling departure returns to station")
	game.open_station_service("launch")
	game.panel.find_child("Destination0",true,false).pressed.emit()
	check(game.state == "difficulty", "destination comes before difficulty")
	game.panel.find_child("MediumButton",true,false).pressed.emit()
	game.player.set_physics_process(false)
	check(game.state == "playing" and game.station == null and game.pending > 0 and game.get_node("Arena").visible, "rocket launches the existing campaign and restores arena")
	game.clear_container(game.enemies)
	game.pending = 0
	game.boss_spawned = true
	game._physics_process(0.01)
	check(game.state == "cleared", "defeating the last wave enters safe collection")
	game.player.position = Vector2(250,552)
	game.player.aim = Vector2.RIGHT
	game.player.dash_cd = 0
	game.player.overdrive_time = 8
	var before: Vector2 = game.player.position
	game.player.set_physics_process(true)
	Input.action_press("dash")
	Input.action_press("right")
	Input.action_press("fire")
	await physics_frame
	await process_frame
	Input.action_release("dash")
	Input.action_release("right")
	Input.action_release("fire")
	game.player.set_physics_process(false)
	check(game.player.position.x > before.x+10 and game.player.dash_cd > 0, "dash moves and starts cooldown after the last enemy dies")
	check(game.bullets.get_child_count() == 0, "safe collection does not enable shooting")
	game.player._physics_process(0.3)
	check(game.player.dash_cd < game.player.dash_recharge-0.2, "dash recharges during collection")
	check(game.player.overdrive_time == 8, "combat buffs keep their existing frozen collection duration")
	game.pause_run()
	var cooldown: float = game.player.dash_cd
	game.player._physics_process(1)
	check(game.player.dash_cd == cooldown, "pause freezes dash cooldown")
	game.queue_free()
	await process_frame
	print("STATION RESULT: %d failures" % failures)
	quit(failures)
