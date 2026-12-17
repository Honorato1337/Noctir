extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool,text: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+text)
	if not ok: failures += 1
func run() -> void:
	create_timer(120).timeout.connect(func(): quit(1))
	var game = load("res://scenes/main.tscn").instantiate(); game.smoke_mode = true; root.add_child(game); game.set_physics_process(false)
	game.progression.crafted.assign({"map_supply":1,"mars_kit":1,"mars_salvage":1})
	game.start_run(false,0,"medium","campaign",-1,true); game.player.set_physics_process(false)
	check(game.loot.slots == ["medkit","shield"],"the Mars shield fills the next free consumable slot")
	var exp = game.expedition
	var dungeon = exp.dungeons
	var arena = game.get_node("Arena")
	var bounds: Rect2 = game.arena
	game.spawn_enemy(false,game.player.position+Vector2(160,0))
	var original_enemy = game.enemies.get_child(0); original_enemy.set_physics_process(false)
	var original_position: Vector2 = game.player.position
	check(dungeon.ENTRIES.size() == 3,"three optional branches have dungeon entries")
	check(dungeon.enter(0) and exp.in_dungeon(),"entering an optional dungeon changes the active arena")
	check(game.get_node("Arena") != arena and game.enemies.get_child_count() == 0 and original_enemy.get_parent() == dungeon.stash,"the outer arena and enemies are retained outside the active simulation")
	check(dungeon.targets.get_child_count() >= 12 and game.damage_targets().size() == dungeon.targets.get_child_count(),"dungeon mineral deposits participate in the existing projectile broad phase")
	var deposit = dungeon.targets.get_child(0)
	var foot: Vector2 = deposit.position
	var near_side := Vector2.ZERO
	for direction in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
		if not game.blocked(foot+direction*36,13) and not game.blocked(foot+direction*24,13):
			near_side = direction
			break
	check(near_side != Vector2.ZERO,"the deposit has a walkable approach")
	if near_side != Vector2.ZERO:
		game.player.position = foot+near_side*36
		game.move_actor(game.player,-near_side*12,13)
		check(game.player.position.distance_to(foot) >= 31,"an intact deposit stops the astronaut")
		deposit.hurt(999)
		game.move_actor(game.player,-near_side*12,13)
		check(game.player.position.distance_to(foot) < 31,"destroying a deposit releases its collision immediately")
	var layout = game.get_node("Arena")
	check(not layout.route(game.player.position,Vector2(512,160),46).is_empty(),"boss-sized navigation connects the elevator and final chamber")
	dungeon.tick(2.3)
	check(not dungeon.warnings.is_empty(),"dungeon waves warn before appearing")
	dungeon.tick(.8)
	check(game.enemies.get_child_count() > 0,"dungeon waves use the existing enemies")
	game.clear_container(game.enemies)
	game.player.position = Vector2(512,200); dungeon.tick(.01); dungeon.tick(1.3)
	check(dungeon.boss_started and is_instance_valid(dungeon.boss) and dungeon.boss.boss,"entering the deepest chamber starts a real miniboss")
	dungeon.boss.hurt(100000)
	for guard in game.enemies.get_children():
		if guard != dungeon.boss and not guard.is_queued_for_deletion(): guard.hurt(100000)
	await process_frame
	dungeon.tick(.01)
	check(dungeon.cleared and dungeon.completed.has(0),"defeating the guardian and its waves completes the optional encounter")
	check(game.loot.drops.filter(func(drop): return drop.type == "material" and drop.value == 16).size() == 2,"the recovery kit increases both collectible dungeon rewards")
	dungeon.leave()
	check(not exp.in_dungeon() and game.get_node("Arena") == arena and game.arena == bounds,"leaving restores the original canyon instance and bounds")
	check(original_enemy.get_parent() == game.enemies and game.player.position == original_position,"return preserves outside enemies and the entry position")
	check(not dungeon.enter(0),"the same dungeon cannot regenerate rewards repeatedly within one run")
	check(dungeon.enter(1),"another optional dungeon remains available")
	check(game.get_node("Arena").rooms[1].position.x == 224 and not game.get_node("Arena").route(game.player.position,Vector2(512,160),46).is_empty(),"mining dungeon uses a distinct connected corridor layout")
	dungeon.leave()
	check(dungeon.enter(2) and game.get_node("Arena").rooms[3].position.x == 128 and not game.get_node("Arena").route(game.player.position,Vector2(512,160),46).is_empty(),"laboratory has its own traversable plan")
	game.show_station()
	check(game.state == "station" and not is_instance_valid(game.expedition),"ending a run inside a dungeon safely releases the stored canyon")
	check(not is_instance_valid(game.active_deposit_container()) and game.loot.drops.is_empty(),"returning to the station detaches dungeon deposits and clears dropped resources")
	game.start_run(); game.player.set_physics_process(false)
	check(game.loot.slots == ["medkit",""],"the Mars shield does not change other modes")
	check(game.get_node("Arena").scene_file_path == game.arena_scenes[0].resource_path and not game.experimental_mode,"the next ordinary Loop restores a campaign arena")
	game.resource_nodes.get_child(0).hurt(999)
	game.show_station()
	check(not is_instance_valid(game.resource_nodes) and game.loot.drops.is_empty(),"returning from a campaign arena also clears deposits and drops")
	game.queue_free(); await process_frame
	print("LOOP DUNGEONS RESULT: %d failures" % failures); quit(1 if failures else 0)
