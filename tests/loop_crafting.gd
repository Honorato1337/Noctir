extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool,text: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+text)
	if not ok: failures += 1
func run() -> void:
	var profile = load("res://scripts/core/progression.gd").new()
	var Recipes = load("res://scripts/station/fabrication.gd")
	var Resources = load("res://scripts/expedition/resource_catalog.gd")
	profile.save_path = "user://loop-crafting-%d.cfg" % Time.get_ticks_usec()
	check(Resources.GENERAL.size() == 2 and Resources.PLANET.size() == 5 and Resources.PLANET.all(func(pair): return pair.size() == 2),"two general minerals and two unique minerals per destination are defined")
	check(Resources.yield_for(3,"hard") > Resources.yield_for(0,"easy") and Resources.yield_for(0,"medium",true) == 2*Resources.yield_for(0,"medium"),"planet difficulty increases yield and dungeons double mineral yield")
	for key in Resources.NAMES: profile.materials[key] = 1000
	check(Recipes.can_build(profile,"weapon_shotgun"),"materials suffice for an unowned weapon")
	check(Recipes.build(profile,"weapon_shotgun") and "shotgun" in profile.owned_weapons and profile.materials.ferrite == 982,"fabrication consumes the listed resources and unlocks the real weapon")
	check(not Recipes.build(profile,"weapon_shotgun") and profile.materials.ferrite == 982,"a completed weapon recipe cannot consume materials twice")
	check(profile.equip_weapon("shotgun") and not profile.equip_weapon("rifle"),"crafted weapons equip while undiscovered weapons cannot be bought through the legacy path")
	check(Recipes.build(profile,"armor_laminate") and profile.armor_id == "armor_laminate","crafting an armor equips it in the persistent loadout")
	check(Recipes.build(profile,"tune_shotgun") and profile.weapon_levels.shotgun == 1 and Recipes.cost(profile,"tune_shotgun").has("cryolite"),"calibration affects the existing weapon level and advances to another planet's minerals")
	var reloaded = load("res://scripts/core/progression.gd").new(); reloaded.save_path = profile.save_path
	check(reloaded.load_profile() == OK and reloaded.armor_id == "armor_laminate" and reloaded.materials == profile.materials and reloaded.blueprints == profile.blueprints,"crafting, armor, materials and recipes survive a profile reload")
	var legacy := ConfigFile.new()
	legacy.set_value("wallet", "coins", 0)
	legacy.set_value("fabrication", "blueprints", PackedStringArray(["armor_laminate"]))
	for material in Resources.NAMES:
		legacy.set_value("materials", material, 100)
	check(reloaded.store.write_file(reloaded.save_path, legacy) == OK and reloaded.load_profile() == OK, "Legacy workshop loads")
	check(reloaded.starter_bonus_claimed and Recipes.can_build(reloaded, "weapon_shotgun") and not Recipes.can_build(reloaded, "tune_shotgun"), "Old plans do not gate crafting or allow tuning an unowned weapon")
	check(reloaded.save_profile() == OK and reloaded.load_profile() == OK and reloaded.starter_bonus_claimed and "armor_laminate" in reloaded.blueprints, "Resaving preserves legacy data and the first-run bonus flag")
	var previous: Dictionary = profile.materials.duplicate(true)
	profile.save_path = "user://missing-crafting-folder-%d/profile.cfg" % Time.get_ticks_usec()
	check(not Recipes.build(profile,"map_scanner") and profile.materials == previous and not profile.crafted.has("map_scanner"),"a failed crafting save rolls back resources and the crafted upgrade together")
	profile.run_in_progress = true
	check(not Recipes.can_build(profile,"map_scanner"),"persistent fabrication is blocked during a run")
	print("LOOP CRAFTING RESULT: %d failures" % failures); quit(1 if failures else 0)
