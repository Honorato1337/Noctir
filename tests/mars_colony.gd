extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func run() -> void:
	create_timer(120).timeout.connect(func(): push_error("COLONY TIMEOUT"); quit(1))
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.start_run(false,0,"medium","campaign",-1,true)
	game.player.set_physics_process(false)
	var canyon = game.get_node("Arena")
	var expedition = game.expedition
	var start: Vector2 = game.player.position
	check(canyon.colony.SITES.size() == 9,"nine distinct human occupation landmarks")
	for site in canyon.colony.SITES:
		if site.id == "lavra":
			check(not game.blocked(site.pos, 16), "removed machinery leaves walkable floor at lavra")
		if site.id == "abrigo":
			check(not game.blocked(site.pos + Vector2(0, 16), 16), "removed machinery leaves walkable floor near the painted edge at abrigo")
		if site.id == "evacuacao": continue
		check(not game.blocked(site.center,16) and not canyon.route(start,site.center).is_empty(),"clearing and landmark approach accessible: "+site.id)
	var debris_rects: Array[Rect2] = []
	for index in canyon.colony.SITES.size():
		for spec in canyon.colony.debris_specs_for_site(canyon.colony.SITES[index], index):
			debris_rects.append(spec.world_rect)
	check(canyon.colony.solid_rects() == debris_rects, "colony registers only debris as obstacles")
	var debris_blocks := true
	for rect in debris_rects:
		if not game.obstacles.has(rect) or not game.blocked(rect.get_center(), 16):
			debris_blocks = false
	check(debris_blocks, "colony debris retains its own collision")
	check(canyon.get_node("MesaRemains").get_child_count() == 11, "mesa retains its eleven debris sprites")
	var scenery: Array[Vector2] = []
	for rect in debris_rects: scenery.append(rect.get_center())
	for group in ["MesaRemains", "PropsManuais"]:
		for sprite in canyon.get_node(group).get_children():
			scenery.append(sprite.position)
	var grounded := true
	for point in scenery:
		if canyon.terrain_blocked(point, 36): grounded = false
	check(grounded, "Scenery rests on the painted floor, clear of the abyss")
	var markers = expedition.REQUIRED + expedition.OPTIONAL + expedition.FORKS + expedition.dungeons.ENTRIES
	var lanes_clear := true
	var grouped := true
	var targets_clear := true
	var targets_reachable := true
	var ores := 0
	for prop in expedition.targets.get_children():
		if game.blocked(prop.position,prop.radius): targets_clear = false
		if prop.kind == "ore":
			ores += 1
			var point: Vector2 = prop.position
			if point.y <= expedition.GATE.end.y or absf(point.x - expedition.EXIT.x) < 150: lanes_clear = false
			for marker in markers:
				if point.distance_to(marker) < 120: lanes_clear = false
			for decoration in scenery:
				if point.distance_to(decoration) < 80: lanes_clear = false
			var neighbors := 0
			for other in canyon.ore_positions:
				if other == point: continue
				if point.distance_to(other) < 76: grouped = false
				if point.distance_to(other) <= 112: neighbors += 1
			if not canyon.ore_positions.has(point) or neighbors == 0: grouped = false
		if canyon.route(start,prop.position).is_empty(): targets_reachable = false
	check(targets_clear,"all fixed targets clear of cliffs and obstacles")
	check(targets_reachable,"all pre-boss targets reachable")
	check(ores == 119 and grouped, "All 119 deposits form distinct seams without isolated rocks")
	check(lanes_clear, "Ore leaves the main lane, boss, scenery, nests and forks clear")
	check(canyon.route(start,expedition.EXIT).is_empty(),"human ruins cannot bypass closed boss gate")
	for nest in expedition.nests:
		if nest.required: nest.hurt(1000)
	game.clear_container(game.enemies)
	expedition.warnings.clear()
	expedition.tick(.01)
	check(not canyon.route(start,expedition.EXIT,46).is_empty(),"boss-sized navigation connects final platform after unlock")
	game.pause_run()
	game.panel.find_child("MenuButton",true,false).pressed.emit()
	check(game.state == "station" and not game.run_active and not is_instance_valid(game.expedition),"pause returns to station and removes colony expedition")
	game.start_run()
	game.player.set_physics_process(false)
	check(game.terrain_layout == null and game.pending == 36,"normal campaign remains isolated from colony geometry")
	game.queue_free()
	await process_frame
	print("MARS COLONY RESULT: %d failures / %d ore deposits" % [failures,ores])
	quit(1 if failures else 0)
