extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func check_mars_piranha(game: Node2D, context: String, origin: Vector2) -> void:
	for index in 4:
		game.spawn_enemy()
	var piranha = game.enemies.get_child(-1)
	var original = game.enemies.get_child(-2)
	check(not original.mars_piranha and piranha.mars_piranha, context + " mixes piranhas with the original Mars enemies")
	check(piranha.mars_visual.visible and piranha.mars_visual.is_playing()
		and piranha.mars_visual.sprite_frames.get_frame_count(&"walk") == 3, context + " plays the three authored piranha frames")
	check(piranha.display_name() == "PIRANHA MARCIANA", context + " displays the piranha name")
	game.spawn_enemy(true)
	check(not game.boss_ref.mars_piranha, context + " retains the Mars boss")
	check_piranha_bite(game, piranha, context, origin)

func check_piranha_bite(game: Node2D, piranha: Node2D, context: String, origin: Vector2) -> void:
	piranha.set_physics_process(false)
	piranha.position = origin
	game.player.position = origin - Vector2(78, 0)
	piranha.update_visual()
	check(not piranha.mars_visual.flip_h, context + " faces left with the authored sprite")
	game.player.position = origin + Vector2(78, 0)
	piranha.update_visual()
	check(piranha.mars_visual.flip_h, context + " faces right with the mirrored sprite")
	game.player.immunity = 0.0
	var health_before: int = game.player.health

	piranha._physics_process(0.01)
	check(piranha.position == origin and game.player.health == health_before, context + " warns before lunging")
	var windup_time: float = piranha.piranha_bite_time
	game.state = "paused"
	piranha._physics_process(0.4)
	check(piranha.piranha_bite_time == windup_time, context + " freezes the bite warning during pause")
	game.state = "playing"
	piranha._physics_process(0.34)
	piranha._physics_process(0.14)
	check(piranha.position.x > origin.x + 40.0 and game.player.health == health_before - game.enemy_damage(),
		context + " lunges and deals bite damage on contact")
	var bite_position: Vector2 = piranha.position
	game.player.immunity = 0.0
	piranha._physics_process(0.20)
	check(piranha.position == bite_position and game.player.health == health_before - game.enemy_damage(),
		context + " recovers without dealing damage again")

	game.player.position = origin + Vector2(0, 190)
	piranha._physics_process(0.85)
	piranha.position = origin
	game.player.position = origin + Vector2(78, 0)
	piranha._physics_process(0.01)
	game.player.position = origin + Vector2(-25, 78)
	piranha.update_visual()
	check(piranha.mars_visual.flip_h, context + " faces the warned direction during windup")
	piranha._physics_process(0.34)
	piranha.update_visual()
	check(piranha.mars_visual.flip_h, context + " faces the lunge direction")
	piranha._physics_process(0.24)
	check(piranha.position.distance_to(origin) <= piranha.PIRANHA_TRIGGER_DISTANCE + 0.01,
		context + " lunge stops within the telegraphed distance")
	check(piranha.position.x > origin.x + 40.0 and game.player.health == health_before - game.enemy_damage(),
		context + " keeps the warned direction so the player can dodge")

	game.player.position = origin + Vector2(0, 190)
	piranha._physics_process(0.85)
	piranha.position = origin
	game.player.position = origin + Vector2(78, 0)
	piranha._physics_process(0.01)
	var wall := Rect2(origin + Vector2(36, -65), Vector2(8, 130))
	game.obstacles.append(wall)
	piranha._physics_process(0.34)
	piranha._physics_process(0.24)
	check(piranha.position.x < wall.position.x and game.player.health == health_before - game.enemy_damage(),
		context + " stops the lunge at walls")
	game.obstacles.erase(wall)

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.start_run()
	game.player.set_physics_process(false)
	check_mars_piranha(game, "Mars campaign", Vector2(960, 680))
	game.start_run(false, 0, "medium", "campaign", -1, true)
	game.player.set_physics_process(false)
	check_mars_piranha(game, "Mars Experimental", Vector2(1600, 5500))
	game.start_run(false, 4)
	game.player.set_physics_process(false)
	game.room = 4
	game.start_room()
	for index in 4:
		game.spawn_enemy()
	var mob = game.enemies.get_child(-1)
	check(not mob.mars_piranha, "Jupiter retains its own roster")
	mob.set_physics_process(false)
	mob.jupiter_role = 1
	mob.update_visual()
	check(mob.jupiter_visual.visible and mob.jupiter_visual.animation == &"idle", "Jupiter mob uses authored idle sprite")
	mob.shot_cd = 0
	mob.tick_jupiter_mob(.01,Vector2.RIGHT)
	mob.update_visual()
	check(mob.jupiter_visual.animation == &"attack" and mob.jupiter_visual.frame == 0, "Jupiter opens during attack windup")
	mob.tick_jupiter_mob(.8,Vector2.RIGHT)
	mob.update_visual()
	check(mob.jupiter_visual.frame == 1 and game.bullets.get_child_count() > 0, "release sprite coincides with projectiles")
	mob.attack_visual_time = 0
	mob.update_visual()
	check(mob.jupiter_visual.animation == &"idle", "Jupiter returns to closed idle after firing")
	game.room = 12
	game.start_room()
	game.spawn_enemy(true)
	var boss = game.boss_ref
	boss.set_physics_process(false)
	boss.update_visual()
	check(boss.final_visual.visible and boss.final_visual.sprite_frames.get_frame_count(&"walk") == 17, "final enemy uses all seventeen authored frames")
	boss.age = 2.1
	boss._physics_process(.01)
	boss.update_visual()
	check(boss.final_dashing and absf(boss.final_visual.rotation) > .01 and boss.rotation == 0, "dash rotates visual without rotating actor or warning geometry")
	var angle: float = boss.final_rotation
	game.state = "paused"
	boss._physics_process(1)
	boss.update_visual()
	check(boss.final_rotation == angle and not boss.final_visual.is_playing(), "pause freezes final boss animation and rotation")
	game.state = "playing"
	boss.age = 0
	boss.final_spin_time = 0
	boss._physics_process(.5)
	check(is_zero_approx(boss.final_rotation), "boss settles upright between actions")
	boss.super_attack_index = 0
	boss.fire_super_attack()
	check(boss.final_spin_time > 0, "radial attack starts a short spin")
	boss.final_spin_time = 0
	boss.super_attack_index = 1
	boss.fire_super_attack()
	check(boss.final_spin_time == 0, "aimed attack retains normal pose")
	if "--preview" in OS.get_cmdline_user_args():
		var preview_mob = load("res://scenes/actors/enemy.tscn").instantiate()
		preview_mob.game = game
		preview_mob.kind = 2
		preview_mob.jupiter_role = 1
		preview_mob.position = game.player.position+Vector2(-100,0)
		game.enemies.add_child(preview_mob)
		preview_mob.set_physics_process(false)
		preview_mob.attack_visual_time = .3
		preview_mob.update_visual()
		boss.position = game.player.position+Vector2(150,0)
		boss.final_rotation = PI/4
		boss.update_visual()
		game.player.immunity = 999
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/final-sprite-preview.png")
	game.queue_free()
	await process_frame
	quit(failures)
