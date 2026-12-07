extends Node
# A receipt is applied once, only after the run ends. Failed writes roll back
# the in-memory profile and retain the complete receipt for an explicit retry.
var game: Node2D
var active := false
var materials: Dictionary = {}
var diagrams: Array[String] = []
var documents: Array[String] = []
var pending: Dictionary = {}
var last_receipt: Dictionary = {}
var unseen_archive := false
var unseen_workbench := false
func begin() -> void:
	active = game.run_active and not game.practice_mode and not game.developer_run
	materials.clear(); diagrams.clear(); documents.clear()
	last_receipt.clear()
	game.progression.run_in_progress = active
func collect_material(key: String,amount: int) -> bool:
	if not active or not preload("res://scripts/expedition/resource_catalog.gd").NAMES.has(key) or amount <= 0: return false
	materials[key] = mini(1000000000,int(materials.get(key,0))+amount)
	return true
func discover(key: String) -> bool:
	if not active or key in diagrams or key in game.progression.blueprints: return false
	diagrams.append(key)
	return true
func finish(outcome: String) -> void:
	if not active: return
	active = false
	game.progression.run_in_progress = false
	var points := floori(game.score*float(game.difficulty().reward))
	var total: int = points+game.progression.remainder
	var earned: int = total/game.Progression.POINTS_PER_COIN+game.loot.earned_coins()
	pending = {"coins":earned if outcome == "victory" else earned/2,"remainder":total%game.Progression.POINTS_PER_COIN,"space_coins":game.run_space_reward,"materials":materials.duplicate(true),"diagrams":diagrams.duplicate(),"documents":documents.duplicate(),"outcome":outcome,"record":maxi(game.best,game.score),"mission":{"kind":game.contracts.kind,"progress":game.contracts.progress,"target":game.contracts.target,"completed":game.contracts.completed,"reward":game.contracts.reward}}
	if game.contracts.kind.is_empty(): pending.mission = game.progression.mission_progress.duplicate(true)
	if game.experimental_mode: pending.record = game.best
	var first_real_run: bool = DisplayServer.get_name() != "headless" and game.progression.save_path == "user://progression.cfg" and not game.smoke_mode and not game.practice_mode and not game.developer_run and not game.progression.store.temporary and game.progression.best_record == 0 and game.progression.coins == 0 and game.progression.space_coins == 0 and game.progression.blueprints.is_empty()
	if first_real_run:
		pending.coins = int(pending.coins) + 30
		pending.space_coins = int(pending.space_coins) + 1
		if "weapon_shotgun" not in pending.diagrams:
			pending.diagrams.append("weapon_shotgun")
		pending["starter_bonus"] = true
	retry()
func retry() -> bool:
	if pending.is_empty(): return true
	if game.run_active or game.progression.run_in_progress: return false
	var profile = game.progression
	var before := {}
	for key in ["coins","space_coins","remainder","materials","blueprints","lore_documents","mission_progress","best_record"]:
		var value: Variant = profile.get(key)
		before[key] = value.duplicate(true) if value is Dictionary or value is Array else value
	profile.coins = mini(game.Progression.MAX_WALLET-profile.coins,int(pending.coins))+profile.coins
	profile.space_coins = mini(game.Progression.MAX_WALLET-profile.space_coins,int(pending.space_coins))+profile.space_coins
	profile.remainder = pending.remainder
	profile.best_record = maxi(profile.best_record,int(pending.record))
	profile.mission_progress = pending.mission.duplicate(true)
	for key in pending.materials: profile.materials[key] = mini(1000000000,int(profile.materials.get(key,0))+int(pending.materials[key]))
	for key in pending.diagrams:
		if key not in profile.blueprints: profile.blueprints.append(key)
	for key in pending.documents:
		if key not in profile.lore_documents: profile.lore_documents.append(key)
	if not game.smoke_mode and not profile.store.temporary and profile.save_profile() != OK:
		for key in before: profile.set(key,before[key])
		return false
	game.run_reward = pending.coins
	game.best = profile.best_record
	if not pending.documents.is_empty() or not pending.diagrams.is_empty():
		unseen_archive = true
	if not pending.diagrams.is_empty() or int(pending.space_coins) > 0 or int(pending.coins) >= 20:
		unseen_workbench = true
	last_receipt = pending.duplicate(true)
	pending.clear()
	return true
