extends SceneTree

var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func run() -> void:
	create_timer(120).timeout.connect(func(): push_error("HUD VISUAL TIMEOUT"); quit(1))
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.progression.owned_weapons.assign(["original","shotgun"])
	game.progression.sidearm = "original"
	game.progression.primary = "shotgun"
	game.start_run()
	game.player.set_physics_process(false)
	var hud = game.get_node("UI/HUD")
	hud.update_game(game)
	var visual = hud.visual_hud
	check(visual.visible and not hud.get_node("TopBar").visible,"desktop combat uses compact HUD instead of full text band")
	check(visual.weapon_buttons.size() == 2 and visual.weapon_images[1].texture != null,"two slots display equipped weapon images")
	check(not visual.info_panel.visible,"secondary run details start collapsed")
	visual.info_button.pressed.emit()
	check(visual.info_panel.visible and visual.info_text.text.contains("Chances"),"secondary run details expand through native button")
	visual.info_button.pressed.emit()
	check(not visual.info_panel.visible,"run details can be collapsed")
	visual.show_weapon(1)
	check(visual.weapon_panel.visible and visual.weapon_name.text == "ESCOPETA FERRUGEM","inspection keeps the complete shotgun name separate from its image")
	check(visual.weapon_name.autowrap_mode == TextServer.AUTOWRAP_WORD,"inspection wraps only at word boundaries")
	visual.weapon_buttons[1].pressed.emit()
	check(game.player.weapon_id == "shotgun","HUD selects the already equipped primary")
	visual.weapon_buttons[0].pressed.emit()
	check(game.player.weapon_id == "original","HUD returns to equipped reserve without changing the loadout")
	Input.action_press("fire")
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	visual.mark_ui_input(event)
	check(hud.blocks_combat_action("fire"),"UI click blocks accidental fire")
	Input.action_release("fire")
	var VisualCategory = load("res://scripts/ui/item_visual_category.gd")
	check(VisualCategory.category("medkit") == "consumable" and VisualCategory.category("bomb") == "consumable","consumables share the blue circular category")
	check(VisualCategory.category("mine") == "equipment" and VisualCategory.category("turret") == "equipment" and VisualCategory.category("beacon") == "equipment","all three ground equipment types share the orange square category")
	check(VisualCategory.tint("medkit") != VisualCategory.tint("mine"),"category colors remain distinct")
	check(hud.get_node("SlotOne").accent == VisualCategory.CONSUMABLE and hud.get_node("SlotThree").accent == VisualCategory.EQUIPMENT,"inventory frames reinforce the same category mapping")
	game.loot.drop_item(game.player.position,"medkit")
	game.loot.drop_item(game.player.position+Vector2(80,0),"turret")
	var coins: int = game.loot.coins
	check(game.loot.collect(0,false) and game.loot.coins == coins,"visual categories do not change pickup or currency behavior")
	visual.info_button.grab_focus()
	var pointer := InputEventMouseButton.new()
	pointer.button_index = MOUSE_BUTTON_LEFT
	pointer.pressed = true
	visual.mark_ui_input(pointer)
	visual.info_button.pressed.emit()
	check(not visual.info_button.has_focus(),"mouse interaction does not trap subsequent gameplay keys")
	visual.info_button.grab_focus()
	var dash_key := InputEventKey.new()
	dash_key.keycode = KEY_SPACE
	dash_key.physical_keycode = KEY_SPACE
	dash_key.pressed = true
	visual.mark_ui_input(dash_key)
	check(not hud.blocks_combat_action("dash") and not visual.info_button.has_focus(),"focused HUD preserves the keyboard dash action")
	visual.info_panel.hide()
	var inspect_key := InputEventKey.new()
	inspect_key.keycode = KEY_I
	inspect_key.physical_keycode = KEY_I
	inspect_key.pressed = true
	visual._input(inspect_key)
	check(visual.info_panel.visible and visual.info_button.has_focus(),"keyboard inspection shortcut provides a deliberate focus entry point")
	visual._input(inspect_key)
	check(not visual.info_panel.visible and not visual.info_button.has_focus(),"inspection shortcut closes details and returns gameplay focus")
	visual.show_boss_banner("ARGOS")
	game.message = "BOMBARDEIO"
	game.message_time = 1
	hud.update_game(game)
	check(not visual.boss_banner.visible and hud.get_node("Message").text == "BOMBARDEIO", "Combat warning takes priority over boss introduction")
	game.message_time = 0
	hud.update_game(game)
	check(visual.boss_banner.visible, "Boss intro can return after the warning")
	game.pause_run()
	hud.update_game(game)
	check(not visual.visible and not visual.weapon_panel.visible,"pause removes combat-only controls and inspection")
	game.queue_free()
	await process_frame
	print("HUD VISUAL RESULT: %d failures" % failures)
	quit(1 if failures else 0)
