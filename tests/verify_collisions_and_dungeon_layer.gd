extends SceneTree

var failures := 0


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, label: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok:
		failures += 1


func run() -> void:
	create_timer(120).timeout.connect(func(): push_error("TIMEOUT"); quit(1))
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)

	# 1-4. Marte Experimental: camada da entrada da dungeon, marcadores, minerios, ninhos e destrocos
	game.start_run(false, 0, "medium", "campaign", -1, true)
	game.player.set_physics_process(false)
	var exp = game.expedition
	var dungeon = exp.dungeons
	var canyon = game.get_node("Arena")

	check(not dungeon.entry_markers.is_empty(), "dungeon entry markers exist")
	for marker: Node2D in dungeon.entry_markers:
		check(marker.z_index == -1 and not marker.z_as_relative and marker.z_index < game.player.z_index, "dungeon entrance renders below player")

	var ground_markers_ok := true
	for child in exp.get_children():
		if "kind" in child and child.kind in ["fork", "exit"]:
			if child.z_index != -1 or child.z_as_relative:
				ground_markers_ok = false
	check(ground_markers_ok, "expedition fork and exit markers render below player")

	game.spawn_enemy(false, game.player.position + Vector2(180, 0))
	var mob: Node2D = game.enemies.get_child(0)
	mob.set_physics_process(false)

	# Testar colisao de jogador e monstro com minerio intacto e apos quebrar
	var ore: Node2D = null
	for prop in exp.targets.get_children():
		if prop.kind == "ore":
			ore = prop
			break
	check(ore != null, "found Mars Experimental ore")
	if ore != null:
		var ore_pos: Vector2 = ore.position
		var reach: float = mob.radius + ore.radius
		mob.position = ore_pos + Vector2(-reach - 8.0, 0.0)
		game.move_actor(mob, Vector2(20.0, 0.0), mob.radius)
		check(mob.position.distance_to(ore_pos) >= reach - 0.5, "monster blocked by intact ore")
		game.player.position = ore_pos + Vector2(-(13.0 + ore.radius) - 8.0, 0.0)
		game.move_actor(game.player, Vector2(20.0, 0.0), 13.0)
		check(game.player.position.distance_to(ore_pos) >= (13.0 + ore.radius) - 0.5, "player blocked by intact ore")
		ore.hurt(999.0)
		await process_frame
		game.move_actor(mob, Vector2(16.0, 0.0), mob.radius)
		check(mob.position.distance_to(ore_pos) < reach - 2.0, "destroying ore unblocks monster")

	# Testar colisao de jogador e monstro com ninho intacto e apos quebrar
	var nest: Node2D = exp.nests[1]
	var nest_pos: Vector2 = nest.position
	var nest_reach: float = mob.radius + nest.radius
	mob.position = nest_pos + Vector2(-nest_reach - 8.0, 0.0)
	game.move_actor(mob, Vector2(24.0, 0.0), mob.radius)
	check(mob.position.distance_to(nest_pos) >= nest_reach - 0.5, "monster blocked by intact nest")
	game.player.position = nest_pos + Vector2(-(13.0 + nest.radius) - 8.0, 0.0)
	game.move_actor(game.player, Vector2(24.0, 0.0), 13.0)
	check(game.player.position.distance_to(nest_pos) >= (13.0 + nest.radius) - 0.5, "player blocked by intact nest")
	nest.hurt(999.0)
	await process_frame
	game.move_actor(mob, Vector2(18.0, 0.0), mob.radius)
	check(mob.position.distance_to(nest_pos) < nest_reach - 2.0, "destroying nest unblocks monster")

	# Testar destrocos solidos do mars_colony em game.obstacles + conectividade A*
	var debris_rect := Rect2()
	for s_idx in canyon.colony.SITES.size():
		var specs: Array = canyon.colony.debris_specs_for_site(canyon.colony.SITES[s_idx], s_idx)
		if not specs.is_empty():
			debris_rect = specs[0].world_rect
			break
	check(debris_rect.size.x > 0.0 and game.obstacles.has(debris_rect), "mars_colony debris hitbox registered in game.obstacles")
	if debris_rect.size.x > 0.0:
		var edge_x: float = debris_rect.position.x
		var cy: float = debris_rect.get_center().y
		game.player.position = Vector2(edge_x - 20.0, cy)
		game.move_actor(game.player, Vector2(24.0, 0.0), 13.0)
		check(game.player.position.x <= edge_x - 13.0 + 0.5, "player blocked by Mars debris")
		mob.position = Vector2(edge_x - mob.radius - 6.0, cy)
		game.move_actor(mob, Vector2(24.0, 0.0), mob.radius)
		check(mob.position.x <= edge_x - mob.radius + 0.5, "monster blocked by Mars debris")

	var all_nests_reachable := true
	for n in exp.nests:
		if is_instance_valid(n) and not n.is_queued_for_deletion() and canyon.route(game.player.position, n.position).is_empty():
			all_nests_reachable = false
	var entries_reachable := true
	for e_pt: Vector2 in dungeon.ENTRIES:
		if canyon.route(game.player.position, e_pt).is_empty():
			entries_reachable = false
	check(all_nests_reachable and entries_reachable, "all 20 nests and 3 dungeon entries remain reachable")

	# 6. Dungeon de esgoto: minerios e pilares bloqueiam jogador e monstros
	check(dungeon.enter(0) and exp.in_dungeon(), "entered sewer dungeon")
	var d_ore: Node2D = dungeon.targets.get_child(0)
	game.spawn_enemy(false, d_ore.position - Vector2(60, 0))
	var d_mob: Node2D = game.enemies.get_child(0)
	d_mob.set_physics_process(false)
	var d_reach: float = d_mob.radius + d_ore.radius
	d_mob.position = d_ore.position + Vector2(-d_reach - 8.0, 0.0)
	game.move_actor(d_mob, Vector2(20.0, 0.0), d_mob.radius)
	check(d_mob.position.distance_to(d_ore.position) >= d_reach - 0.5, "monster blocked by dungeon ore")
	var d_pillar: Rect2 = game.obstacles[0]
	d_mob.position = Vector2(d_pillar.position.x - d_mob.radius - 6.0, d_pillar.get_center().y)
	game.move_actor(d_mob, Vector2(20.0, 0.0), d_mob.radius)
	check(d_mob.position.x <= d_pillar.position.x - d_mob.radius + 0.5, "monster blocked by sewer pillar")

	# 5. Arena classica: props de TilesDecoracao em game.obstacles bloqueiam jogador e monstros
	game.start_run(false, 0, "medium", "campaign", -1, false)
	game.player.set_physics_process(false)
	var classic_arena = game.get_node("Arena")
	check(not classic_arena.decor_obstacles.is_empty(), "classic arena registers solid TilesDecoracao obstacles")
	if not classic_arena.decor_obstacles.is_empty():
		var prop_rect: Rect2 = classic_arena.decor_obstacles[0]
		game.spawn_enemy(false, Vector2(prop_rect.position.x - 30.0, prop_rect.get_center().y))
		var c_mob: Node2D = game.enemies.get_child(0)
		c_mob.set_physics_process(false)
		c_mob.position = Vector2(prop_rect.position.x - c_mob.radius - 6.0, prop_rect.get_center().y)
		game.move_actor(c_mob, Vector2(24.0, 0.0), c_mob.radius)
		check(c_mob.position.x <= prop_rect.position.x - c_mob.radius + 0.5, "monster blocked by classic arena decor prop")
		game.player.position = Vector2(prop_rect.position.x - 19.0, prop_rect.get_center().y)
		game.move_actor(game.player, Vector2(24.0, 0.0), 13.0)
		check(game.player.position.x <= prop_rect.position.x - 13.0 + 0.5, "player blocked by classic arena decor prop")

	game.queue_free()
	await process_frame
	print("COLLISION AND DUNGEON LAYER RESULT: %d failures" % failures)
	quit(1 if failures else 0)
