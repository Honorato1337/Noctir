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
	check(debris_blocks, "colony debris retains its own collision, including props at the painted rim")
	check(canyon.get_node("MesaRemains").get_child_count() == 11, "mesa retains its eleven debris sprites")
	var targets_clear := true
	var targets_reachable := true
	var ores := 0
	for prop in expedition.targets.get_children():
		if game.blocked(prop.position,prop.radius): targets_clear = false
		if prop.kind == "ore":
			ores += 1
			if prop.position.y < expedition.GATE.position.y and prop.position.x < 4000: continue
		if canyon.route(start,prop.position).is_empty(): targets_reachable = false
	check(targets_clear,"all fixed targets clear of cliffs and obstacles")
	check(targets_reachable,"all pre-boss targets reachable")
	check(ores > 50,"edge deposits and optional ore fields remain plentiful")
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
