extends RefCounted

const I18n = preload("res://scripts/core/i18n.gd")
const Icons = preload("res://scripts/ui/menu_visuals.gd")
const Progression = preload("res://scripts/core/progression.gd")

static func refresh(game: Node2D) -> void:
	var skills: Array[Dictionary] = []
	var skins: Array[Dictionary] = []
	var weapons: Array[Dictionary] = []
	var profile = game.progression
	for index in Progression.ABILITIES.size():
		var ability: Dictionary = Progression.ABILITIES[index]
		var level: int = profile.abilities[ability.key]
		var cost: int = profile.ability_price(index)
		var magnetic: bool = ability.key == "pickup"
		skills.append({
			"key":"Ability_"+ability.key,"title":I18n.t(ability.name),"icon":Icons.icon("magnet" if magnetic else "bolt"),
			"state":"%d/%d" % [level,ability.prices.size()] if magnetic else I18n.t("ADQUIRIDO" if level > 0 else "DISPONÍVEL"),
			"detail":I18n.t("Atrai Coins e itens de mais longe." if magnetic else "Disparos em todas as direções. Uma ativação por run."),
			"summary":I18n.t("ALCANCE EXTRA  +%d px" % (level*40) if magnetic else "COMANDO  [%s]" % game.controls.hint("berserk")),
			"action":I18n.t("NÍVEL MÁXIMO" if magnetic else "ADQUIRIDO") if cost < 0 else "%d SPACECOIN" % cost,
			"disabled":cost < 0 or profile.space_coins < cost,"callback":game.buy_ability.bind(index)
		})
	var number := 0
	for key: String in Progression.Skins.DATA:
		number += 1
		var appearance: Dictionary = Progression.Skins.DATA[key]
		var equipped: bool = profile.selected_skin == key
		var owned: bool = key in profile.owned_skins
		skins.append({
			"key":"Skin_"+key,"title":I18n.t("APARÊNCIA %02d" % number),"icon":appearance.frames.get_frame_texture(&"walk",0),
			"animation":appearance.frames,
			"state":I18n.t("EQUIPADA" if equipped else ("ADQUIRIDA" if owned else "1 PRESTÍGIO")),
			"detail":I18n.t("Aparência para a próxima run."),
			"action":I18n.t("EQUIPADA" if equipped else ("EQUIPAR" if owned else "COMPRAR / 1 PRESTÍGIO")),
			"disabled":equipped or (not owned and profile.prestige < 1),"callback":game.equip_player_skin.bind(key)
		})
	for key: String in ["original","shotgun"]:
		var weapon: Dictionary = Progression.Weapons.DATA[key]
		var equipped: bool = profile.selected_weapon == key
		var owned: bool = key in profile.owned_weapons
		weapons.append({
			"key":"Weapon_"+key,"title":I18n.t(str(weapon.class)).to_upper(),"icon":Progression.Weapons.icon(key),
			"state":I18n.t("EQUIPADA" if equipped else ("ADQUIRIDA" if owned else "FABRICAÇÃO")),
			"detail":I18n.t("Precisão contra um alvo." if key == "original" else "Cinco chumbos. Forte de perto."),
			"action":I18n.t("EQUIPADA" if equipped else ("EQUIPAR" if owned else "VER FABRICAÇÃO")),
			"disabled":equipped,"callback":game.equip_player_weapon.bind(key)
		})
	game.panel.find_child("Skills",true,false).set_items(skills)
	var appearances = game.panel.find_child("Skins",true,false)
	if appearances.selected.is_empty(): appearances.selected = "Skin_"+str(profile.selected_skin)
	appearances.set_items(skins)
	game.panel.find_child("Equipment",true,false).set_items(weapons)
