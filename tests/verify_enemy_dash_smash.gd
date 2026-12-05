extends SceneTree

const EnemyScene := preload("res://scenes/actors/enemy.tscn")
const DepositScene := preload("res://scripts/expedition/expedition_prop.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + detail)
	if not ok:
		failures += 1

func _spawn_ore(game: Node2D, at: Vector2) -> Node2D:
	var ore := DepositScene.new()
	ore.game = game
	ore.kind = "ore"
	ore.resource_key = "ferrite"
	ore.position = at
	game.resource_nodes.add_child(ore)
	return ore

func _spawn_nest(game: Node2D, at: Vector2) -> Node2D:
	var nest := DepositScene.new()
	nest.game = game
	nest.kind = "nest"
	nest.health = 45.0
	nest.max_health = 45.0
	nest.position = at
	game.resource_nodes.add_child(nest)
	return nest

func _find_open_prop(game: Node2D, dest: Node2D, min_hp: float = 1.0) -> Dictionary:
	for p: Dictionary in dest.props:
		if float(p.hp) < min_hp:
			continue
		var pos: Vector2 = p.pos
		if not game.arena.grow(-140).has_point(pos):
			continue
		if not game.blocked(pos - Vector2(48, 0), 16.0) and not game.blocked(pos + Vector2(48, 0), 16.0):
			return p
	return {}

func run() -> void:
	create_timer(60).timeout.connect(func(): push_error("TIMEOUT"); quit(1))
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)

	game.start_run()
	game.player.set_physics_process(false)
	game.state = "playing"
	game.clear_container(game.enemies)
	game.clear_container(game.resource_nodes)
	game.loot.drops.clear()

	var arena_node = game.get_node("Arena")
	var dest = arena_node.get_node("Destructibles")

	# 1. Non-dashing enemy must NOT break ores or destructible props
	var intact_prop := _find_open_prop(game, dest)
	check(not intact_prop.is_empty(), "found open destructible prop for non-dash check")
	var walker = EnemyScene.instantiate()
	walker.game = game
	walker.kind = 0
	walker.boss = false
	walker.speed = 200.0
	walker.position = intact_prop.pos - Vector2(28, 0)
	var walk_ore := _spawn_ore(game, intact_prop.pos - Vector2(8, 0))
	game.player.position = intact_prop.pos + Vector2(300, 0)
	game.enemies.add_child(walker)
	walker.set_physics_process(false)
	var props_before_walk: int = dest.props.size()
	walker._physics_process(0.05)
	walker._physics_process(0.05)
	check(not walk_ore.is_queued_for_deletion() and walk_ore.health == walk_ore.max_health, "non-dashing enemy never damages ore")
	check(dest.props.size() == props_before_walk and game.blocked(intact_prop.pos, 4.0), "non-dashing enemy never damages breakable scenery")
	walker.queue_free()
	walk_ore.queue_free()
	await process_frame

	# 2. Dashing Jupiter charger smashes ore (dropping loot) and breakable prop
	var prop_jup := _find_open_prop(game, dest)
	check(not prop_jup.is_empty(), "found open destructible prop for Jupiter dash check")
	var jup_ore_pos: Vector2 = prop_jup.pos - Vector2(30, 0)
	var jup_ore := _spawn_ore(game, jup_ore_pos)
	var jup = EnemyScene.instantiate()
	jup.game = game
	jup.kind = 2
	jup.boss = false
	jup.jupiter_role = 0
	jup.radius = 21.0
	jup.speed = 220.0
	jup.age = 2.0
	jup.charge_dir = Vector2.RIGHT
	jup.position = prop_jup.pos - Vector2(52, 0)
	game.player.position = prop_jup.pos + Vector2(400, 0)
	game.enemies.add_child(jup)
	jup.set_physics_process(false)
	var props_before_jup: int = dest.props.size()
	var rubble_before: int = dest.rubble.size()
	var drops_before: int = game.loot.drops.size()
	jup._physics_process(0.06)
	check(jup_ore.is_queued_for_deletion(), "Jupiter charger dash breaks ore in one hit")
	var dropped_material := false
	for drop: Dictionary in game.loot.drops.slice(drops_before):
		if str(drop.get("type", "")) == "material":
			dropped_material = true
			break
	check(dropped_material, "ore broken by enemy dash drops material loot")
	check(dest.props.size() == props_before_jup - 1 and dest.rubble.size() == rubble_before + 1, "Jupiter charger dash shatters breakable prop into rubble")
	check(not game.blocked(prop_jup.pos, 4.0), "prop shattered by enemy dash clears arena obstacle collision")
	jup.queue_free()
	await process_frame

	# 3. Dashing boss smashes heavy props and ores while leaving nests untouched
	var prop_boss := _find_open_prop(game, dest, 3.0)
	if prop_boss.is_empty():
		prop_boss = _find_open_prop(game, dest)
	check(not prop_boss.is_empty(), "found open destructible prop for boss dash check")
	var boss_ore := _spawn_ore(game, prop_boss.pos - Vector2(24, 0))
	var safe_nest := _spawn_nest(game, prop_boss.pos - Vector2(42, -26))
	var boss = EnemyScene.instantiate()
	boss.game = game
	boss.kind = 0
	boss.boss = true
	boss.radius = 32.0
	boss.speed = 120.0
	boss.age = 3.0
	boss.boss_dash_cycle = 0
	boss.boss_locked_dir = Vector2.RIGHT
	boss.position = prop_boss.pos - Vector2(46, 0)
	game.player.position = prop_boss.pos + Vector2(500, 0)
	game.enemies.add_child(boss)
	boss.set_physics_process(false)
	var props_before_boss: int = dest.props.size()
	boss._physics_process(0.06)
	check(boss.is_dashing, "boss enters dashing state during dash window")
	check(boss_ore.is_queued_for_deletion(), "boss dash smashes ore cleanly")
	check(dest.props.size() == props_before_boss - 1, "boss dash smashes heavy breakable scenery")
	check(not safe_nest.is_queued_for_deletion() and safe_nest.health == safe_nest.max_health, "enemy dash never damages nests")

	game.queue_free()
	await process_frame
	print("VERIFY ENEMY DASH SMASH RESULT: %d failures" % failures)
	quit(1 if failures else 0)
