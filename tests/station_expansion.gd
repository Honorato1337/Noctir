extends SceneTree

var failures := 0
const Profile = preload("res://scripts/core/progression.gd")
const Weapons = preload("res://scripts/combat/weapon_catalog.gd")

func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1

func run() -> void:
	DirAccess.make_dir_recursive_absolute("res://tmp")
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.progression = Profile.new()
	var profile = game.progression
	profile.space_coins = 40
	profile.coins = 1000
	var Recipes = load("res://scripts/station/fabrication.gd")
	profile.blueprints.assign(Recipes.recipes().keys())
	for material in load("res://scripts/expedition/resource_catalog.gd").NAMES: profile.materials[material] = 1000
	for key: String in Weapons.DATA:
		check((key == "original" or Recipes.build(profile,"weapon_"+key,false)) and profile.equip_weapon(key,false),"fabricate and equip class "+key)
	check(profile.sidearm == "sheriff" and profile.primary == "redesigned", "loadout separates sidearms and primary weapons")
	check(profile.upgrade_weapon("rifle",false) and profile.weapon_levels.rifle == 1 and profile.coins == 1000,"workshop calibration uses materials instead of Coins")
	profile.save_path = "res://tmp/station-expansion.cfg"
	check(profile.save_profile() == OK,"save extended loadout")
	var restored = Profile.new()
	restored.save_path = profile.save_path
	restored.load_profile()
	check(restored.sidearm == "sheriff" and restored.primary == "redesigned" and restored.weapon_levels.rifle == 1 and restored.owned_weapons.size() == Weapons.DATA.size(),"loadout, ownership and calibration survive reload")
	var rollback = Profile.new()
	rollback.coins = 100
	rollback.space_coins = 10
	rollback.save_path = "res://nonexistent-station-test/profile.cfg"
	rollback.owned_weapons.append("rifle")
	rollback.blueprints.append("tune_original")
	for material in load("res://scripts/expedition/resource_catalog.gd").NAMES: rollback.materials[material] = 1000
	check(not rollback.equip_weapon("rifle") and rollback.primary.is_empty() and rollback.space_coins == 10,"failed weapon save refunds currency and loadout")
	check(not rollback.upgrade_weapon("original") and rollback.coins == 100 and rollback.weapon_levels.get("original",0) == 0,"failed calibration save rolls back level and cost")
	game.start_run()
	var player = game.player
	player.set_physics_process(false)
	game.clear_container(game.enemies)
	game.clear_container(game.bullets)
	player.equip_weapon("original")
	player.precision_ready = true
	player.fire(player.position,Vector2.RIGHT,false)
	check(is_equal_approx(game.bullets.get_child(0).damage,1.6) and not player.precision_ready,"pistol consumes dash damage passive once")
	game.clear_container(game.bullets)
	player.equip_weapon("shotgun")
	player.fire(player.position,Vector2.RIGHT,false)
	var pellet = game.bullets.get_child(0)
	check(game.bullets.get_child_count() == 5 and pellet.life == 0.45 and pellet.knockback > 0,"shotgun has five short-range knockback pellets")
	check(5*player.shot_damage()/player.fire_interval() > 1.0/0.18,"shotgun rewards landing its complete spread")
	game.clear_container(game.bullets)
	player.equip_weapon("rifle")
	for i in 4: player.fire(player.position,Vector2.RIGHT,false)
	check(game.bullets.get_child(3).pierces == 1 and game.bullets.get_child(3).damage > game.bullets.get_child(0).damage,"fourth rifle shot is stronger and piercing")
	game.clear_container(game.bullets)
	player.equip_weapon("smg")
	for i in 7: player.fire(player.position,Vector2.RIGHT,false)
	check(player.fire(player.position,Vector2.RIGHT,false).size() == 3,"eighth SMG attack becomes a burst")
	game.clear_container(game.bullets)
	player.equip_weapon("machinegun")
	var cold_rate: float = player.fire_interval()
	for i in 15: player.fire(player.position,Vector2.RIGHT,false)
	check(player.fire_interval() <= cold_rate/1.24,"machinegun spins up under sustained fire")
	player._physics_process(0.6)
	check(player.spin == 0,"machinegun cools down when firing stops")
	game.clear_container(game.bullets)
	player.equip_weapon("melee")
	game.spawn_enemy(false)
	var target = game.enemies.get_child(0)
	target.set_physics_process(false)
	target.position = player.position+Vector2(65,0)
	target.health = 100
	target.shield = 0
	player.dash_cd = 1
	player.fire(player.position,Vector2.RIGHT,false)
	check(target.health < 100 and is_equal_approx(player.dash_cd,0.75) and game.bullets.get_child_count() == 0,"melee damages its arc and refunds dash without projectiles")
	player.sidearm = "melee"
	player.primary = "rifle"
	player.switch_weapon()
	check(player.weapon_id == "rifle","swap selects primary")
	player.switch_weapon()
	check(player.weapon_id == "melee","swap returns to reserve")
	for destination in 4:
		game.show_station()
		game.start_run(false,destination*4,"hard","campaign",mini(destination*4+3,game.total_rooms()-1))
		game.player.set_physics_process(false)
		check(game.room == destination*4 and game.planet().name == ["MARTE", "JÚPITER", "NETUNO", "NEXO"][destination] and game.station_expedition and game.run_difficulty == "hard" and game.get_node("Camera2D").zoom == Vector2.ONE,"destination %d loads the correct planet and difficulty" % destination)
		game.room = game.station_last_room
		game.state = "travel"
		game.travel_clock = game.TRAVEL_DURATION
		game._physics_process(0.01)
		check(game.state == "ended" and not game.run_active,"route %d ends before another planet" % destination)
		game.panel.find_child("MenuButton",true,false).pressed.emit()
		check(game.state == "station","route %d returns to a safe station" % destination)
	game.open_station_service("bar")
	game.bartender_story("rumor")
	var first: String = game.panel.find_child("BarStory",true,false).text
	game.bartender_story("rumor")
	check(game.panel.find_child("BarStory",true,false).text != first,"bartender avoids consecutive repeated rumors")
	game.show_station()
	game.start_run(false,0,"medium","endless")
	game.player.set_physics_process(false)
	check(game.run_mode == "endless" and game.room == 0 and not game.station_expedition,"Pluto keeps the existing endless progression")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile.save_path))
	game.queue_free()
	await process_frame
	print("EXPANSION RESULT: %d failures" % failures)
	quit(failures)
