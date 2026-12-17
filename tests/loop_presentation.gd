extends SceneTree

const StationNPC = preload("res://scripts/station/station_npc.gd")
const StationPortrait = preload("res://scripts/station/station_robot_portrait.gd")
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool,text: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+text)
	if not ok: failures += 1
func run() -> void:
	create_timer(120).timeout.connect(func(): quit(1))
	if "--verify-pack" in OS.get_cmdline_user_args():
		check(ProjectSettings.get_setting("application/config/version") == "0.4.0-dev8" and not FileAccess.file_exists("res://tests/loop_presentation.gd") and not FileAccess.file_exists("res://assets/cenarios.zip"),"exported pack has the right version and excludes tests and source archives")
	var game = load("res://scenes/main.tscn").instantiate(); game.smoke_mode = true; root.add_child(game); game.set_physics_process(false)
	game.progression.owned_weapons.assign(["original","shotgun"]); game.progression.primary = "shotgun"
	game.start_run(); game.player.set_physics_process(false); game.player.equip_weapon("shotgun")
	for direction in [Vector2.RIGHT,Vector2.UP,Vector2.LEFT,Vector2.DOWN]:
		game.player.aim = direction; game.player.weapon_animation = .5; game.player.update_animation()
		var expected_layer: bool = game.player.weapon.z_index < game.player.visual.z_index if direction == Vector2.UP else game.player.weapon.z_index > game.player.visual.z_index
		check(game.player.weapon.get_child_count() == 2 and game.player.weapon_sprite.visible and expected_layer,"a firing shotgun uses exactly one body and respects directional layer: "+str(direction))
	check(absf(game.player.orbit_offset(Vector2.RIGHT).x) > absf(game.player.orbit_offset(Vector2.UP).y-4),"weapon orbit is a horizontal ellipse")
	game.preferences.access.reduce_flashes = 0
	game.player.echo_frames.assign([{"t":1000.0}]); game.player.echo_weapon_id = "shotgun"; game.player.echo_weapon_frame = 0; game.player.echo_weapon_flash = true; game.player.update_animation()
	check(game.player.echo_weapon.visible and game.player.echo_weapon.get_child_count() == 2 and game.player.echo_weapon_sprite.visible and game.player.echo_muzzle.lit,"Echo uses the same single shotgun body and separate flash")
	game.preferences.access.reduce_flashes = 1
	game.player.update_animation()
	check(not game.player.echo_muzzle.lit, "Echo respects reduced flashes")
	game.show_station(); game.player.set_physics_process(false)
	check(game.station.service_points.get_child_count() == 4 and not game.station.blocked(game.station.spawn.position,13),"station has a shared armory and workbench, plus a clear central circulation area")
	for kind in [1,2]:
		var sheet: Image = StationNPC.sheet_for(kind).get_image()
		if sheet.is_compressed(): sheet.decompress()
		var frame_count := 15 if kind == 2 else 1
		var fps := 10.0 if kind == 2 else 2.5
		var expected_size := Vector2i(1024, 64) if kind == 2 else Vector2i(96, 64)
		var complete := sheet.get_size() == expected_size
		var poses: Dictionary = {}
		for frame in frame_count:
			var region := Rect2i(StationNPC.frame_at(kind, (frame + 0.5) / fps))
			var pose := sheet.get_region(region)
			complete = complete and pose.get_used_rect().has_area()
			poses[pose.get_data()] = true
		check(complete and poses.size() == frame_count, "NPC uses the complete artwork: %d" % kind)
	for service in game.station.service_points.get_children():
		game.player.position = service.position; game.station._process(.1)
		check(not game.station.blocked(service.position,13) and not game.blocked(service.position,13) and game.station.nearest_service() == service,"service approach is on clear walkable floor: "+service.service_id)
	game.player.position = game.station.service_points.get_node("Armorer").position
	game.station.interact()
	var portrait: StationPortrait
	for control: Control in game.panel.find_children("*", "Control", true, false):
		if control is StationPortrait:
			portrait = control
			break
	check(portrait != null and portrait.kind == 1, "the combined armorer uses the authored dialogue portrait")
	if portrait != null:
		var frames := {}
		var texture_bounds := Rect2(Vector2.ZERO, StationPortrait.ARMORER_SHEET.get_size())
		for index in 12:
			var frame_rect := portrait._frame_at((index + 0.5) / 10.0)
			if texture_bounds.encloses(frame_rect):
				frames[frame_rect] = true
		check(frames.size() == 12 and portrait._frame_at(1.25) == portrait._frame_at(0.05),
			"the armorer loops all twelve illustrated frames at 10 FPS")
	game.panel.find_child("OpenWorkbenchButton", true, false).pressed.emit()
	var workbench_talk: Button = game.panel.find_child("WorkbenchTalkButton",true,false)
	var workbench_line: Label = game.panel.find_child("WorkbenchLine",true,false)
	var prev_smith: String = workbench_line.text if workbench_line != null else ""
	if workbench_talk != null: workbench_talk.pressed.emit()
	check(game.panel.find_child("FabricationButton",true,false) != null and workbench_talk != null and workbench_line != null and workbench_line.text != prev_smith and game.panel.find_children("*","Control",true,false).any(func(node): return node is StationPortrait and node.kind == 1),"workshop features the armorer portrait, dialogue and fabrication bench")
	game.show_station(); game.open_station_service("bar")
	var story: String = game.panel.find_child("BarStory",true,false).text
	game.panel.find_child("TalkButton",true,false).pressed.emit()
	check(game.panel.find_child("BarStory",true,false).text != story,"new illustrated conversation retains the working dialogue choices")
	game.show_station(); game.open_station_service("archive")
	check(game.state == "station_archive" and game.panel.find_child("ArchiveDocument",true,false) != null,"archive opens a real materials and document screen")
	game.queue_free(); await process_frame; await process_frame
	print("LOOP PRESENTATION RESULT: %d failures" % failures); quit(1 if failures else 0)
