extends RefCounted

const Cutscenes = preload("res://scripts/cutscene_catalog.gd")
const Skins = preload("res://scripts/skin_catalog.gd")
const Weapons = preload("res://scripts/weapon_catalog.gd")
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
const UPGRADES = [
	{"key": "health", "name": "BLINDAGEM", "effect": "+1 de vida máxima por nível", "prices": [45, 100, 180]},
	{"key": "damage", "name": "NÚCLEO DE PLASMA", "effect": "+5% de dano inicial por nível", "prices": [30, 55, 90, 140, 210]},
	{"key": "rate", "name": "GATILHO REFINADO", "effect": "+4% de cadência inicial por nível", "prices": [35, 75, 135]},
	{"key": "speed", "name": "BOTAS ORBITAIS", "effect": "Movimento com retornos menores", "prices": [25, 60, 110]},
	{"key": "dash", "name": "PROPULSOR AUXILIAR", "effect": "Reduz a recarga sem zerá-la", "prices": [30, 65, 120]},
	{"key": "time", "name": "RESERVA TEMPORAL", "effect": "+2 segundos por arena por nível", "prices": [25, 55, 100]}
]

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
	var file := ConfigFile.new()
	var error := file.load(save_path)
	if error != OK:
		return error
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
	sidearm = saved_side if saved_side in ["original","melee"] and saved_side in owned_weapons else "original"
	var saved_primary: Variant = file.get_value("equipment","primary",selected_weapon)
	primary = saved_primary if saved_primary is String and saved_primary in owned_weapons and saved_primary not in ["original","melee"] else ""
	if selected_weapon not in [sidearm,primary]: selected_weapon = sidearm
	for key: String in Weapons.DATA:
		weapon_levels[key] = valid_int(file.get_value("weapon_upgrades",key,0),0,3)
	return OK

func valid_int(value: Variant, minimum: int, maximum: int) -> int:
	return clampi(value, minimum, maximum) if typeof(value) == TYPE_INT else minimum

func save_profile() -> Error:
	var file := ConfigFile.new()
	file.set_value("narrative", "seen_cutscenes", PackedStringArray(seen_cutscenes))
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
	# Replace the old profile only after the complete new file has been written.
	last_save_error = file.save(save_path + ".tmp")
	if last_save_error == OK:
		last_save_error = DirAccess.rename_absolute(ProjectSettings.globalize_path(save_path + ".tmp"), ProjectSettings.globalize_path(save_path))
	return last_save_error

func mark_cutscene_seen(id: String) -> bool:
	if not Cutscenes.has_cutscene(id):
		return false
	if id in seen_cutscenes:
		return true
	seen_cutscenes.append(id)
	if save_profile() != OK:
		seen_cutscenes.erase(id)
		return false
	return true

func equip_weapon(key: String, persist: bool = true) -> bool:
	if not Weapons.DATA.has(key): return false
	var cost: int = int(Weapons.DATA[key].cost) if key not in owned_weapons else 0
	if space_coins < cost: return false
	var previous_owned := owned_weapons.duplicate()
	var previous_selected := selected_weapon
	var previous_side := sidearm
	var previous_primary := primary
	space_coins -= cost
	if key not in owned_weapons: owned_weapons.append(key)
	selected_weapon = key
	if key in ["original","melee"]: sidearm = key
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
	var cost := weapon_price(key)
	if cost < 0 or coins < cost: return false
	coins -= cost
	weapon_levels[key] = int(weapon_levels.get(key,0)) + 1
	if persist and save_profile() != OK:
		coins += cost
		weapon_levels[key] -= 1
		return false
	return true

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
	var total := maxi(0, points) + remainder
	var reward := total / POINTS_PER_COIN
	remainder = total % POINTS_PER_COIN
	coins += reward
	if persist:
		save_profile()
	return reward

func price(index: int) -> int:
	if index < 0 or index >= UPGRADES.size():
		return -1
	var upgrade: Dictionary = UPGRADES[index]
	var level: int = levels[upgrade.key]
	if level >= max_level(upgrade.key):
		return -1
	return int(upgrade.prices[level]) if level < upgrade.prices.size() else int(upgrade.prices[-1]) + (level - upgrade.prices.size() + 1) * 80

func award_space_coins(amount: int, persist: bool = true) -> int:
	var before := space_coins
	space_coins += mini(maxi(0, amount), MAX_WALLET - space_coins)
	if persist:
		save_profile()
	return space_coins - before

func maxed_attributes() -> int:
	var total := 0
	for upgrade: Dictionary in UPGRADES:
		if int(levels[upgrade.key]) == max_level(upgrade.key):
			total += 1
	return total

func can_prestige() -> bool:
	return coins >= PRESTIGE_COST and maxed_attributes() == UPGRADES.size()

func reset_for_prestige(persist: bool = true) -> bool:
	if not can_prestige():
		return false
	var previous_levels := levels.duplicate()
	coins -= PRESTIGE_COST
	prestige += 1
	prestige_cycles += 1
	for key: String in levels:
		levels[key] = 0
	if persist and save_profile() != OK:
		coins += PRESTIGE_COST
		prestige -= 1
		prestige_cycles -= 1
		levels = previous_levels
		return false
	return true

func buy(index: int, persist: bool = true) -> bool:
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
	player.damage *= 1.0 + int(levels.damage) * 0.05 + prestige_cycles * 0.10
	player.interval /= 1.0 + int(levels.rate) * 0.04
	player.speed *= movement_factor(int(levels.speed))
	player.dash_recharge *= dash_factor(int(levels.dash))
	player.pickup_bonus = int(abilities.pickup) * 40.0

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

func bonus_text(key: String) -> String:
	var level: int = levels[key]
	match key:
		"health": return "Bônus atual: +%d de vida" % level
		"damage": return "Bônus atual: +%d%% de dano" % (level * 5)
		"rate": return "Bônus atual: +%d%% de cadência" % (level * 4)
		"speed": return "Bônus atual: +%d%% de movimento" % roundi((movement_factor(level) - 1) * 100)
		"dash": return "Bônus atual: -%d%% de recarga" % roundi((1 - dash_factor(level)) * 100)
		"time": return "Bônus atual: +%ds por arena" % (level * 2)
	return ""

func max_level(key: String) -> int:
	for upgrade: Dictionary in UPGRADES:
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
