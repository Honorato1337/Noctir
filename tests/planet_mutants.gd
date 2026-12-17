extends SceneTree

const NAMES = preload("res://scripts/combat/enemy_names.gd")
const FRAMES := {&"spitter": 6, &"ember": 4, &"gorilla": 4, &"mantis": 3, &"sludge": 6}
var failures := 0
var game: Node2D

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok: failures += 1

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.start_run()
	game.player.set_physics_process(false)
	for room in [1, 4, 8, 12]:
		game.room = room
		game.start_room()
		var found := {}
		for i in (24 if room == 12 else 8):
			game.spawn_enemy()
			var enemy: Node2D = game.enemies.get_child(-1)
			if enemy.mutant:
				found[enemy.mutant.species] = enemy
		var expected: Array = {1: [&"spitter", &"ember"], 4: [&"gorilla"], 8: [&"sludge", &"mantis"], 12: FRAMES.keys()}[room]
		check(found.size() == expected.size() and expected.all(func(key): return found.has(key)), "planet roster in arena %d" % (room + 1))
		game.spawn_enemy(true)
		check(game.boss_ref.mutant == null, "boss keeps original behavior")
		if room != 12:
			for key in found:
				test_attack(found[key], key)
	game.queue_free()
	await process_frame
	await process_frame
	print("PLANET MUTANTS RESULT: %d failures" % failures)
	quit(1 if failures else 0)

func test_attack(enemy: Node2D, key: StringName) -> void:
	game.director.tick(1.0)
	var sprite: AnimatedSprite2D = enemy.mutant_visual
	var frames := sprite.sprite_frames
	check(sprite.visible and sprite.animation == key and sprite.is_playing() and enemy.display_name() == NAMES.MUTANTS[key], str(key) + " sprite and name")
	var valid: bool = frames.get_frame_count(key) == FRAMES[key] and frames.get_animation_loop(key)
	for index in frames.get_frame_count(key):
		var tile: AtlasTexture = frames.get_frame_texture(key, index)
		var side := tile.atlas.get_height()
		valid = valid and tile.region == Rect2(index * side, 0, side, side) and tile.atlas.get_width() == side * FRAMES[key]
	check(valid, str(key) + " uses every frame exactly once")
	game.clear_container(game.bullets)
	game.encounters.reset()
	var origin := Vector2.ZERO
	for y in range(200, 1000, 50):
		for x in range(300, 1400, 50):
			if not game.blocked(Vector2(x, y), 128):
				origin = Vector2(x, y)
				break
		if origin != Vector2.ZERO: break
	check(origin != Vector2.ZERO, "open space for attack")
	enemy.position = origin
	var target := origin + Vector2(88, 0)
	game.player.position = target
	game.player.immunity = 0
	var hp: int = game.player.health
	enemy.shot_cd = 0
	enemy._physics_process(0.01)
	var delay: float = enemy.mutant.windup
	check(delay >= 0.5 and game.bullets.get_child_count() == 0 and game.player.health == hp, str(key) + " warns first")
	game.state = "paused"
	enemy._physics_process(2)
	enemy.update_visual()
	game.encounters._physics_process(2)
	check(enemy.mutant.windup == delay and not sprite.is_playing(), str(key) + " freezes on pause")
	game.state = "playing"
	game.player.position = origin + Vector2.UP * 80
	enemy._physics_process(delay + 0.01)
	check(game.player.health == hp and enemy.shot_cd > 0, str(key) + " can be dodged and cools down")
	match key:
		&"spitter", &"gorilla":
			var count := 3 if key == &"spitter" else 8
			var correct: bool = game.bullets.get_child_count() == count
			for i in game.bullets.get_child_count():
				var shot: Node2D = game.bullets.get_child(i)
				var angle: float = (i - 1) * 0.25 if count == 3 else i * TAU / count
				correct = correct and shot.hostile and shot.source_name == enemy.display_name() and shot.velocity.normalized().is_equal_approx(Vector2.from_angle(angle))
			check(correct, str(key) + " shoots along the warned rays")
			game.mobile_profile_override = true
			while game.bullets.get_child_count() < 119: game.shoot(origin, Vector2.RIGHT, 1, true)
			enemy.mutant._release(enemy)
			check(game.bullets.get_child_count() == 120, "mobile projectile cap")
			game.mobile_profile_override = false
		&"ember", &"sludge":
			var fields: Array = game.encounters.fields
			var cold := key == &"sludge"
			check(fields.size() == (1 if cold else 3) and fields[0].kind == ("frost" if cold else "blast"), str(key) + " creates only its own fields")
			if fields.size() != (1 if cold else 3): return
			if not cold:
				check(fields[0].warning < fields[1].warning and fields[1].warning < fields[2].warning, "chain erupts in order")
			game.player.position = target
			game.encounters._physics_process(delay - 0.02)
			check(game.player.health == hp and fields[0].age < delay, "field is harmless before activation")
			game.encounters._physics_process(0.24)
			check(game.player.last_damage.contains(enemy.display_name()), "field reports the attacker")
			check(game.player.health == hp - game.enemy_damage() and (game.encounters.movement_multiplier(target) < 1.0) == cold, "fixed field hits and only ice slows")
			enemy.hurt(99999)
			check(fields.is_empty(), "death clears fields")
		&"mantis":
			check(game.bullets.get_child_count() == 0, "no inherited Neptune volley")
			game.player.position = target
			var wall := Rect2(origin + Vector2(40, -32), Vector2(10, 64))
			game.obstacles.append(wall)
			enemy.mutant._release(enemy)
			check(game.player.health == hp, "cover blocks the slash")
			game.obstacles.erase(wall)
			enemy.mutant._release(enemy)
			check(game.player.health == hp - game.enemy_damage(), "slash hits inside the warned arc")
