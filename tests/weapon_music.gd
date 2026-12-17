extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + detail)
	if not ok:
		failures += 1

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	var music: AudioStreamPlayer = game.get_node("MenuMusic")
	check(music.playing and music.stream.resource_path.ends_with("soundmenu1.ogg") and music.stream is AudioStreamOggVorbis and not music.stream.loop, "menu starts with the trimmed non-looping introduction")
	music.finished.emit()
	check(music.playing and music.stream == game.menu_loop_stream and music.stream is AudioStreamOggVorbis and music.stream.loop, "finishing the introduction switches to the guaranteed looping track")
	music.seek(1.0)
	var before := music.get_playback_position()
	game.show_permanent_shop()
	game.show_menu()
	game.show_settings()
	check(music.playing and music.get_playback_position() >= before - 0.05, "menu navigation keeps the track playing without restarting")
	game.set_volume(23)
	check(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(0)), 0.23), "menu track uses the configured Master volume")
	game.set_muted(true)
	check(AudioServer.is_bus_mute(0), "menu track respects mute")
	game.set_muted(false)
	game.start_run()
	game.player.set_physics_process(false)
	check(not music.playing, "menu music stops when combat starts")
	var player = game.player
	check(player.weapon_sprite.texture == player.Weapons.icon("original")
		and player.weapon_sprite.texture.atlas.resource_path.ends_with("assets/weapons/author/original_strip.png"),
		"default gun uses the supplied pistol")
	var frame_counts := {"original":6, "melee":1, "shotgun":1, "rifle":1, "smg":1, "machinegun":1, "chainsaw":3, "laser":4, "minigun":4, "redesigned":1, "sheriff":1}
	for key: String in frame_counts:
		if key not in player.available_weapons: player.available_weapons.append(key)
		player.equip_weapon(key)
		check(player.weapon_sprite.texture == player.Weapons.icon(key)
			and player.Weapons.ART[key].frames == frame_counts[key], "%s uses the supplied art and frame count" % key)
		player.fire(player.position, Vector2.RIGHT, false)
		player._process(minf(0.36, player.fire_interval() * 0.9) * 0.4)
		var frame: int = player.weapon_frame()
		check(player.weapon_sprite.texture == player.Weapons.art_frame(key, frame)
			and (frame > 0 if frame_counts[key] > 1 else frame == 0), "%s renders the expected attack frame" % key)
	for key in ["melee", "shotgun", "rifle", "smg", "machinegun"]:
		check(player.Weapons.icon(key).resource_path.ends_with("/%s_32x32.png" % key), "%s retains its original artwork" % key)
	player.equip_weapon("original")
	for direction in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		player.aim = direction
		player.update_animation()
		var mirrored: bool = direction.x < 0
		check(is_equal_approx(player.weapon.rotation, direction.angle()) and player.weapon_sprite.flip_v == mirrored
			and is_equal_approx(player.weapon_sprite.rotation, -PI / 4 if mirrored else PI / 4),
			"diagonal pistol artwork follows aim %s and keeps its grip upright" % direction)
	check(player.weapon.z_index == 2, "gun stays layered in front when aiming downward")
	player.aim = Vector2.UP
	player.update_animation()
	check(player.weapon.z_index == -1, "gun tucks behind the helmet when aiming upward")
	player.immunity = 0.6
	player.clock = 0
	game.preferences.access.reduce_flashes = 1
	player.update_animation()
	check(player.weapon.visible and player.visual.visible, "reduced flashes keep the gun and player visible during immunity")
	game.preferences.access.reduce_flashes = 0
	player.update_animation()
	check(not player.weapon.visible and not player.visual.visible, "gun follows the player's invulnerability blink")
	player.immunity = 0
	player.history.clear()
	for frame in 60:
		player.history.append({"t": float(frame) / 60, "pos": player.position, "health": player.health, "shots": [], "damage": 1.0, "visual_frame": 0, "weapon_frame": 3, "weapon_flash": true, "aim": Vector2.LEFT})
	player.clock = 1
	player.rewind()
	player.update_animation()
	check(player.echo_weapon.visible and is_equal_approx(absf(player.echo_weapon.rotation), PI) and player.echo_weapon_sprite.flip_v,
		"echo weapon replays the recorded aim")
	check(player.echo_weapon_sprite.texture == player.Weapons.art_frame("original", 3) and player.echo_muzzle.lit,
		"echo reproduces the pistol animation frame and muzzle flash")
	game.preferences.access.reduce_flashes = 1
	player.update_animation()
	check(player.echo_weapon_sprite.texture == player.Weapons.art_frame("original", 3) and not player.echo_muzzle.lit,
		"reduced flashes keep the echo animation without lighting the muzzle")
	game.show_menu()
	check(music.playing, "returning to menu starts music again")
	game.set_process(false)
	music.stop()
	# Let the audio mixer release the short-lived MP3 playback instances.
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	print("WEAPON MUSIC RESULT: %d failures" % failures)
	quit(1 if failures else 0)
