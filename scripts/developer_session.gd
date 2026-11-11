extends Node
var game: Node2D
var original: RefCounted
var suspended := false
const BALANCE := 1000000000000

func sync() -> void:
	if suspended: return
	if game.developer_unlocked and original == null:
		game.settle_run()
		original = game.progression
		game.progression = game.Progression.new()
		game.progression.developer_mode = true
		game.progression.owned_weapons.assign(game.progression.Weapons.DATA.keys())
		game.progression.owned_skins.assign(game.progression.Skins.DATA.keys())
		game.progression.lore_documents.assign(game.loot.DOCUMENTS.keys())
		game.progression.primary = "shotgun"
		for key: String in game.progression.levels: game.progression.levels[key] = game.progression.max_level(key)
		for ability: Dictionary in game.progression.ABILITIES: game.progression.abilities[ability.key] = ability.prices.size()
		for key: String in game.progression.Weapons.DATA: game.progression.weapon_levels[key] = 3
		game.progression.refill_developer()
	elif not game.developer_unlocked and original != null:
		game.run_active = false
		game.progression = original
		original = null
		game.loot.coins = 0
		game.clear_container(game.enemies)
		game.clear_container(game.bullets)

func _process(_delta: float) -> void:
	if suspended: return
	sync()
	if game.developer_unlocked:
		game.progression.refill_developer()
		game.loot.coins = BALANCE
