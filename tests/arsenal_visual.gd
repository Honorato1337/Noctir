extends SceneTree
const Stub = preload("res://tests/arsenal_visual_stub.gd")
const Services = preload("res://scripts/station/station_services.gd")
const Fit = preload("res://scripts/ui/ui_fit_label.gd")
const Preview = preload("res://scripts/ui/ui_pixel_preview.gd")
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, message: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+message)
	if not ok: failures += 1
func board(game: Node): return game.panel.find_child("ArsenalPanel",true,false)
func run() -> void:
	var game = Stub.new()
	game.progression.owned_weapons.append("melee")
	root.add_child(game)
	Services.arsenal(game)
	await process_frame
	await process_frame
	var view = board(game)
	check(view.choices.get_child_count() == 7,"primary slot includes three new weapons")
	check(game.panel.find_child("Equip_machinegun",true,false) != null,"legacy machinegun choice remains discoverable")
	check(view.slot_buttons.size() == 2,"exactly two weapon equipment slots")
	view.select_slot("sidearm",false)
	check(view.choices.get_child_count() == 4,"reserve slot includes the chainsaw and sheriff weapon")
	var before: int = game.progression.space_coins
	game.panel.find_child("Equip_melee",true,false).mouse_entered.emit()
	check(view.candidate == "melee" and game.progression.sidearm == "original" and game.progression.space_coins == before,"hover inspects without buying or equipping")
	view.confirm_button.pressed.emit()
	await process_frame
	view = board(game)
	check(game.progression.sidearm == "melee" and game.progression.space_coins == before,"explicit confirmation equips a previously built weapon without charging")
	check(view.selected_slot == "sidearm" and view.candidate == "melee","rebuild preserves inspected slot and weapon")
	check(get_root().gui_get_focus_owner() == view.choices.get_node("Equip_melee"),"equipment confirmation restores controller focus")
	view.select_slot("primary",false)
	game.panel.find_child("Equip_rifle",true,false).focus_entered.emit()
	check(view.candidate == "rifle" and view.confirm_button.text == "VER FABRICAÇÃO","keyboard focus reveals the same blueprint action")
	view.confirm_button.pressed.emit()
	await process_frame
	check(game.state == "station_workshop" and game.panel.find_child("BuildRecipe",true,false).disabled,"locked rifle leads to the bench without buying a weapon")
	game.progression.owned_weapons.append("rifle")
	Services.arsenal(game)
	view = board(game)
	view.select_slot("primary",false); view.inspect("rifle"); view.confirm_button.pressed.emit()
	await process_frame
	view = board(game)
	var paid: int = game.progression.space_coins
	view.confirm_button.pressed.emit()
	check(game.progression.primary == "rifle" and paid == before and game.progression.space_coins == paid,"equipped weapon cannot be charged twice")
	await process_frame
	var separate := true
	var words_complete := true
	for card in view.choices.get_children():
		var image: Control
		var title: Label
		for node in card.find_children("*","Control",true,false):
			if node.get_script() == Preview: image = node
			if node.get_script() == Fit and node.custom_minimum_size.y == 48: title = node
		if image == null or title == null or image.get_global_rect().intersects(title.get_global_rect()): separate = false
		if title != null and (title.autowrap_mode != TextServer.AUTOWRAP_WORD or title.get_theme_font_size("font_size") < 16): words_complete = false
	check(separate,"weapon images and names have separate layout rectangles")
	check(words_complete,"weapon names wrap only at word boundaries with readable font floor")
	view.select_slot("sidearm",false)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	view.choices.get_node("Equip_original").gui_input.emit(click)
	view.choices.get_node("Equip_original").pressed.emit()
	check(game.progression.sidearm == "melee","single click inspects without changing equipped weapon")
	click.double_click = true
	var double_balance: int = game.progression.space_coins
	view.choices.get_node("Equip_original").gui_input.emit(click)
	await process_frame
	view = board(game)
	check(game.progression.sidearm == "original" and game.progression.space_coins == double_balance,"double click equips an owned weapon through existing transaction without charging")
	view.select_slot("primary",false)
	view.choices.get_node("Equip_machinegun").gui_input.emit(click)
	check(game.progression.primary == "rifle" and game.progression.space_coins == double_balance and "machinegun" not in game.progression.owned_weapons,"double click on a locked weapon reveals details without purchasing")
	game.progression.save_path = "res://tmp/arsenal-unavailable-dir/profile.cfg"
	game.fail_saves = true
	game.progression.owned_weapons.append("shotgun")
	view.inspect("shotgun")
	var previous: int = game.progression.space_coins
	view.confirm_button.pressed.emit()
	check(game.progression.primary == "rifle" and game.progression.space_coins == previous and view.action_feedback.text.contains("não confirmada"),"failed profile save preserves equipment and funds")
	game.fail_saves = false
	Services.arsenal(game,true)
	await process_frame
	view = board(game)
	view.inspect("rifle")
	check(view.confirm_button.text == "ABRIR BANCADA","maintenance leads to resource-based calibration")
	view.choices.get_node("Calibrate_rifle").gui_input.emit(click)
	check(game.progression.weapon_levels.get("rifle",0) == 0 and game.progression.coins == 300,"double click in workshop cannot accidentally buy calibration")
	view.confirm_button.pressed.emit()
	await process_frame
	var fabrication = game.panel.find_child("FabricationPanel",true,false)
	check(game.progression.weapon_levels.get("rifle",0) == 0 and game.progression.coins == 300,"opening calibration does not consume currency or upgrade without a diagram")
	check(fabrication != null and fabrication.selected == "tune_rifle","fabrication retains selected weapon")
	if "--preview" in OS.get_cmdline_user_args():
		Services.arsenal(game)
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		get_root().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://tmp/arsenal-visual.png"))
	game.queue_free()
	await process_frame
	print("ARSENAL VISUAL RESULT: %d failures" % failures)
	quit(1 if failures else 0)
