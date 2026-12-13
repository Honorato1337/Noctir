extends Node2D

const I18n = preload("res://scripts/core/i18n.gd")
const Economy = preload("res://scripts/core/economy.gd")
const VisualCategory = preload("res://scripts/ui/item_visual_category.gd")
const Resources = preload("res://scripts/expedition/resource_catalog.gd")
const Fabrication = preload("res://scripts/station/fabrication.gd")
const Diary = preload("res://scripts/narrative/traveler_diary.gd")
const DIAGRAM_ICON := preload("res://assets/items/diagram_blueprint_32x32.png")
const COIN_ICON := preload("res://assets/items/coin_32x32.png")
var DOCUMENTS: Dictionary = Diary.documents_map()

const ITEMS = {
	"medkit": {"name": "Kit médico", "short": "+", "color": Color("81edac")},
	"bomb": {"name": "Bomba orbital", "short": "B", "color": Color("ffb676")},
	"shield": {"name": "Escudo", "short": "E", "color": Color("78d6ff")},
	"overdrive": {"name": "Sobrecarga", "short": "S", "color": Color("dda2ff")},
	"mine": {"name": "Mina orbital", "short": "M", "color": Color("ffbd70")},
	"turret": {"name": "Torreta", "short": "T", "color": Color("91eaff")},
	"beacon": {"name": "Baliza de contenção", "short": "C", "color": Color("91ffc4")}
}
const BOMB_STEP := 120.0
const BOMB_RADIUS := 360.0
const BOMB_TARGET_CAP := 12
const BOMB_BASE_DAMAGE := 12.0
var bomb_pulses: Array[Dictionary] = []

const ITEM_DROP_CHANCE := 0.025
const LORE_DROP_FIRST_MOB := 0.35
const LORE_DROP_MOB := 0.14
const LORE_DROP_BOSS := 0.85
const LORE_DROP_DUNGEON := 0.65
const ICONS = {
	"medkit": preload("res://assets/items/medkit_32x32.png"),
	"bomb": preload("res://assets/items/bomb_32x32.png"),
	"shield": preload("res://assets/items/shield_32x32.png"),
	"overdrive": preload("res://assets/items/overdrive_32x32.png"),
	"mine": preload("res://assets/items/mine_32x32.png"),
	"turret": preload("res://assets/items/turret_32x32.png"),
	"beacon": preload("res://assets/items/beacon_32x32.png")
}
var game: Node2D
var launch_credit := 0
var coins := 0:
	set(value):
		launch_credit = maxi(0,launch_credit-maxi(0,coins-value))
		coins = value
var slots: Array[String] = ["", ""]
var drops: Array[Dictionary] = []
var clock := 0.0
var resource_rng := RandomNumberGenerator.new()

func reset_run() -> void:
	resource_rng.seed = game.rng.seed ^ 0x42A1D5
	launch_credit = 0
	coins = 0
	slots = ["", ""]
	if int(game.progression.crafted.get("map_supply",0)) > 0: slots[0] = "medkit"
	if game.experimental_mode and not game.practice_mode and int(game.progression.crafted.get("mars_kit",0)) > 0:
		add_item("shield")
	drops.clear()
	bomb_pulses.clear()
	queue_redraw()

func earned_coins() -> int:
	return maxi(0,coins-launch_credit)

func enemy_died(at: Vector2, boss: bool, superboss: bool = false) -> void:
	if is_instance_valid(game.run_rewards) and game.run_rewards.active:
		var in_dungeon: bool = game.experimental_mode and is_instance_valid(game.expedition) and game.expedition.in_dungeon()
		if boss or resource_rng.randf() < .24:
			var material := "scrap" if resource_rng.randf() < .6 else "biomass"
			drops.append({"pos":at+Vector2(0,14),"type":"material","key":material,"value":(4 if boss else 1)*(2 if in_dungeon else 1),"age":0.0})
		if boss: roll_diagram(at,.01 if superboss else .005)
		var first_lore_pending: bool = game.progression.lore_documents.is_empty() and game.run_rewards.documents.is_empty()
		var doc_chance := (1.0 if boss else LORE_DROP_FIRST_MOB) if first_lore_pending else ((1.0 if superboss else LORE_DROP_BOSS) if boss else LORE_DROP_MOB)
		roll_document(at, doc_chance)
	if boss or game.rng.randf() < Economy.COIN_CHANCE:
		var value: int = 12 + game.room if boss else Economy.coin_value(game.rng)
		if boss and (game.room + 1) % game.ARENAS_PER_PLANET == 0:
			value += 12
		drops.append({"pos": at, "type": "coin", "value": value, "age": 0.0, "boss": boss})
	if game.rng.randf() < ITEM_DROP_CHANCE:
		var kinds := ["medkit", "bomb", "shield", "overdrive"]
		drop_item(at + Vector2(12, 0), kinds[game.rng.randi_range(0, kinds.size() - 1)])
	if game.rng.randf() < .012:
		var devices := ["mine", "turret", "beacon"]
		drop_item(at + Vector2(-12, 0), devices[game.rng.randi_range(0, 2)])
	queue_redraw()

func drop_item(at: Vector2, kind: String) -> void:
	drops.append({"pos": at, "type": kind, "value": 0})
	queue_redraw()

func add_item(kind: String) -> bool:
	if game.deployables.DATA.has(kind):
		return game.deployables.add_item(kind)
	if not ITEMS.has(kind):
		return false
	for index in 2:
		if slots[index].is_empty():
			slots[index] = kind
			return true
	return false

func use_slot(index: int) -> bool:
	if game.state not in ["playing", "cleared", "exit"] or index < 0 or index >= 2 or slots[index].is_empty():
		return false
	var kind: String = slots[index]
	if kind == "medkit" and game.player.health >= game.player.max_health:
		game.message = "Vida cheia: kit preservado."
		game.message_time = 2
		return false
	slots[index] = ""
	game.play_sfx("heal" if kind == "medkit" else kind)
	match kind:
		"medkit": game.player.health = mini(game.player.max_health, game.player.health + 3 + game.progression.prestige_cycles)
		"shield": game.player.immunity = maxf(game.player.immunity, 5.0)
		"overdrive": game.player.overdrive_time = 9.0
		"bomb":
			detonate_bomb()
			game.flash = 0.5
			game.fx.explosion(game.player.position, Color("ffb676"), 120)
	game.fx.explosion(game.player.position, ITEMS[kind].color, 36)
	game.message = I18n.t(ITEMS[kind].name + " ativado!")
	game.message_time = 2
	return true

func bomb_factor(distance: float) -> float:
	if distance > BOMB_RADIUS: return 0.0
	if distance <= BOMB_STEP: return 1.0
	return 0.5 if distance <= BOMB_STEP*2 else 0.25

func detonate_bomb() -> void:
	var origin: Vector2 = game.player.position
	var targets: Array[Dictionary] = []
	for enemy in game.damage_targets():
		if enemy.is_queued_for_deletion() or enemy.health <= 0: continue
		var distance: float = origin.distance_to(enemy.position)
		if distance <= BOMB_RADIUS: targets.append({"enemy":enemy,"distance":distance})
	targets.sort_custom(func(a,b): return a.distance < b.distance)
	for index in mini(BOMB_TARGET_CAP,targets.size()):
		var target: Dictionary = targets[index]
		target.enemy.hurt(BOMB_BASE_DAMAGE * game.player.shot_damage() * bomb_factor(target.distance))
	var arena_node := game.get_node_or_null("Arena")
	if is_instance_valid(arena_node) and arena_node.has_method("damage_props_in_radius"):
		arena_node.damage_props_in_radius(origin, BOMB_RADIUS, BOMB_BASE_DAMAGE * 2.0)
	for bullet in game.bullets.get_children():
		if bullet.hostile and not bullet.is_queued_for_deletion() and origin.distance_to(bullet.position) <= BOMB_RADIUS:
			bullet.queue_free()
	if bomb_pulses.size() >= 3: bomb_pulses.pop_front()
	bomb_pulses.append({"pos":origin,"life":0.45})
	queue_redraw()

func collect(index: int, allow_bonus: bool = true) -> bool:
	var drop: Dictionary = drops[index]
	if drop.type == "material":
		if not game.developer_unlocked and not game.run_rewards.collect_material(str(drop.key),int(drop.value)): return false
		if int(drop.get("mineral",0)) > 0 and game.experimental_mode and is_instance_valid(game.expedition): game.expedition.minerals += int(drop.mineral)
		game.fx.floating(drop.pos,"+%d" % drop.value,Resources.COLORS.get(drop.key,Color.WHITE))
	elif drop.type == "diagram":
		game.run_rewards.discover(drop.key)
		game.fx.sparks(drop.pos, Color("ffaa6e"), 10, 110)
		game.fx.floating(drop.pos,"+1",Color("ffaa6e"))
	elif drop.type == "document":
		var key := str(drop.key)
		if key not in game.run_rewards.documents:
			game.run_rewards.documents.append(key)
		var entry := Diary.get_entry(key)
		var num := int(entry.get("number", 1))
		var is_doc := Diary.is_document(key)
		var label_text := ("DOCUMENTO · #%02d" % num if is_doc else "DIÁRIO DO VIAJANTE · PÁG. %02d" % num) if not entry.is_empty() else "DOCUMENTO DO ACERVO"
		var fx_color := Color("d7eef7") if is_doc else Color("ffe58a")
		game.get_node("GameAudio").play_event("coin_bonus", drop.pos, 0.90 if is_doc else 1.16, 1.5)
		game.fx.sparks(drop.pos, fx_color, 12, 120)
		game.fx.floating(drop.pos, "+1", fx_color)
		if not game.smoke_mode and game.run_rewards.documents.size() == 1 and game.progression.lore_documents.is_empty() and game.message_time <= 0.5:
			game.message = label_text + " • LEIA EM ESTAÇÃO → ACERVO"
			game.message_time = 3.2
	elif drop.type == "coin":
		var quick: bool = allow_bonus and float(drop.get("age", 0.0)) <= Economy.QUICK_WINDOW and game.state == "playing"
		var value: int = int(drop.value) + (1 if quick else 0)
		coins += value
		if int(drop.get("mineral",0)) > 0 and game.experimental_mode and is_instance_valid(game.expedition):
			game.expedition.minerals += int(drop.mineral)
		game.play_sfx("coin_bonus" if quick or int(drop.value) >= 5 else "coin", drop.pos)
		game.fx.sparks(drop.pos, Color("ffdf72"), 5, 70)
		if quick:
			game.contracts.record("quick")
			game.fx.floating(drop.pos, "+%d" % value, Color("71e4c5"))
	elif not add_item(drop.type):
		return false
	else:
		game.play_sfx("item_pickup", drop.pos)
		game.fx.sparks(drop.pos, ITEMS[drop.type].color, 8, 90)
	drops.remove_at(index)
	return true

func collect_remaining() -> void:
	for index in range(drops.size() - 1, -1, -1):
		# Salvage only what has not expired; no quick-pickup bonus in the shop.
		collect(index, false)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(game) or not is_instance_valid(game.player):
		return
	if game.state not in ["playing", "cleared", "exit"]:
		return
	for i in range(bomb_pulses.size()-1,-1,-1):
		bomb_pulses[i].life -= delta
		if bomb_pulses[i].life <= 0: bomb_pulses.remove_at(i)
	clock += delta
	if game.combat_input_allowed("slot_one") and Input.is_action_just_pressed("slot_one"):
		if not swap_nearby(0): use_slot(0)
	if game.combat_input_allowed("slot_two") and Input.is_action_just_pressed("slot_two"):
		if not swap_nearby(1): use_slot(1)
	if game.state in ["cleared", "exit"] and Input.is_action_just_pressed("slot_three"):
		swap_device_nearby()
	for index in range(drops.size() - 1, -1, -1):
		var drop: Dictionary = drops[index]
		if drop.type == "coin" and game.state == "playing":
			drop.age = float(drop.get("age", 0.0)) + delta
			if not drop.get("boss", false) and drop.age >= Economy.COIN_LIFETIME:
				drops.remove_at(index)
				continue
		var distance: float = drop.pos.distance_to(game.player.position)
		var is_currency: bool = drop.type in ["coin", "material"]
		var is_collectible_doc: bool = drop.type in ["diagram", "document"]
		var radius: float = (Economy.MAGNET_RADIUS if is_currency else (135.0 if is_collectible_doc else 96.0)) + game.player.pickup_bonus
		if is_currency and (game.experimental_mode or game.run_mode == "endless"):
			radius += 80.0
		if game.preferences.access.magnet and (is_currency or is_collectible_doc):
			radius *= 2.0
		if is_currency and game.state == "cleared":
			radius = maxf(radius, 420.0)
		var pull_speed: float = 680.0 if game.state == "cleared" and is_currency else 460.0
		var available: bool = is_currency or is_collectible_doc or (game.deployables.inventory.is_empty() if game.deployables.DATA.has(drop.type) else slots.has(""))
		if available and distance < radius:
			drop.pos = drop.pos.move_toward(game.player.position, delta * pull_speed)
		if distance < 36:
			collect(index)
	queue_redraw()

func _draw() -> void:
	var camera: Camera2D = game.get_node("Camera2D")
	var extent: Vector2 = get_viewport_rect().size/camera.zoom*.5+Vector2(64,64)
	for pulse in bomb_pulses:
		for ring in 3:
			draw_arc(pulse.pos,BOMB_STEP*(ring+1),0,TAU,64,Color(1,.65,.3,float(pulse.life)*(0.9-ring*.2)),2)
	for drop in drops:
		var at: Vector2 = drop.pos + Vector2(0, sin(clock * 5 + drop.pos.x) * 2)
		if absf(at.x-camera.position.x) > extent.x or absf(at.y-camera.position.y) > extent.y: continue
		if drop.type == "material":
			draw_texture_rect(Resources.icon(drop.key),Rect2(at-Vector2(16,16),Vector2(32,32)),false)
		elif drop.type == "document":
			var key := str(drop.key)
			var is_doc := Diary.is_document(key)
			var pulse := 0.25 + 0.15 * sin(clock * 6.0 + drop.pos.x)
			var glow := Color(0.74, 0.94, 1.0, pulse) if is_doc else Color(1.0, 0.90, 0.54, pulse)
			draw_circle(at, 18.0, glow)
			draw_texture_rect(Diary.entry_icon(key), Rect2(at - Vector2(16, 16), Vector2(32, 32)), false)
		elif drop.type == "diagram":
			var pulse := 0.25 + 0.15 * sin(clock * 6.0 + drop.pos.x)
			draw_circle(at, 18.0, Color(1.0, 0.66, 0.43, pulse))
			draw_texture_rect(DIAGRAM_ICON, Rect2(at - Vector2(16, 16), Vector2(32, 32)), false)
		elif drop.type == "coin":
			var age: float = drop.get("age", 0.0)
			if game.state == "playing" and not drop.get("boss", false) and age > Economy.COIN_LIFETIME - 2 and int(clock * 10) % 2 == 0:
				continue
			if game.state == "playing" and age <= Economy.QUICK_WINDOW:
				draw_rect(Rect2(at - Vector2(11, 11), Vector2(22, 22)), Color("71e4c5"), false, 1)
			var big_coin := int(drop.value) >= 5
			if big_coin:
				draw_rect(Rect2(at - Vector2(10, 10), Vector2(20, 20)), Color("ffc85c"), false, 2)
			var c_size := Vector2(26, 26) if big_coin else Vector2(20, 20)
			draw_texture_rect(COIN_ICON, Rect2(at - c_size * 0.5, c_size), false)
		else:
			VisualCategory.draw_marker(self,at,drop.type)
			draw_rect(Rect2(at - Vector2(18, 18), Vector2(36, 36)), Color("111b2a"))
			VisualCategory.draw_icon(self,ICONS[drop.type],at)

func nearby_drop(device: bool = false) -> int:
	if game.state not in ["cleared", "exit"]: return -1
	var nearest := 84.0
	var found := -1
	for index in drops.size():
		var drop: Dictionary = drops[index]
		if drop.type in ["coin","material","diagram","document"] or game.deployables.DATA.has(drop.type) != device: continue
		var distance: float = game.player.position.distance_to(drop.pos)
		if distance < nearest:
			nearest = distance
			found = index
	return found

func swap_nearby(slot: int) -> bool:
	if slot < 0 or slot >= slots.size(): return false
	var index := nearby_drop()
	if index < 0: return false
	if slots[slot].is_empty(): return collect(index, false)
	var kind: String = drops[index].type
	drops[index].type = slots[slot]
	drops[index].pos = game.player.position + Vector2(0,30)
	slots[slot] = kind
	game.play_sfx("item_pickup",game.player.position)
	queue_redraw()
	return true

func swap_device_nearby() -> bool:
	var index := nearby_drop(true)
	if index < 0: return false
	if game.deployables.inventory.is_empty(): return collect(index,false)
	var kind: String = drops[index].type
	drops[index].type = game.deployables.inventory
	drops[index].pos = game.player.position + Vector2(0,30)
	game.deployables.inventory = kind
	game.play_sfx("item_pickup",game.player.position)
	queue_redraw()
	return true

func discard_remaining() -> Dictionary:
	var lost := {"coins":0,"items":0}
	for drop in drops:
		if drop.type == "coin": lost.coins += int(drop.value)
		else: lost.items += 1
	drops.clear()
	queue_redraw()
	return lost

func roll_diagram(at: Vector2,chance: float) -> bool:
	if not game.run_rewards.active or resource_rng.randf() >= chance: return false
	var recipes := Fabrication.recipes()
	var pool: Array = recipes.keys().filter(func(key):
		return (game.experimental_mode or recipes[key].kind != "mars") and key not in game.progression.blueprints and key not in game.run_rewards.diagrams)
	if pool.is_empty(): return false
	var key: String = pool[resource_rng.randi_range(0,pool.size()-1)]
	drops.append({"pos":at+Vector2(24,0),"type":"diagram","key":key,"value":1})
	return true

func roll_document(at: Vector2,chance: float) -> bool:
	if not game.run_rewards.active or resource_rng.randf() >= chance: return false
	var pool: Array = Diary.all_collectible_ids().filter(func(key): return key not in game.progression.lore_documents and key not in game.run_rewards.documents)
	if pool.is_empty(): return false
	drops.append({"pos":at-Vector2(24,0),"type":"document","key":pool[resource_rng.randi_range(0,pool.size()-1)],"value":1})
	return true
