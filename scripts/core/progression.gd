extends RefCounted

const Cutscenes = preload("res://scripts/narrative/cutscene_catalog.gd")
signal profile_saved
const Skins = preload("res://scripts/core/skin_catalog.gd")
const Weapons = preload("res://scripts/combat/weapon_catalog.gd")
const Store = preload("res://scripts/core/profile_store.gd")
var store := Store.new()
var pending_score_points := 0
var developer_mode := false
var run_in_progress := false
var materials: Dictionary = {}
var starter_bonus_claimed := false
# Preserve legacy profile data when resaving.
var blueprints: Array[String] = []
var crafted: Dictionary = {}
var armor_id := ""
var lore_documents: Array[String] = []
var mission_progress: Dictionary = {}
var best_record := 0

func refill_developer() -> void:
	if developer_mode:
		coins = 1000000000000
		space_coins = 1000000000000
		prestige = 1000000000000
		for key: String in levels: levels[key] = max_level(key)
		for ability: Dictionary in ABILITIES: abilities[ability.key] = ability.prices.size()
		for key: String in Weapons.DATA: weapon_levels[key] = 3
		for key: String in preload("res://scripts/expedition/resource_catalog.gd").NAMES: materials[key] = 1000000000000
		for key: String in preload("res://scripts/station/fabrication.gd").recipes():
			if preload("res://scripts/station/fabrication.gd").recipes()[key].kind in ["armor","map","mars"]: crafted[key] = 1

func currency_text(currency: String) -> String:
	return "∞" if developer_mode else str(get(currency))
const SHOTGUN_COST := 3
var owned_weapons: Array[String] = ["original"]
var selected_weapon := "original"
var sidearm := "original"
var primary := ""
var weapon_levels: Dictionary = {}

const POINTS_PER_COIN := 100
const PRESTIGE_COST := 1000
const MAX_WALLET := 0x7FFFFFFFFFFFFFFF
const ABILITIES = [
	{"key": "pickup", "name": "CAMPO MAGNÉTICO", "effect": "+40 px de atração de moedas e itens por nível.", "prices": [1, 2, 3, 4, 5]},
	{"key": "berserk", "name": "BERSERK", "effect": "[F] Disparos automáticos em 360° por 6 s. Uma ativação por run.", "prices": [3]}
]
const CORE_UPGRADES = [
	{"key": "health", "name": "BLINDAGEM", "effect": "+1 de vida máxima por nível", "prices": [45, 100, 180]},
	{"key": "damage", "name": "NÚCLEO DE PLASMA", "effect": "+10% de dano inicial por nível", "prices": [30, 55, 90, 140, 210]},
	{"key": "rate", "name": "GATILHO REFINADO", "effect": "+4% de cadência inicial por nível", "prices": [35, 75, 135]},
	{"key": "speed", "name": "BOTAS ORBITAIS", "effect": "Movimento com retornos menores", "prices": [25, 60, 110]},
	{"key": "dash", "name": "PROPULSOR AUXILIAR", "effect": "Reduz a recarga sem zerá-la", "prices": [30, 65, 120]},
	{"key": "time", "name": "RESERVA TEMPORAL", "effect": "Aumenta o tempo das arenas com cronômetro.", "prices": [25, 55, 100]}
]
const FIELD_UPGRADES = [
	{"key": "mining", "name": "PERFURAÇÃO", "effect": "Tiros causam mais dano a depósitos de minério.", "prices": [40, 100]},
	{"key": "device_life", "name": "BATERIA DE CAMPO", "effect": "Minas, torretas e balizas ficam ativas por mais tempo.", "prices": [35, 80, 145]}
]
const UPGRADES = CORE_UPGRADES + FIELD_UPGRADES

var seen_cutscenes: Array[String] = []
var owned_skins: Array[String] = ["astronaut"]
var selected_skin := "astronaut"
var coins := 0
var space_coins := 0
var prestige := 0
var prestige_cycles := 0
var remainder := 0
var levels: Dictionary = {}
var abilities: Dictionary = {"pickup": 0, "berserk": 0}
var save_path := "user://progression.cfg"
var last_save_error := OK

func _init() -> void:
	for upgrade: Dictionary in UPGRADES:
		levels[upgrade.key] = 0

func load_profile() -> Error:
	var loaded := store.load_file(save_path)
	if loaded.error != OK:
		last_save_error = loaded.error if store.temporary else OK
		return loaded.error
	var file: ConfigFile = loaded.config
	coins = valid_int(file.get_value("wallet", "coins", 0), 0, MAX_WALLET)
	space_coins = valid_int(file.get_value("wallet", "space_coins", 0), 0, MAX_WALLET)
	prestige = valid_int(file.get_value("wallet", "prestige", 0), 0, MAX_WALLET)
	prestige_cycles = maxi(0, file.get_value("wallet", "prestige_cycles", 0)) if typeof(file.get_value("wallet", "prestige_cycles", 0)) == TYPE_INT else 0
	remainder = valid_int(file.get_value("wallet", "remainder", 0), 0, POINTS_PER_COIN - 1)
	for upgrade: Dictionary in UPGRADES:
		levels[upgrade.key] = valid_int(file.get_value("upgrades", upgrade.key, 0), 0, max_level(upgrade.key))
	for ability: Dictionary in ABILITIES:
		abilities[ability.key] = valid_int(file.get_value("abilities", ability.key, 0), 0, ability.prices.size())
	seen_cutscenes.clear()
	var seen: Variant = file.get_value("narrative", "seen_cutscenes", [])
	if seen is Array or seen is PackedStringArray:
		for id in seen:
			if id is String and Cutscenes.has_cutscene(id) and id not in seen_cutscenes:
				seen_cutscenes.append(id)
	owned_skins = ["astronaut"]
	var stored: Variant = file.get_value("cosmetics","owned",PackedStringArray())
	if stored is Array or stored is PackedStringArray:
		for key in stored:
			if key is String and Skins.DATA.has(key) and key not in owned_skins: owned_skins.append(key)
	var chosen: Variant = file.get_value("cosmetics","selected","astronaut")
	selected_skin = chosen if chosen is String and chosen in owned_skins else "astronaut"
	owned_weapons = ["original"]
	var stored_weapons: Variant = file.get_value("equipment","owned",PackedStringArray())
	if stored_weapons is Array or stored_weapons is PackedStringArray:
		for key in stored_weapons:
			if key is String and Weapons.DATA.has(key) and key not in owned_weapons: owned_weapons.append(key)
	var equipped: Variant = file.get_value("equipment","selected","original")
	selected_weapon = equipped if equipped is String and equipped in owned_weapons else "original"
	var saved_side: Variant = file.get_value("equipment","sidearm","original")
	sidearm = saved_side if saved_side is String and Weapons.is_sidearm(saved_side) and saved_side in owned_weapons else "original"
	var saved_primary: Variant = file.get_value("equipment","primary",selected_weapon)
	primary = saved_primary if saved_primary is String and saved_primary in owned_weapons and not Weapons.is_sidearm(saved_primary) else ""
	if selected_weapon not in [sidearm,primary]: selected_weapon = sidearm
	for key: String in Weapons.DATA:
		weapon_levels[key] = valid_int(file.get_value("weapon_upgrades",key,0),0,3)
	var ResourceCatalog = preload("res://scripts/expedition/resource_catalog.gd")
	materials.clear()
	for key: String in ResourceCatalog.NAMES: materials[key] = valid_int(file.get_value("materials",key,0),0,1000000000)
	blueprints.clear()
	var saved_diagrams: Variant = file.get_value("fabrication","blueprints",PackedStringArray())
	if saved_diagrams is Array or saved_diagrams is PackedStringArray:
		for key in saved_diagrams:
			if key is String and key.length() <= 80 and key not in blueprints: blueprints.append(key)
	var claimed: Variant = file.get_value("fabrication","starter_bonus_claimed",not blueprints.is_empty())
	starter_bonus_claimed = claimed if claimed is bool else not blueprints.is_empty()
	crafted.clear()
	if file.has_section("crafted"):
		for key in file.get_section_keys("crafted"): crafted[key] = valid_int(file.get_value("crafted",key,0),0,3)
	var saved_armor: Variant = file.get_value("fabrication","armor","")
	armor_id = saved_armor if saved_armor is String and saved_armor in ["armor_laminate","armor_thermal"] and int(crafted.get(saved_armor,0)) > 0 else ""
	lore_documents.clear()
	var saved_lore: Variant = file.get_value("archive","documents",PackedStringArray())
	if saved_lore is Array or saved_lore is PackedStringArray:
		for key in saved_lore:
			if key is String and key.length() <= 80 and key not in lore_documents: lore_documents.append(key)
	mission_progress = {"kind":str(file.get_value("mission","kind","")),"progress":valid_int(file.get_value("mission","progress",0),0,1000000),"target":valid_int(file.get_value("mission","target",0),0,1000000),"completed":file.get_value("mission","completed",false) == true,"reward":1}
	best_record = valid_int(file.get_value("record","best",0),0,MAX_WALLET)
	if int(loaded.version) == 0 or not store.recovery_source.is_empty():
		save_profile()
	return OK

func valid_int(value: Variant, minimum: int, maximum: int) -> int:
	return clampi(value, minimum, maximum) if typeof(value) == TYPE_INT else minimum

func save_profile() -> Error:
	if run_in_progress: return ERR_BUSY
	if developer_mode:
		refill_developer()
		last_save_error = OK
		return OK
	var file := ConfigFile.new()
	file.set_value("narrative", "seen_cutscenes", PackedStringArray(seen_cutscenes))
	for key: String in materials: file.set_value("materials",key,materials[key])
	file.set_value("fabrication","starter_bonus_claimed",starter_bonus_claimed)
	file.set_value("fabrication","blueprints",PackedStringArray(blueprints))
	file.set_value("fabrication","armor",armor_id)
	for key: String in crafted: file.set_value("crafted",key,crafted[key])
	file.set_value("archive","documents",PackedStringArray(lore_documents))
	for key: String in mission_progress: file.set_value("mission",key,mission_progress[key])
	file.set_value("record","best",best_record)
	file.set_value("equipment","owned",PackedStringArray(owned_weapons))
	file.set_value("equipment","selected",selected_weapon)
	file.set_value("equipment","sidearm",sidearm)
	file.set_value("equipment","primary",primary)
	for key: String in weapon_levels: file.set_value("weapon_upgrades",key,weapon_levels[key])
	file.set_value("cosmetics","owned",PackedStringArray(owned_skins))
	file.set_value("cosmetics","selected",selected_skin)
	file.set_value("wallet", "coins", coins)
	file.set_value("wallet", "space_coins", space_coins)
	file.set_value("wallet", "prestige", prestige)
	file.set_value("wallet", "prestige_cycles", prestige_cycles)
	file.set_value("wallet", "remainder", remainder)
	for key: String in levels:
		file.set_value("upgrades", key, levels[key])
	for key: String in abilities:
		file.set_value("abilities", key, abilities[key])
	last_save_error = store.write_file(save_path, file)
	if last_save_error == OK: profile_saved.emit()
	return last_save_error

func mark_cutscene_seen(id: String) -> bool:
	if not Cutscenes.has_cutscene(id):
		return false
	if id in seen_cutscenes:
		return true
	seen_cutscenes.append(id)
	if run_in_progress:
		return true
	if save_profile() != OK:
		seen_cutscenes.erase(id)
		return false
	return true

func equip_weapon(key: String, persist: bool = true) -> bool:
	if not Weapons.DATA.has(key): return false
	if key not in owned_weapons and not developer_mode: return false
	var cost: int = int(Weapons.DATA[key].cost) if key not in owned_weapons else 0
	if space_coins < cost: return false
	var previous_owned := owned_weapons.duplicate()
	var previous_selected := selected_weapon
	var previous_side := sidearm
	var previous_primary := primary
	space_coins -= cost
	if key not in owned_weapons: owned_weapons.append(key)
	selected_weapon = key
	if Weapons.is_sidearm(key): sidearm = key
	else: primary = key
	if persist and save_profile() != OK:
		space_coins += cost
		owned_weapons = previous_owned
		selected_weapon = previous_selected
		sidearm = previous_side
		primary = previous_primary
		return false
	return true

func weapon_price(key: String) -> int:
	if key not in owned_weapons or int(weapon_levels.get(key,0)) >= 3: return -1
	return [60,140,260][int(weapon_levels.get(key,0))]

func upgrade_weapon(key: String, persist: bool = true) -> bool:
	return preload("res://scripts/station/fabrication.gd").build(self,"tune_"+key,persist)

func equip_skin(key: String, persist: bool = true) -> bool:
	if not Skins.DATA.has(key): return false
	var cost: int = 0 if key in owned_skins else int(Skins.DATA[key].cost)
	if prestige < cost: return false
	var previous_owned := owned_skins.duplicate()
	var previous_selected := selected_skin
	prestige -= cost
	if key not in owned_skins: owned_skins.append(key)
	selected_skin = key
	if persist and save_profile() != OK:
		prestige += cost
		owned_skins = previous_owned
		selected_skin = previous_selected
		return false
	return true

func award_score(points: int, persist: bool = true) -> int:
	if developer_mode: return 0
	var previous_coins := coins
	var previous_remainder := remainder
	var total := maxi(0, points) + remainder
	var reward := total / POINTS_PER_COIN
	remainder = total % POINTS_PER_COIN
	coins += reward
	if persist and save_profile() != OK:
		coins = previous_coins
		remainder = previous_remainder
		pending_score_points += maxi(0, points)
		return 0
	return reward

func retry_score_reward() -> int:
	var points := pending_score_points
	if points <= 0: return 0
	pending_score_points = 0
	return award_score(points)

func price(index: int) -> int:
	if index < 0 or index >= UPGRADES.size():
		return -1
	var upgrade: Dictionary = UPGRADES[index]
	var level: int = levels[upgrade.key]
	if level >= max_level(upgrade.key):
		return -1
	return int(upgrade.prices[level]) if level < upgrade.prices.size() else int(upgrade.prices[-1]) + (level - upgrade.prices.size() + 1) * 80

func award_space_coins(amount: int, persist: bool = true) -> int:
	if developer_mode:
		refill_developer()
		return maxi(0,amount)
	var before := space_coins
	space_coins += mini(maxi(0, amount), MAX_WALLET - space_coins)
	if persist and save_profile() != OK:
		space_coins = before
		return 0
	return space_coins - before

func maxed_attributes() -> int:
	var total := 0
	for upgrade: Dictionary in CORE_UPGRADES:
		if int(levels[upgrade.key]) == max_level(upgrade.key):
			total += 1
	return total

func can_prestige() -> bool:
	return coins >= PRESTIGE_COST and maxed_attributes() == CORE_UPGRADES.size()

func reset_for_prestige(persist: bool = true) -> bool:
	if not can_prestige():
		return false
	var previous_levels := levels.duplicate()
	coins -= PRESTIGE_COST
	prestige += 1
	prestige_cycles += 1
	for upgrade: Dictionary in CORE_UPGRADES:
		levels[upgrade.key] = 0
	if persist and save_profile() != OK:
		coins += PRESTIGE_COST
		prestige -= 1
		prestige_cycles -= 1
		levels = previous_levels
		return false
	return true

func buy(index: int, persist: bool = true) -> bool:
	if run_in_progress: return false
	var cost := price(index)
	if cost < 0 or coins < cost:
		return false
	var key: String = UPGRADES[index].key
	coins -= cost
	levels[key] += 1
	if persist and save_profile() != OK:
		coins += cost
		levels[key] -= 1
		return false
	return true

func apply_to(player: Node2D) -> void:
	player.set_skin(selected_skin)
	player.shotgun_owned = "shotgun" in owned_weapons
	player.available_weapons = owned_weapons.duplicate()
	player.sidearm = sidearm
	player.primary = primary
	player.weapon_levels = weapon_levels.duplicate()
	player.equip_weapon(selected_weapon)
	# Called only on a fresh player instance; temporary run modules stay separate.
	player.max_health += int(levels.health) + prestige_cycles
	player.health = player.max_health
	player.damage *= 1.0 + int(levels.damage) * 0.10 + prestige_cycles * 0.10
	player.interval /= 1.0 + int(levels.rate) * 0.04
	player.speed *= movement_factor(int(levels.speed))
	player.dash_recharge *= dash_factor(int(levels.dash))
	player.pickup_bonus = int(abilities.pickup) * 40.0
	if armor_id in ["armor_laminate","armor_thermal"]:
		player.max_health += 2 if armor_id == "armor_thermal" else 1
		player.health = player.max_health

func ability_price(index: int) -> int:
	if index < 0 or index >= ABILITIES.size():
		return -1
	var ability: Dictionary = ABILITIES[index]
	var level: int = abilities[ability.key]
	return -1 if level >= ability.prices.size() else int(ability.prices[level])

func buy_ability(index: int, persist: bool = true) -> bool:
	var cost := ability_price(index)
	if cost < 0 or space_coins < cost:
		return false
	var key: String = ABILITIES[index].key
	space_coins -= cost
	abilities[key] += 1
	if persist and save_profile() != OK:
		space_coins += cost
		abilities[key] -= 1
		return false
	return true

func upgrade_preview(key: String) -> String:
	var level: int = levels[key]
	if level >= max_level(key): return "Nível máximo."
	return "%s → %s" % [attribute_value(key,level),attribute_value(key,level+1)]

func attribute_value(key: String, level: int) -> String:
	match key:
		"health": return "+%d vida" % level
		"damage": return "+%d%%" % (level * 10)
		"rate": return "+%d%%" % (level * 4)
		"speed": return "+%d%%" % roundi((movement_factor(level) - 1) * 100)
		"dash": return "−%d%%" % roundi((1 - dash_factor(level)) * 100)
		"time": return "+%d s" % (level * 2)
		"mining": return ("+%.1f" % mining_bonus(level)).replace(".",",")
		"device_life": return "+%d%%" % roundi((device_duration_factor(level)-1.0)*100.0)
	return ""

func mining_bonus(level: int) -> float:
	return level * .5

func device_duration_factor(level: int) -> float:
	return 1.0 + level * .15

func max_level(key: String) -> int:
	for upgrade: Dictionary in FIELD_UPGRADES:
		if upgrade.key == key:
			return upgrade.prices.size()
	for upgrade: Dictionary in CORE_UPGRADES:
		if upgrade.key == key:
			return upgrade.prices.size() + prestige_cycles
	return 0

func dash_factor(level: int) -> float:
	return (1.0 - mini(level, 3) * .06) / (1.0 + maxi(level - 3, 0) * .06)

func enemy_health_factor() -> float:
	return 1.0 + prestige_cycles * .18

func movement_factor(level: int) -> float:
	var extra := maxi(0, level - 3)
	return 1 + mini(level, 3) * .04 + extra * .04 / (1 + extra * .04)
