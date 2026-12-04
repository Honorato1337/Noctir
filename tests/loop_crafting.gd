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
	check(not Recipes.can_build(profile,"weapon_shotgun"),"materials alone cannot bypass a missing diagram")
	profile.blueprints.append("weapon_shotgun")
	check(Recipes.build(profile,"weapon_shotgun") and "shotgun" in profile.owned_weapons and profile.materials.ferrite == 982,"fabrication consumes the listed resources and unlocks the real weapon")
	check(not Recipes.build(profile,"weapon_shotgun") and profile.materials.ferrite == 982,"a completed weapon recipe cannot consume materials twice")
	check(profile.equip_weapon("shotgun") and not profile.equip_weapon("rifle"),"crafted weapons equip while undiscovered weapons cannot be bought through the legacy path")
	profile.blueprints.append("armor_laminate")
	check(Recipes.build(profile,"armor_laminate") and profile.armor_id == "armor_laminate","crafting an armor equips it in the persistent loadout")
	profile.blueprints.append("tune_shotgun")
	check(Recipes.build(profile,"tune_shotgun") and profile.weapon_levels.shotgun == 1 and Recipes.cost(profile,"tune_shotgun").has("cryolite"),"calibration affects the existing weapon level and advances to another planet's minerals")
	var reloaded = load("res://scripts/core/progression.gd").new(); reloaded.save_path = profile.save_path
	check(reloaded.load_profile() == OK and reloaded.armor_id == "armor_laminate" and reloaded.materials == profile.materials and reloaded.blueprints == profile.blueprints,"crafting, armor, materials and recipes survive a profile reload")
	profile.blueprints.append("map_scanner")
	var previous: Dictionary = profile.materials.duplicate(true)
	profile.save_path = "user://missing-crafting-folder-%d/profile.cfg" % Time.get_ticks_usec()
	check(not Recipes.build(profile,"map_scanner") and profile.materials == previous and not profile.crafted.has("map_scanner"),"a failed crafting save rolls back resources and the crafted upgrade together")
	profile.run_in_progress = true
	check(not Recipes.can_build(profile,"map_scanner"),"persistent fabrication is blocked during a run")
	print("LOOP CRAFTING RESULT: %d failures" % failures); quit(1 if failures else 0)
