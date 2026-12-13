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
	game.progression = load("res://scripts/core/progression.gd").new()
	game.start_run()
	game.player.set_physics_process(false)
	game.clear_container(game.bullets)
	var player = game.player
	check(player.weapon_id == "original" and player.fire(player.position,Vector2.RIGHT,false).size() == 1, "run starts with original single-shot weapon")
	check(is_equal_approx(player.fire_interval(),.18), "original cadence restored")
	game.show_permanent_shop()
	game.set_permanent_tab("equipment")
	game.progression.space_coins = 2
	game.progression.coins = 777
	game.loot.coins = 100
	check(not game.equip_player_weapon("shotgun") and game.state == "station_workshop", "undiscovered weapon opens the fabrication screen")
	var Recipes = load("res://scripts/station/fabrication.gd")
	game.progression.blueprints.append("weapon_shotgun")
	for material in Recipes.cost(game.progression,"weapon_shotgun"): game.progression.materials[material] = 100
	check(Recipes.build(game.progression,"weapon_shotgun",false),"shotgun is built with its diagram and materials")
	game.show_permanent_shop(); game.set_permanent_tab("equipment")
	if "--preview" in OS.get_cmdline_user_args():
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/weapon-equipment-purchase.png")
	check(game.equip_player_weapon("shotgun") and game.progression.space_coins == 2, "equipping the crafted shotgun preserves SpaceCoin")
	check(game.progression.coins == 777 and game.loot.coins == 100, "equipment never spends ordinary coins")
	check(game.equip_player_weapon("original") and game.equip_player_weapon("shotgun") and game.progression.space_coins == 2, "owned weapon re-equips without another charge")
	game.start_run()
	game.player.set_physics_process(false)
	player = game.player
	game.clear_container(game.bullets)
	var shots: Array[Vector2] = player.fire(player.position,Vector2.RIGHT,false)
	check(shots.size() == 5 and game.bullets.get_child_count() == 5, "shotgun emits five pellets")
	check(shots[1].y > 0 and shots[2].y < 0, "pellets fan out on both sides")
	check(player.fire_interval() >= .45, "slower base cadence")
	player._process(.15)
	check(player.weapon_frame() == 0 and player.weapon_sprite.texture == player.Weapons.icon("shotgun") and player.weapon_animation < 0.5, "shotgun uses the replacement still while its recoil timer advances")
	check(not player.weapon_sprite.flip_h, "right-facing shotgun stays aligned to rightward aim")
	game.state = "paused"
	var recoil_time: float = player.weapon_animation
	player._process(1)
	check(player.weapon_animation == recoil_time, "shot recoil freezes on pause")
	game.state = "playing"
	game.apply_upgrade("spread")
	check(player.fire(player.position,Vector2.RIGHT,false).size() == 7, "Prisma adds two pellets")
	game.clear_container(game.bullets)
	player.echo_frames.assign([{"t":0.0,"pos":player.position,"health":5,"shots":shots,"damage":1.0,"weapon_frame":0,"weapon_flash":true,"weapon_id":"shotgun"},{"t":100.0,"pos":player.position,"shots":[],"damage":1.0}])
	player._physics_process(.01)
	player.update_animation()
	check(game.bullets.get_child_count() == 5 and player.echo_weapon_sprite.texture == player.Weapons.icon("shotgun") and player.echo_muzzle.lit, "Echo replays five pellets with the same art and flash")
	game.apply_upgrade("rate")
	var shotgun_interval: float = player.fire_interval()
	player.equip_weapon("original")
	check(player.fire_interval() < .18, "switching retains rate upgrades on original gun")
	player.equip_weapon("shotgun")
	check(is_equal_approx(player.fire_interval(),shotgun_interval), "switching retains shotgun rate upgrades")
	game.start_room()
	check(player.weapon_id == "shotgun" and player.shotgun_owned, "purchased equipment persists between arenas")
	game.start_run(false,0,"medium","endless")
	check(game.player.weapon_id == "shotgun" and game.player.shotgun_owned, "new runs retain permanent purchase and selected weapon")
	var survival_size: Vector2 = game.get_node("Arena/Floor").size
	var survival_cover_count: int = game.obstacles.size()
	var survival_sector: int = game.get_node("Arena").sector_index
	game.run_mode = "campaign"
	game.room = 12
	game.start_room()
	check(game.get_node("Arena/Floor").size == survival_size and game.obstacles.size() == survival_cover_count
		and game.get_node("Arena").sector_index != survival_sector, "arena 13 has a large floor, eight covers and its own Nexo tileset")
	check(not game.blocked(game.player.position,20) and not game.get_node("Arena").route(game.player.position,game.portal,46).is_empty(), "final arena has clear spawn and navigable extraction")
	if "--preview" in OS.get_cmdline_user_args():
		game.show_permanent_shop()
		game.set_permanent_tab("equipment")
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/weapon-equipment-shop.png")
		game.start_run()
		game.player.immunity = 999
		game.player.aim = Vector2.RIGHT
		game.player.fire(game.player.position,Vector2.RIGHT,false)
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://tmp/shotgun-final-arena.png")
	DirAccess.make_dir_recursive_absolute("res://tmp")
	var Profile = load("res://scripts/core/progression.gd")
	var saved = Profile.new()
	saved.save_path = "res://tmp/weapon-test.cfg"
	saved.space_coins = 5
	saved.owned_weapons.append("shotgun")
	check(saved.equip_weapon("shotgun") and saved.space_coins == 5, "permanent equipment saves atomically without a new charge")
	var loaded = Profile.new()
	loaded.save_path = saved.save_path
	loaded.load_profile()
	check(loaded.selected_weapon == "shotgun" and "shotgun" in loaded.owned_weapons and loaded.space_coins == 5, "ownership and selection survive save/load")
	var failure = Profile.new()
	failure.space_coins = 5
	failure.save_path = "res://missing-weapon-directory/profile.cfg"
	failure.owned_weapons.append("shotgun")
	check(not failure.equip_weapon("shotgun") and failure.space_coins == 5 and failure.selected_weapon == "original" and "shotgun" in failure.owned_weapons, "failed save rolls back selection without removing owned equipment")
	var legacy := ConfigFile.new()
	legacy.set_value("wallet","coins",123)
	legacy.save("res://tmp/weapon-legacy.cfg")
	var migrated = Profile.new()
	migrated.save_path = "res://tmp/weapon-legacy.cfg"
	migrated.load_profile()
	check(migrated.selected_weapon == "original" and migrated.coins == 123, "older profiles retain progress and original weapon")
	for upgrade in Profile.UPGRADES: loaded.levels[upgrade.key] = loaded.max_level(upgrade.key)
	loaded.coins = 1000
	check(loaded.reset_for_prestige(false) and "shotgun" in loaded.owned_weapons and loaded.selected_weapon == "shotgun", "Prestige preserves equipment")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(saved.save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("res://tmp/weapon-legacy.cfg"))
	game.queue_free()
	await process_frame
	quit(failures)
