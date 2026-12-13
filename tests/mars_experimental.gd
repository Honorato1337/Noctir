extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func check_mars_art() -> void:
	var major_props := ["troncoarvore.png", "troncoarvorecortado.png", "Lapide1.png", "Lapide2.png", "lapidecruz.png", "lata(1).png", "latavazando.png", "pc_quebrado.png"]
	var major_seen := {}
	var img_cache := {}
	for key in ["quarry", "hangars", "reactor", "experimental"]:
		var arena := (load("res://scenes/world/mars_%s.tscn" % key) as PackedScene).instantiate()
		var decor := arena.get_node("TilesDecoracao") as TileMapLayer
		var props := arena.get_node("PropsManuais") as Node2D
		var count := 0
		for sprite in props.get_children():
			if sprite is Sprite2D and sprite.texture != null and sprite.texture.resource_path.begins_with("res://assets/assets-human/"):
				var rpath: String = sprite.texture.resource_path
				var fname: String = rpath.get_file()
				count += 1
				check(sprite.visible and decor.get_cell_source_id(decor.local_to_map(sprite.position)) == -1,
					key + " places visible authored sprite in free cell: " + sprite.name)
				if not img_cache.has(rpath):
					img_cache[rpath] = sprite.texture.get_image()
				var im: Image = img_cache[rpath]
				if im != null and not im.is_empty():
					check(im.get_pixel(0, 0).a == 0.0,
						key + " prop has transparent background corner: " + fname)
					if fname in major_props:
						major_seen[fname] = true
						var used_rect := im.get_used_rect()
						var max_vis := maxf(float(used_rect.size.x) * absf(sprite.scale.x), float(used_rect.size.y) * absf(sprite.scale.y))
						check(max_vis >= 60.0, key + " major prop larger than astronaut (>=60px): " + fname + " (%.1f)" % max_vis)
		check(count > 0 and props.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST,
			key + " shows authored props with nearest filtering")
		if key == "experimental":
			for cell in decor.get_used_cells():
				if decor.get_cell_source_id(cell) == 46:
					var ac: Vector2i = decor.get_cell_atlas_coords(cell)
					check(ac in [Vector2i(2, 0), Vector2i(0, 1)],
						"experimental TilesDecoracao keeps only floor decals on source 46: " + str(ac))
		arena.free()
	check(major_seen.size() == major_props.size(), "Mars scenes cover all major scaled authored props (%d/%d)" % [major_seen.size(), major_props.size()])

func run() -> void:
	check_mars_art()
	create_timer(120).timeout.connect(func(): push_error("EXPERIMENTAL TIMEOUT"); quit(1))
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.show_station()
	game.open_station_service("launch")
	game.panel.find_child("ExperimentalMode",true,false).pressed.emit()
	check(game.state == "destinations" and not game.run_active,"experimental opens the planet map before starting")
	for index in 4:
		var action: Button = game.panel.find_child("Destination%d" % index,true,false)
		check(action != null and action.disabled == (index != 0),"only Mars is selectable on the planet map: %d" % index)
		if index > 0:
			game.choose_destination(index)
			check(game.state == "destinations" and not game.run_active,"locked planet is also rejected by the launch handler")
	game.panel.find_child("Destination0",true,false).pressed.emit()
	check(game.state == "difficulty" and game.panel.find_child("Title",true,false).text.contains("MARTE EXPERIMENTAL"),"canyon exposes the existing difficulty selector")
	game.panel.find_child("BackButton",true,false).pressed.emit()
	check(game.state == "destinations","experimental difficulty back returns to planets")
	game.panel.find_child("Destination0",true,false).pressed.emit()
	game.panel.find_child("MediumButton",true,false).pressed.emit()
	game.player.set_physics_process(false)
	var expedition = game.expedition
	var radio = expedition.radio
	check(game.experimental_mode and not game.practice_mode and game.run_chances_left == 3,"experimental run uses normal damage and three chances")
	check(not game.contracts.enabled and game.pending == 0,"experimental flow uses its own spawner; smoke mode disables contracts")
	check(game.blocked(expedition.GATE.get_center(),13),"gate blocks actors before objectives")
	var nest_health: float = expedition.nests[0].health
	var shot = game.shoot(expedition.nests[0].position-Vector2(70,0),Vector2.RIGHT,5,false)
	shot.set_physics_process(false)
	shot._physics_process(.05)
	check(expedition.nests[0].health == nest_health-5,"normal projectile collision damages the nest")
	game.clear_container(game.bullets)
	game.player.melee_attack(expedition.nests[0].position-Vector2(70,0),Vector2.RIGHT,false,3)
	check(expedition.nests[0].health == nest_health-8,"existing melee arc damages the nest")
	game.time_left = 0
	game._physics_process(.1)
	check(game.state == "playing" and game.elapsed > 0,"timer measures duration without defeat")
	check(not game.upgrade_compatible("time"),"experimental timer upgrade cannot charge for an unused effect")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_V
	key.keycode = KEY_V
	key.pressed = true
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	check(radio.menu_open,"configured V input opens communicator")
	key = key.duplicate()
	key.pressed = false
	Input.parse_input_event(key)
	Input.flush_buffered_events()
	check(radio.menu_open and game.state == "playing","communicator opens without changing combat state")
	game.controls.touch_aim = Vector2.RIGHT
	game.player.cooldown = 0
	game.player._physics_process(.016)
	check(game.bullets.get_child_count() == 0,"radial selection suppresses accidental fire")
	game.controls.touch_aim = Vector2.ZERO
	radio.select_category("municao")
	check(radio.items_for("municao").is_empty() and not radio.request("ammo"),"unlimited ammunition has no paid placeholder item")
	radio.select_category("consumiveis")
	var coins: int = game.loot.coins
	game.loot.slots.assign(["bomb","shield"])
	Input.action_press("slot_one")
	game.loot._physics_process(.016)
	Input.action_release("slot_one")
	check(game.loot.slots[0] == "bomb","menu navigation never consumes an inventory item")
	check(not radio.request("medkit") and game.loot.coins == coins,"full inventory cannot be charged")
	game.loot.slots.assign(["",""])
	Input.action_press("fire")
	check(radio.request("medkit") and game.loot.coins == coins-20,"consumable request charges temporary coins once")
	game.player.cooldown = 0
	game.player._physics_process(.016)
	check(game.bullets.get_child_count() == 0,"purchase click remains blocked until fire is released")
	Input.action_release("fire")
	check(not radio.request("medkit"),"closed wheel and pending request prevent duplicate orders")
	radio._process(1.3)
	check(game.loot.drops.size() == 1 and game.loot.drops[0].type == "medkit","delivery appears on the ground")
	radio._process(5)
	radio.open_menu()
	radio.select_category("equipamentos")
	game.loot.coins = 100
	game.deployables.inventory = ""
	check(radio.request("turret"),"ground equipment uses existing inventory system")
	radio._process(1.3)
	check(game.loot.drops.size() == 2,"equipment delivery remains collectible")
	radio._process(5)
	radio.open_menu()
	radio.select_category("melhorias")
	var damage: float = game.player.damage
	check(radio.request("damage"),"existing upgrades can be requested through communicator")
	radio._process(1.3)
	check(is_equal_approx(game.player.damage,damage*1.35),"module delivery applies existing upgrade once")
	radio.open_menu()
	var escape := InputEventKey.new()
	escape.physical_keycode = KEY_ESCAPE
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	Input.parse_input_event(escape)
	Input.flush_buffered_events()
	game._physics_process(.016)
	check(not radio.menu_open and game.state == "playing","Escape closes wheel without pausing combat")
	escape = escape.duplicate()
	escape.pressed = false
	Input.parse_input_event(escape)
	Input.flush_buffered_events()
	game.pause_run()
	radio._process(.1)
	check(not radio.menu_open,"pause closes wheel")
	game.panel.find_child("ResumeButton",true,false).pressed.emit()
	radio.open_menu()
	game.player.immunity = 0
	game.player.hurt(1000)
	radio._process(.1)
	check(game.state == "death" and game.run_chances_left == 2 and not radio.menu_open,"death consumes a chance and closes radial UI")
	game.continue_after_death()
	check(game.state == "playing" and game.expedition == expedition and expedition.respawn_allowed(game.player.position),"revival preserves region and never bypasses locked gate")
	expedition.tick(2)
	check(not expedition.warnings.is_empty(),"spawn is telegraphed before creating an enemy")
	var enemy_count: int = game.enemies.get_child_count()
	expedition.tick(1)
	check(game.enemies.get_child_count() > enemy_count,"warning produces a budgeted enemy")
	for step in 80: expedition.tick(1)
	check(game.enemies.get_child_count() <= game.mob_limit(),"fixed nests and waves respect mobile enemy capacity")
	for nest in expedition.nests:
		if nest.required: nest.hurt(1000)
	check(expedition.required_destroyed == 7 and not expedition.gate_open,"main nests alone do not open occupied region")
	game.clear_container(game.enemies)
	expedition.warnings.clear()
	expedition.tick(.1)
	check(expedition.gate_open and not game.blocked(expedition.GATE.get_center(),13),"cleared region opens passage and removes collision")
	check(not game.get_node("Arena").route(game.player.position,expedition.EXIT).is_empty(),"opened passage has a navigable path to the exit")
	game.player.position = expedition.CACHE
	var before_cache: int = game.loot.coins
	expedition.tick(.1)
	expedition.tick(.1)
	check(game.loot.coins == before_cache+20,"optional branch reward is collected once")
	var permanent: int = game.progression.coins
	var best: int = game.best
	game.score = 100000
	game.player.position = expedition.EXIT
	expedition.tick(.01)
	expedition.final_boss.hurt(1000000)
	game.pending = 0
	game.clear_container(game.enemies)
	expedition.warnings.clear()
	Input.action_press("interact")
	await physics_frame
	expedition.tick(.016)
	Input.action_release("interact")
	check(game.state == "ended","E at exit marker completes the experimental region")
	if game.state != "ended": game.finish(false,"Falha de interação registrada pelo teste")
	check(game.progression.coins == permanent+game.run_reward and game.run_reward > 0 and game.best == best,"completed canyon pays its final receipt without replacing the campaign record")
	check(game.panel.find_child("RewardValue",true,false).text.contains("COINS") and game.run_rewards.last_receipt.outcome == "victory","result reports the experimental settlement")
	game.restart_current_run()
	check(game.experimental_mode and is_instance_valid(game.expedition),"retry remains experimental")
	game.player.set_physics_process(false)
	game.show_station()
	check(not is_instance_valid(game.expedition) and game.state == "station","return removes communicator and experimental controller")
	game.start_run()
	game.player.set_physics_process(false)
	check(not game.experimental_mode and game.pending == 36,"normal expedition retains original wave flow")
	var old_arena: Node = game.get_node_or_null("Arena")
	if is_instance_valid(old_arena):
		game.remove_child(old_arena)
		old_arena.queue_free()
	game.state = "playing"
	game.experimental_mode = false
	for arena_key: String in ["quarry", "hangars", "reactor", "experimental"]:
		var arena := (load("res://scenes/world/mars_%s.tscn" % arena_key) as PackedScene).instantiate()
		arena.name = "Arena"
		game.add_child(arena)
		arena.apply_to(game)
		var props := arena.get_node("PropsManuais") as Node2D
		var solid_checked := 0
		for child in props.get_children():
			if child is Sprite2D and child.texture != null:
				var fname: String = child.texture.resource_path.get_file()
				if arena.SOLID_MANUAL_PROPS.has(fname):
					var spec: Dictionary = arena.SOLID_MANUAL_PROPS[fname]
					var sc: Vector2 = child.global_scale.abs()
					var center: Vector2 = child.global_position + Vector2(spec.offset.x * sc.x, spec.offset.y * sc.y)
					check(game.blocked(center, 10.0), "%s solid prop blocks actors: %s" % [arena_key, child.name])
					solid_checked += 1
		check(solid_checked > 0, "%s validates solid latas/lapides (%d)" % [arena_key, solid_checked])
		check(not arena.route(arena.get_node("PlayerSpawn").global_position, arena.get_node("Portal").global_position, 14.0).is_empty(), "%s route remains open after solid props" % arena_key)
		game.remove_child(arena)
		arena.free()
	game.queue_free()
	await process_frame
	print("MARS EXPERIMENTAL RESULT: %d failures" % failures)
	quit(1 if failures else 0)
