extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.start_run(false,0,"medium","campaign",-1,true)
	game.player.set_physics_process(false)
	var canyon = game.get_node("Arena")
	var start: Vector2 = game.player.position
	var nest: Vector2 = game.expedition.NEST_POSITION
	check(game.arena.size.x >= 3000 and game.arena.size.y >= 6000,"canyon provides a substantially larger open region")
	check(game.blocked(Vector2(110,110),13),"rectangular viewport bounds do not permit walking outside curved canyon")
	check(game.blocked(Vector2(2800,4500),13),"outer mesa outside corridor blocks actors and projectiles")
	for waypoint in [Vector2(1600,4600),Vector2(720,4600),Vector2(2480,3200),Vector2(720,1850)]:
		check(not game.blocked(waypoint,13),"branch waypoint lies on open canyon floor")
		var first: PackedVector2Array = canyon.route(start,waypoint)
		var second: PackedVector2Array = canyon.route(waypoint,nest)
		check(not first.is_empty() and not second.is_empty(),"distinct winding routes reconnect at nest")
		var safe := true
		for point in first+second:
			if game.blocked(point,13): safe = false
		check(safe,"navigation keeps branch paths outside cliffs and mesas")
	check(not canyon.route(start,game.expedition.CACHE).is_empty(),"optional cache is reachable through northern branch")
	check(canyon.route(start,game.expedition.EXIT).is_empty(),"exit cove stays sealed until objective completes")
	game.move_actor(game.player,Vector2(-2000,0),13)
	check(not canyon.terrain_blocked(game.player.position,13),"long dash sweep cannot leave organic map boundary")
	for target in game.expedition.nests:
		if target.required: target.hurt(1000)
	game.clear_container(game.enemies)
	game.expedition.tick(.016)
	check(not canyon.route(start,game.expedition.EXIT).is_empty(),"exit cove becomes reachable after gate opens")
	game.show_station()
	check(game.terrain_layout == null,"station clears experimental terrain collision cache")
	game.start_run()
	game.player.set_physics_process(false)
	check(game.terrain_layout == null,"normal arenas do not inherit canyon collisions")
	game.queue_free()
	await process_frame
	print("CANYON RESULT: %d failures" % failures)
	quit(1 if failures else 0)
