extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + detail)
	if not ok:
		failures += 1

func run() -> void:
	create_timer(120).timeout.connect(func(): push_error("TIMEOUT"); quit(1))
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)

	# 1. HUD no-hover weapon inspection & zero tooltips
	game.progression.owned_weapons.assign(["original", "shotgun"])
	game.progression.sidearm = "original"
	game.progression.primary = "shotgun"
	game.start_run()
	game.player.set_physics_process(false)
	var hud = game.get_node("UI/HUD")
	hud.update_game(game)
	var visual = hud.visual_hud
	visual.weapon_buttons[0].mouse_entered.emit()
	visual.weapon_buttons[1].focus_entered.emit()
	check(not visual.weapon_panel.visible, "hovering or focusing weapon HUD slots never opens WeaponInspection")
	var empty_tips: bool = visual.weapon_buttons[0].tooltip_text.is_empty() and visual.weapon_buttons[1].tooltip_text.is_empty()
	empty_tips = empty_tips and hud.weapon_swap.tooltip_text.is_empty() and visual.info_button.tooltip_text.is_empty()
	empty_tips = empty_tips and hud.get_node("SlotOne").tooltip_text.is_empty() and hud.get_node("SlotThree").tooltip_text.is_empty()
	check(empty_tips, "combat HUD controls keep tooltip_text empty on hover")

	# 2. Breakable arena scenery + navigation reopening + rubble + no obstacle bleed
	var arena_node = game.get_node("Arena")
	var dest = arena_node.get_node_or_null("Destructibles")
	check(is_instance_valid(dest) and dest.props.size() >= 15, "classic arena registers breakable TilesDecoracao props")
	var target_prop: Dictionary = dest.props[0].duplicate(true)
	var target_pos: Vector2 = target_prop.pos
	var initial_count: int = dest.props.size()
	var initial_decor_obs: int = arena_node.decor_obstacles.size()
	check(game.blocked(target_pos, 4.0), "intact destructible prop blocks movement/shots")
	check(arena_node.damage_prop_at(target_pos, 6.0, 1.0, false), "projectile hit damages destructible prop")
	check(dest.props.size() == initial_count, "single light hit damages but does not break multi-HP prop")
	check(arena_node.damage_prop_at(target_pos, 6.0, 10.0, false), "heavy follow-up shatters destructible prop")
	check(dest.props.size() == initial_count - 1 and dest.rubble.size() == 1, "shattered prop turns into persistent rubble")
	check(arena_node.decor_obstacles.size() == initial_decor_obs - 1, "shattered prop removes its entry from decor_obstacles")
	check(not game.blocked(target_pos, 4.0), "shattered prop clears collision cleanly")

	# Melee arc and bomb radius also shatter props
	if dest.props.size() >= 2:
		var melee_prop: Dictionary = dest.props[0]
		var melee_hit: int = arena_node.damage_props_in_arc(melee_prop.pos - Vector2(40, 0), Vector2.RIGHT, 80.0, 10.0)
		check(melee_hit >= 1, "melee arc breaks nearby destructible prop")
	if dest.props.size() >= 1:
		var bomb_prop: Dictionary = dest.props[0]
		var bomb_hit: int = arena_node.damage_props_in_radius(bomb_prop.pos, 60.0, 20.0)
		check(bomb_hit >= 1, "bomb explosion radius breaks destructible props")

	# 3. Enlarged & distinct Classic Campaign maps (13 unique arenas + valid spawn routes)
	var sizes_seen := {}
	var all_larger := true
	var all_routes_ok := true
	for room_idx in 13:
		game.room = room_idx
		game.start_room()
		var a = game.get_node("Arena")
		var sz: Vector2 = game.arena.size
		sizes_seen["%.0fx%.0f" % [sz.x, sz.y]] = true
		if room_idx < 12 and (sz.x < 1920.0 or sz.y < 1152.0):
			all_larger = false
		var pspawn: Vector2 = a.get_node("PlayerSpawn").global_position
		for gate: Vector2 in a.spawn_gates():
			if a.route(pspawn, gate, 14.0).is_empty():
				all_routes_ok = false
	check(all_larger, "all 12 planetary Classic Campaign arenas are enlarged (>= 1920x1152)")
	check(sizes_seen.size() >= 6, "Classic Campaign arenas have varied dimensions (%d unique sizes)" % sizes_seen.size())
	check(all_routes_ok, "every enlarged Classic arena preserves valid A* spawn gate routes")

	# 4. New travel screen sprites & drawing cleanly without errors
	var rover_tex := preload("res://assets/optimized/travel_rover.png")
	var rocket_tex := preload("res://assets/optimized/travel_rocket.png")
	check(rover_tex.get_size() == Vector2(128, 48) and rocket_tex.get_size() == Vector2(128, 64), "new travel vehicle spritesheets have exact dimensions")
	game.room = 0
	game.start_room()
	game.state = "exit"
	game.player.position = game.portal
	check(game.start_transfer() and is_instance_valid(game.panel), "rover travel screen instantiates cleanly")
	game.panel.queue_redraw()
	await process_frame
	game.room = 3
	game.start_room()
	game.state = "exit"
	game.player.position = game.portal
	check(game.start_transfer() and game.travel_kind == "rocket", "rocket travel screen instantiates cleanly")
	game.panel.queue_redraw()
	await process_frame

	game.queue_free()
	await process_frame
	print("VERIFY DESTRUCTIBLES MAPS TRAVEL RESULT: %d failures" % failures)
	quit(1 if failures else 0)
