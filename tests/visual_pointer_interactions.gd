extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func frames() -> void:
	for index in 5: await process_frame
func click(button: Button, double_click: bool = false) -> void:
	await frames()
	var point := button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point; motion.global_position = point
	Input.parse_input_event(motion); Input.flush_buffered_events()
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = point; event.global_position = point
		event.button_index = MOUSE_BUTTON_LEFT; event.pressed = pressed
		event.double_click = double_click
		Input.parse_input_event(event); Input.flush_buffered_events()
		await process_frame
	await frames()
func run() -> void:
	create_timer(90).timeout.connect(func(): push_error("POINTER TEST TIMEOUT"); quit(1))
	root.size = Vector2i(1152, 720)
	await process_frame
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.developer_unlocked = true
	game.developer_session.sync()
	await click(game.panel.find_child("StartButton",true,false))
	check(game.state == "station","real mouse click enters station from illustrated menu")
	if game.state != "station": game.queue_free(); quit(1); return
	game.player.set_physics_process(false)
	for key in [KEY_F1,KEY_F2,KEY_F3,KEY_F4,KEY_F5]:
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = true
		Input.parse_input_event(event)
		event = event.duplicate()
		event.pressed = false
		Input.parse_input_event(event)
	Input.flush_buffered_events()
	await frames()
	check(game.state == "station","F1–F5 do not open services remotely")
	var service_states := {"shop":"station_arsenal","upgrades":"station_workshop","bar":"station_bar","archive":"station_archive","launch":"launch_modes"}
	for service in game.station.service_points.get_children():
		game.player.position = service.position
		await frames()
		await click(game.station.use_button)
		check(game.state == service_states[service.service_id],"real mouse opens nearby service "+service.service_id)
		if game.state == "station_arsenal":
			await click(game.panel.find_child("OpenEquipmentButton",true,false))
			var arsenal = game.panel.find_child("ArsenalPanel",true,false)
			arsenal.select_slot("sidearm")
			var old: String = game.progression.sidearm
			await click(arsenal.choices.get_node("Equip_melee"))
			check(game.progression.sidearm == old,"real single click only inspects the weapon")
			await click(arsenal.choices.get_node("Equip_melee"),true)
			check(game.progression.sidearm == "melee","real double click equips the weapon without pressing Equip")
		if game.state == "station_bar":
			var before: String = game.panel.find_child("BarStory",true,false).text
			await click(game.panel.find_child("TalkButton",true,false))
			check(game.panel.find_child("BarStory",true,false).text != before,"robot conversation responds to actual click")
		var back: Button = game.panel.find_child("BackButton",true,false)
		if back != null: await click(back)
		check(game.state == "station","service back button restores station")
		if game.state != "station": game.show_station()
	game.start_run()
	game.player.set_physics_process(false)
	game.pause_run()
	await click(game.panel.find_child("MenuButton",true,false))
	check(game.state == "station" and not game.run_active,"pause action returns to station using real mouse input")
	game.queue_free()
	await process_frame
	print("POINTER INTERACTIONS RESULT: %d failures" % failures)
	quit(1 if failures else 0)
