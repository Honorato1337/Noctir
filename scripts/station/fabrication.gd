extends RefCounted
const Resources = preload("res://scripts/expedition/resource_catalog.gd")
const Weapons = preload("res://scripts/combat/weapon_catalog.gd")
static var cache: Dictionary = {}
static func recipes() -> Dictionary:
	if not cache.is_empty(): return cache
	for key: String in Weapons.DATA:
		if key != "original": cache["weapon_"+key] = {"name":Weapons.DATA[key].name,"kind":"weapon","target":key,"cost":{"ferrite":18,"quartz":10,"hematite":6,"scrap":12},"effect":"Construir e liberar esta arma no arsenal."}
		cache["tune_"+key] = {"name":"CALIBRAÇÃO / "+str(Weapons.DATA[key].class),"kind":"calibration","target":key,"cost":{"ferrite":12,"quartz":8,"biomass":8,"olivine":4},"effect":"+6% de dano da arma por nível; até três níveis."}
	cache.armor_laminate = {"name":"TRAJE LAMINADO","kind":"armor","target":"armor_laminate","cost":{"ferrite":24,"hematite":10,"scrap":14},"effect":"+1 coração inicial. Ocupa o slot de armadura."}
	cache.armor_thermal = {"name":"TRAJE BOREAL","kind":"armor","target":"armor_thermal","cost":{"quartz":24,"cryolite":12,"azurite":10,"biomass":12},"effect":"+2 corações iniciais. Ocupa o slot de armadura."}
	cache.map_scanner = {"name":"ANALISADOR GEOLÓGICO","kind":"map","target":"map_scanner","cost":{"quartz":20,"olivine":12,"scrap":16},"effect":"+1 recurso por depósito destruído em qualquer planeta."}
	cache.map_supply = {"name":"RESERVA DE EXPEDIÇÃO","kind":"map","target":"map_supply","cost":{"ferrite":20,"fulgurite":10,"magnetite":8,"biomass":10},"effect":"Comece cada run com um kit médico no primeiro slot."}
	cache.mars_dampener = {"name":"ABAFADOR SÍSMICO","kind":"mars","icon":"scanner","cost":{"hematite":10,"olivine":6,"scrap":8},"effect":"Em Marte Experimental, a pressão dos ninhos sobe a cada 50 s, em vez de 40 s."}
	cache.mars_salvage = {"name":"KIT DE RESGATE","kind":"mars","icon":"scrap","cost":{"hematite":8,"quartz":10,"biomass":8},"effect":"Concluir uma dungeon rende mais 4 sucatas e 4 fibras nos suprimentos do guardião."}
	cache.mars_kit = {"name":"ESCUDO DE POUSO","kind":"mars","icon":"shield","cost":{"olivine":8,"ferrite":12,"biomass":8},"effect":"Comece cada run de Marte Experimental com um escudo no primeiro slot de consumível livre."}
	return cache
static func cost(profile: RefCounted,key: String) -> Dictionary:
	var data: Dictionary = recipes()[key]
	var result: Dictionary = data.cost.duplicate()
	var factor: int = 1+int(profile.weapon_levels.get(data.target,0)) if data.kind == "calibration" else 1
	if data.kind == "calibration" and factor == 2:
		result = {"ferrite":16,"quartz":10,"biomass":8}
		var pair: Array = Resources.PLANET[2 if Weapons.archetype(data.target) in ["smg","machinegun"] else 1]
		for material in pair: result[material] = 6
	elif data.kind == "calibration" and factor == 3:
		result = {"scrap":18,"quartz":12,"biomass":10}
		var pair: Array = Resources.PLANET[4 if Weapons.archetype(data.target) in ["smg","machinegun"] else 3]
		for material in pair: result[material] = 6
	for material in result: result[material] *= factor
	return result
static func complete(profile: RefCounted,key: String) -> bool:
	var data: Dictionary = recipes()[key]
	if data.kind == "weapon": return data.target in profile.owned_weapons
	if data.kind == "calibration": return int(profile.weapon_levels.get(data.target,0)) >= 3
	return int(profile.crafted.get(key,0)) > 0
static func can_build(profile: RefCounted,key: String) -> bool:
	if profile.run_in_progress or not recipes().has(key) or key not in profile.blueprints or complete(profile,key): return false
	var data: Dictionary = recipes()[key]
	if data.kind == "calibration" and data.target not in profile.owned_weapons: return false
	for material in cost(profile,key):
		if int(profile.materials.get(material,0)) < int(cost(profile,key)[material]) and not profile.developer_mode: return false
	return true
static func build(profile: RefCounted,key: String,persist: bool = true) -> bool:
	if not can_build(profile,key): return false
	var before := {"materials":profile.materials.duplicate(true),"owned_weapons":profile.owned_weapons.duplicate(),"weapon_levels":profile.weapon_levels.duplicate(true),"crafted":profile.crafted.duplicate(true),"armor_id":profile.armor_id}
	for material in cost(profile,key):
		if not profile.developer_mode: profile.materials[material] -= int(cost(profile,key)[material])
	var data: Dictionary = recipes()[key]
	profile.crafted[key] = int(profile.crafted.get(key,0))+1
	match data.kind:
		"weapon": profile.owned_weapons.append(data.target)
		"calibration": profile.weapon_levels[data.target] = int(profile.weapon_levels.get(data.target,0))+1
		"armor": profile.armor_id = key
	if persist and profile.save_profile() != OK:
		for field in before: profile.set(field,before[field])
		return false
	return true
static func icon(key: String) -> Texture2D:
	var data: Dictionary = recipes().get(key,{})
	if data.get("kind","") in ["weapon","calibration"]: return Weapons.icon(data.target)
	if data.get("icon","") == "shield": return preload("res://assets/items/shield_32x32.png")
	if data.has("icon"): return Resources.icon(data.icon)
	return Resources.icon("armor" if data.get("kind","") == "armor" else "scanner")
