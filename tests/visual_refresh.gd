extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	await process_frame
	check(load("res://ui_theme.tres").default_font is FontVariation,"bundled pixel font variation used for functional text")
	check(game.panel.has_node("Center/Box/StartButton") and game.panel.has_node("Center/Box/SettingsButton") and game.panel.has_node("Center/Box/QuitButton"),"illustrated menu preserves all actions")
	check(game.panel.get_node("Center/Box/StartButton").text == "ENTRAR NA ESTAÇÃO","menu action accurately describes its station destination")
	var original = load("res://assets/actors/astronauta/astronaut_frames.tres")
	var draft = game.Progression.Skins.DATA.astronaut.frames
	check(original.get_frame_count(&"walk") == 5,"authored animation preserved intact")
	check(draft.get_frame_count(&"walk") == 8 and draft.has_animation(&"idle"),"draft has eight walk frames and idle state")
	var unique: Array[String] = []
	var aligned := true
	for index in 8:
		var image: Image = draft.get_frame_texture(&"walk",index).get_image()
		var used := image.get_used_rect()
		if image.get_size() != Vector2i(32,32) or used.end.y > 30 or used.position.y < 1: aligned = false
		var encoded := Marshalls.raw_to_base64(image.save_png_to_buffer())
		if encoded not in unique: unique.append(encoded)
	check(aligned and unique.size() >= 4,"walk frames share integer grid and baseline with distinct stepping poses")
	var tile: Image = load("res://scripts/world/planet_terrain.gd").floor_texture().get_image()
	var tones := {}
	for y in 32:
		for x in 32: tones[tile.get_pixel(x,y).to_html()] = true
	check(tones.size() <= 3,"decorative Mars floor limited to three existing palette tones")
	game.show_permanent_shop()
	game.set_permanent_tab("skins")
	check(not game.panel.find_child("Astronaut",true,false).get_node("Title").visible and not game.panel.find_child("Guanapo",true,false).get_node("Title").visible,"cosmetic selection uses images without invented display names")
	game.show_station()
	check(game.get_node("Camera2D").zoom == Vector2.ONE,"station no longer applies fractional pixel zoom")
	game.queue_free()
	await process_frame
	print("VISUAL REFRESH RESULT: %d failures" % failures)
	quit(1 if failures else 0)
