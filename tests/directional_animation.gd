extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func run() -> void:
	create_timer(90).timeout.connect(func(): push_error("DIRECTIONAL ANIMATION TIMEOUT"); quit(1))
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.progression.selected_skin = "astronaut"
	game.start_run()
	var player = game.player
	player.set_physics_process(false)
	var origin: Vector2 = player.position
	var anchor: Vector2 = player.visual.position
	game.controls.touch_move = Vector2.UP
	player.update_animation()
	check(player.visual.animation == &"walk_back" and not player.visual.flip_h,"upward movement uses the back walking cycle")
	var directions: SpriteFrames = player.visual.sprite_frames
	var aligned := true
	var unique := {}
	for anim: StringName in [&"walk_back", &"walk_side", &"walk"]:
		for index in directions.get_frame_count(anim):
			var image := directions.get_frame_texture(anim, index).get_image()
			var used := image.get_used_rect()
			aligned = aligned and image.get_size() == Vector2i(32, 32) and used.end.y == 30 and used.size.y >= 25
			for py in range(26, 32):
				for px in range(32):
					if image.get_pixel(px, py).is_equal_approx(Color(235.0 / 255.0, 86.0 / 255.0, 75.0 / 255.0, 1.0)):
						aligned = false
			unique[Marshalls.raw_to_base64(image.save_png_to_buffer())] = true
	check(aligned and unique.size() >= 9,"directional cycles have distinct steps on uniform 32x32 grid without baked orange shadow")
	var shadow: Sprite2D = player.ground_shadow
	var shadow_img := shadow.texture.get_image() if is_instance_valid(shadow) and shadow.texture != null else null
	check(is_instance_valid(shadow) and shadow.get_index() < player.visual.get_index() and shadow.material == null and shadow_img != null and shadow_img.get_pixel(0, 0).a == 0.0,"player renders clean alpha-blended pixel shadow without MUL black box")
	player.velocity = Vector2(280, 0)
	game.controls.touch_move = Vector2.RIGHT
	player.update_animation()
	check(is_zero_approx(shadow.rotation),"ground shadow stays level on floor while sprite tilts")
	var lighting = preload("res://scripts/world/arena_lighting.gd").new()
	lighting.visible = true
	lighting.light_sources.append(player.position + Vector2(-80, 0))
	game.add_child(lighting)
	game.set_meta("active_lighting", lighting)
	player.update_animation()
	check(shadow.position.x > 0.5,"ground shadow casts away from nearby light source")
	lighting.queue_free()
	game.remove_meta("active_lighting")
	player.dash_time = 0.2
	player.dash_dir = Vector2.RIGHT
	player.update_animation()
	check(shadow.modulate.a < 0.8,"ground shadow softens during dash")
	player.dash_time = 0.0
	player.velocity = Vector2.ZERO
	game.controls.touch_move = Vector2.ZERO
	player.aim = Vector2.UP
	player.update_animation()
	check(player.visual.animation == &"idle_back" and player.weapon.z_index < 0,"idle retains the upward view with weapon behind the helmet")
	game.controls.touch_move = Vector2.LEFT
	player.update_animation()
	check(player.visual.animation == &"walk_side" and not player.visual.flip_h,"leftward movement plays native left-facing side cycle")
	game.controls.touch_move = Vector2.RIGHT
	player.update_animation()
	check(player.visual.animation == &"walk_side" and player.visual.flip_h,"rightward movement flips the left-facing side cycle on X axis")
	game.controls.touch_move = Vector2.DOWN
	player.update_animation()
	check(player.visual.animation == &"walk" and not player.visual.flip_h,"downward movement plays front cycle unmirrored")
	game.controls.touch_move = Vector2.ZERO
	player.aim = Vector2.RIGHT
	player.update_animation()
	check(player.visual.animation == &"idle_side" and player.visual.flip_h,"stationary rightward aim uses flipped side idle")
	check(player.position == origin and player.visual.position == anchor and player.visual.scale == Vector2(2,2),"changing visual direction does not move the actor or weapon anchor")
	game.controls.touch_move = Vector2.UP
	player.update_animation()
	game.state = "paused"
	player.update_animation()
	var paused_frame: int = player.visual.frame
	for frame in 4: await process_frame
	check(not player.visual.is_playing() and player.visual.frame == paused_frame,"pause freezes the added back animation")
	game.state = "playing"
	player.immunity = 1000
	player.history.clear()
	for index in 60:
		player.history.append({"t":index/60.0,"pos":origin,"health":5,"shots":[],"damage":1.0,"visual_frame":3,"visual_animation":"walk_back","flip_h":false,"aim":Vector2.UP})
	player.rewind_ready = true
	player.rewind()
	game.controls.touch_move = Vector2.RIGHT
	player.update_animation()
	check(player.echo_visual.visible and player.visual.animation == &"walk_side" and player.visual.flip_h and player.echo_visual.texture == directions.get_frame_texture(&"walk_back",3),"Echo replays recorded back view while current astronaut moves right")
	player.echo_frames.clear()
	player.history.clear()
	player.rewind_ready = true
	for index in 60:
		player.history.append({"t":index/60.0,"pos":origin,"health":5,"shots":[],"damage":1.0,"visual_frame":2})
	player.rewind()
	player.update_animation()
	check(player.echo_visual.texture == directions.get_frame_texture(&"walk",2),"recordings without direction metadata keep the walk fallback")
	player.set_skin("guanapo")
	game.controls.touch_move = Vector2.UP
	player.update_animation()
	check(player.visual.animation == &"walk" and player.visual.sprite_frames.get_frame_count(&"walk") == 4,"existing Guanapo skin retains its authored animation")
	game.controls.touch_move = Vector2.ZERO
	game.controls.touch_aim = Vector2.ZERO
	game.queue_free()
	await process_frame
	print("DIRECTIONAL ANIMATION RESULT: %d failures" % failures)
	quit(1 if failures else 0)
