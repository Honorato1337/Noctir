extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func check_painted_border(canyon: Node2D) -> void:
	var floor_layer := canyon.get_node("TilesDualGrid") as TileMapLayer
	var atlas := floor_layer.tile_set.get_source(0) as TileSetAtlasSource
	var image := atlas.texture.get_image()
	var tile_size := Vector2(floor_layer.tile_set.tile_size)
	var transparent_samples := 0
	var solid_samples := 0
	var mismatches := 0
	for cell in floor_layer.get_used_cells():
		var coords := floor_layer.get_cell_atlas_coords(cell)
		if coords == Vector2i(3, 3):
			continue
		var region := atlas.get_tile_texture_region(coords)
		var origin := floor_layer.map_to_local(cell) - tile_size * 0.5
		for y in range(2, region.size.y, 5):
			for x in range(2, region.size.x, 5):
				var outside := image.get_pixelv(region.position + Vector2i(x, y)).a <= 0.5
				var point := floor_layer.to_global(origin + Vector2(x + 0.5, y + 0.5))
				if outside:
					transparent_samples += 1
				else:
					solid_samples += 1
				if canyon.terrain_blocked(point, 0.0) != outside:
					mismatches += 1
	check(transparent_samples > 0 and solid_samples > 0 and mismatches == 0,
		"collision follows opaque and transparent pixels on the painted rim (%d mismatches)" % mismatches)

func check_floor_edits(game: Node2D, canyon: Node2D) -> void:
	var logic := canyon.get_node("MapaLogico") as TileMapLayer
	var floor_layer := canyon.get_node("TilesDualGrid") as TileMapLayer
	var shelter_tile := Vector2i(20, 138)
	var shelter_floor := floor_layer.to_global(floor_layer.map_to_local(shelter_tile))
	check(floor_layer.get_cell_atlas_coords(shelter_tile) == Vector2i(3, 3)
		and not game.blocked(shelter_floor, 13.0), "the restored floor tile at the shelter is walkable")
	var spawn: Vector2 = game.player.position
	game.player.position = shelter_floor - Vector2(24, 0)
	game.move_actor(game.player, Vector2(48, 0), 13.0)
	check(game.player.position.x >= shelter_floor.x + 22.0, "player crosses the former invisible wall")
	game.player.position = spawn

	var added_cell := logic.get_used_rect().position - Vector2i.ONE
	var added_floor := logic.to_global(logic.map_to_local(added_cell))
	check(canyon.terrain_blocked(added_floor, 0.0), "unpainted exterior starts blocked")
	logic.set_cell(added_cell, 0, Vector2i.ZERO)
	floor_layer.rebuild_from_logic()
	check(not canyon.terrain_blocked(added_floor, 0.0), "painted floor is immediately walkable")
	logic.erase_cell(added_cell)
	floor_layer.rebuild_from_logic()
	check(canyon.terrain_blocked(added_floor, 0.0), "erasing floor restores exterior collision")

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.start_run(false,0,"medium","campaign",-1,true)
	game.player.set_physics_process(false)
	var canyon = game.get_node("Arena")
	check_painted_border(canyon)
	check_floor_edits(game, canyon)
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
	check(not canyon.terrain_blocked(game.player.position,13),"long dash sweep cannot leave the painted map boundary")
	check(canyon.terrain_blocked(game.player.position + Vector2(-16, 0),13),
		"the dash stops at the collision along the painted cliff")
	for target in game.expedition.nests:
		if target.required: target.hurt(1000)
	game.clear_container(game.enemies)
	game.expedition.tick(.016)
	check(not canyon.route(start,game.expedition.EXIT).is_empty(),"exit cove becomes reachable after gate opens")
	var north_floor := Vector2(1584, -16)
	for x in range(1088, 2112, 8):
		var candidate := Vector2(x, -16)
		if not game.blocked(candidate, 13):
			north_floor = candidate
			break
	game.player.position = north_floor + Vector2(0, 40)
	game.move_actor(game.player, Vector2(0, -40), 13)
	check(game.player.position.y < 0, "the old rectangular arena limit no longer blocks painted northern floor")
	game.show_station()
	check(game.terrain_layout == null,"station clears experimental terrain collision cache")
	game.start_run()
	game.player.set_physics_process(false)
	check(game.terrain_layout == null,"normal arenas do not inherit canyon collisions")
	game.queue_free()
	await process_frame
	print("CANYON RESULT: %d failures" % failures)
	quit(1 if failures else 0)
