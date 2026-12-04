extends SceneTree
const PixelPreview = preload("res://scripts/ui/ui_pixel_preview.gd")
var game: Node2D
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func settle() -> void:
	for frame in 7: await process_frame
func capture(name: String) -> void:
	await settle()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../logs/legibility-"+name+".png"))
func fits(control: Control) -> bool:
	return root.get_visible_rect().grow(1).encloses(control.get_global_rect())
func run() -> void:
	create_timer(240).timeout.connect(func(): push_error("LEGIBILITY REVIEW TIMEOUT"); quit(1))
	if DisplayServer.get_name() == "headless":
		push_error("Legibility captures require a graphical Windows renderer"); quit(1); return
	game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.developer_unlocked = true
	game.developer_session.sync()
	game.preferences.fullscreen = false
	for resolution in game.preferences.RESOLUTIONS.size():
		game.set_resolution(resolution)
		game.show_menu()
		await settle()
		var actual := DisplayServer.window_get_size()
		var requested: Vector2i = game.preferences.RESOLUTIONS[resolution]
		var usable := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen()).size
		var ratio_error := absf(float(actual.x)/actual.y-float(requested.x)/requested.y)
		check(actual.x <= requested.x and actual.y <= requested.y and actual.x <= usable.x and actual.y <= usable.y and ratio_error < .003,"Windows resolution fits monitor and keeps aspect: requested %s, actual %s" % [requested,actual])
		var menu_fit := true
		for key in ["StartButton","SettingsButton","QuitButton"]:
			menu_fit = menu_fit and fits(game.panel.find_child(key,true,false))
		check(menu_fit,"menu actions remain visible at resolution "+str(resolution))
		await capture("menu-"+str(resolution))
		game.show_station()
		game.player.set_physics_process(false)
		await settle()
		var station_fit := true
		for button: Button in game.station.ui.find_children("*","Button",true,false):
			if button.visible: station_fit = station_fit and fits(button)
		check(station_fit,"visible station controls fit resolution "+str(resolution))
		if resolution == 1: await capture("station")
		game.open_station_service("shop")
		var arsenal = game.panel.find_child("ArsenalPanel",true,false)
		arsenal.select_slot("primary")
		arsenal.inspect("machinegun")
		await settle()
		check(fits(game.panel.find_child("BackButton",true,false)),"arsenal return action remains visible at resolution "+str(resolution))
		await capture("arsenal-"+str(resolution))
	game.set_resolution(1)
	game.show_station()
	game.start_run(false,0,"medium","campaign",-1,true)
	game.player.set_physics_process(false)
	game.loot.set_physics_process(false)
	game.deployables.set_physics_process(false)
	game.player.immunity = 1000
	game.player.position = Vector2(3300,7450)
	game.configure_camera()
	var origin: Vector2 = game.player.position
	var keys := ["medkit","bomb","shield","overdrive","mine","turret","beacon"]
	for index in keys.size():
		game.loot.drop_item(origin+Vector2(-300+index*100,-120),keys[index])
	var placed_all := true
	for index in 3:
		game.player.position = origin+Vector2(-180+index*180,180)
		game.deployables.inventory = ["mine","turret","beacon"][index]
		placed_all = game.deployables.place() and placed_all
	check(placed_all and game.deployables.placed.size() == 3,"all three recognizable devices still install through the real placement action")
	game.player.position = origin
	game.loot.slots.assign(["medkit","bomb"])
	game.deployables.inventory = "turret"
	var ore = game.expedition.create_prop(origin+Vector2(280,80),"ore",false)
	game.message_time = 0
	game.get_node("UI/HUD").update_game(game)
	await capture("items-and-devices")
	ore.hurt(3)
	ore.set_process(false)
	await capture("ore-impact")
	ore.impact_time = 0
	ore.queue_redraw()
	for resolution in game.preferences.RESOLUTIONS.size():
		game.set_resolution(resolution)
		await settle()
		var hud = game.get_node("UI/HUD")
		hud.update_game(game)
		var visual = hud.visual_hud
		var hud_fit: bool = fits(visual.info_button) and fits(visual.weapon_buttons[0]) and fits(visual.weapon_buttons[1])
		for key in ["SlotOne","SlotTwo","SlotThree","DashCard"]: hud_fit = hud_fit and fits(hud.get_node(key))
		check(hud_fit,"combat actions and inventory fit resolution "+str(resolution))
		await capture("hud-"+str(resolution))
	game.set_resolution(1)
	game.loot.slots.assign(["",""])
	game.deployables.inventory = ""
	game.expedition.radio.open_menu()
	game.expedition.radio.select_category("equipamentos")
	await capture("radio-equipment")
	game.expedition.radio.select_category("consumiveis")
	await capture("radio-consumables")
	var radio = game.expedition.radio
	var order: Button
	for child in radio.menu.get_children():
		if child is Button and child.get_meta("item","") == "medkit": order = child
	check(is_instance_valid(order),"illustrated supply button remains discoverable")
	if is_instance_valid(order):
		var point: Vector2 = order.get_global_rect().get_center()
		var motion := InputEventMouseMotion.new()
		motion.position = point
		motion.global_position = point
		Input.parse_input_event(motion)
		Input.flush_buffered_events()
		for pressed in [true,false]:
			var click := InputEventMouseButton.new()
			click.position = point
			click.global_position = point
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = pressed
			Input.parse_input_event(click)
			Input.flush_buffered_events()
			await process_frame
		check(radio.delivery == "medkit" and not radio.menu_open,"actual click through the illustrated card confirms order and closes wheel")
		var drops_before: int = game.loot.drops.size()
		radio._process(1.3)
		check(radio.delivery.is_empty() and game.loot.drops.size() == drops_before+1 and game.loot.slots == ["",""],"illustrated order still arrives on the ground before pickup")
	game.expedition.radio.close_menu()
	game.controls.touch_move = Vector2.UP
	game.player.update_animation()
	await capture("back-walk")
	game.controls.touch_move = Vector2.ZERO
	await icon_board(keys)
	game.queue_free()
	await process_frame
	print("LEGIBILITY REVIEW RESULT: %d failures" % failures)
	quit(1 if failures else 0)
func icon_board(keys: Array) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	root.add_child(layer)
	var background := ColorRect.new()
	background.color = Color("182131")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(background)
	var box := GridContainer.new()
	box.columns = 4
	box.position = Vector2(70,90)
	box.add_theme_constant_override("h_separation",20)
	box.add_theme_constant_override("v_separation",30)
	layer.add_child(box)
	for key: String in keys:
		var card := VBoxContainer.new()
		card.custom_minimum_size = Vector2(230,220)
		box.add_child(card)
		var image := PixelPreview.new()
		image.custom_minimum_size = Vector2(230,150)
		image.texture = game.loot.ICONS[key]
		card.add_child(image)
		var label := Label.new()
		label.text = game.loot.ITEMS[key].name
		label.add_theme_font_override("font",game.font)
		label.add_theme_font_size_override("font_size",20)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(label)
	await capture("item-sheet")
	layer.queue_free()
	await process_frame
