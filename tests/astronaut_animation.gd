extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, detail: String) -> void:
	if condition:
		print("PASS: " + detail)
	else:
		failures += 1
		push_error("FAIL: " + detail)

func frames(count: int) -> void:
	for i in count:
		await physics_frame
		await process_frame

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.start_run()
	game.set_physics_process(false)
	var player = game.player
	# Avoid headless pointer position overriding idle facing.
	game.controls.last_device = "joypad"
	player.aim = Vector2.DOWN
	await frames(2)
	check(player.visual.animation == &"idle" and player.visual.frame == 0 and not player.visual.flip_h, "stationary downward-facing player uses first idle frame")
	check(player.visual.scale == Vector2(2, 2) and not player.use_placeholder_graphics, "user animation replaces astronaut at integer 2x scale")
	Input.action_press("down")
	await frames(18)
	check(player.visual.animation == &"walk" and player.visual.frame > 0 and not player.visual.flip_h, "downward movement plays and advances the front walking cycle")
	Input.action_release("down")
	await frames(2)
	check(player.visual.animation == &"idle" and player.visual.frame == 0, "releasing downward movement returns to first idle frame")
	Input.action_press("left")
	await frames(6)
	check(player.visual.animation == &"walk_side" and not player.visual.flip_h, "leftward movement plays side cycle without horizontal flip")
	Input.action_release("left")
	Input.action_press("right")
	await frames(10)
	check(player.visual.animation == &"walk_side" and player.visual.flip_h, "rightward movement mirrors side cycle on X axis")
	game.state = "paused"
	await frames(2)
	var paused_frame: int = player.visual.frame
	await frames(20)
	check(not player.visual.is_playing() and player.visual.frame == paused_frame, "pause freezes animation")
	game.state = "playing"
	await frames(75)
	Input.action_release("right")
	player.rewind()
	await frames(2)
	check(player.echo_visual.visible and not player.rewind_ready, "rewind uses user's sprite for the echo")
	check(player.echo_visual.texture == player.visual.sprite_frames.get_frame_texture(player.echo_animation, player.echo_frame), "echo reproduces the recorded animation and frame")
	game.state = "shop"
	await frames(2)
	check(not player.visual.is_playing(), "shop freezes the character animation")
	print("ANIMATION RESULT: %d failures" % failures)
	game.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
