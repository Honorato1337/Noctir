extends Node2D

const I18n = preload("res://scripts/core/i18n.gd")
const ENTRIES := [Vector2(620, 4600), Vector2(2580, 3200), Vector2(620, 1850)]
const NAMES := ["ESGOTO HAB-03 / SUBSOLO", "GALERIA DA MINA INUNDADA", "DUTOS DO LABORATÓRIO"]
const AMBUSH_Y := [2060.0, 1340.0, 760.0]

var game: Node2D
var expedition: Node2D
var inside := false
var index := -1
var used: Array[int] = []
var completed: Array[int] = []
var stash: Node2D
var original_arena: Node2D
var targets: Node2D
var saved: Dictionary = {}
var boss: Node2D
var boss_started := false
var guardian_spawned := false
var cleared := false
var wave_clock := 0.0
var population := 0
var ambush_index := 0
var warnings: Array[Dictionary] = []
var hint: Label
var entry_markers: Array[Node2D] = []


func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 6
	add_child(layer)
	hint = Label.new()
	hint.theme = preload("res://ui_theme.tres")
	hint.add_theme_font_size_override("font_size", 18)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(hint)
	for entry: Vector2 in ENTRIES:
		var marker := preload("res://scripts/expedition/dungeon_entrance_art.gd").new()
		marker.position = entry
		add_child(marker)
		entry_markers.append(marker)


func nearest_entry() -> int:
	for entry_index in ENTRIES.size():
		if game.player.position.distance_squared_to(ENTRIES[entry_index]) < 120 * 120:
			return entry_index
	return -1


func _scatter_sewer_loot(layout: Node2D) -> void:
	# Espalha sucatas, moedas e suprimentos perdidos pelo esgoto.
	# Nota: materiais espalhados usam value <= 4 para nunca colidir com as recompensas finais (value=16).
	var drops_spec := [
		{"type": "coin", "value": 8},
		{"type": "material", "key": "scrap", "value": 3},
		{"type": "medkit", "value": 1},
		{"type": "material", "key": "biomass", "value": 3},
		{"type": "coin", "value": 12},
		{"type": "bomb", "value": 1},
		{"type": "material", "key": "scrap", "value": 4},
		{"type": "shield", "value": 1},
	]
	for i in drops_spec.size():
		var room: Rect2 = layout.rooms[posmod(i, layout.rooms.size() - 1)]
		var side := -1.0 if i % 2 == 0 else 1.0
		var pt := Vector2(room.get_center().x + side * minf(180.0, room.size.x * 0.28), room.get_center().y + ((i % 3) - 1) * 56.0)
		if game.blocked(pt, 24):
			pt = room.get_center()
		var item: Dictionary = drops_spec[i].duplicate()
		item["pos"] = pt
		item["age"] = 0.0
		game.loot.drops.append(item)


func _spawn_dungeon_ores(layout: Node2D) -> void:
	var candidates: Array[Vector2] = []
	for r_idx in range(layout.rooms.size()):
		var r: Rect2 = layout.rooms[r_idx]
		var rows := 2 if r.size.y >= 400 else 1
		var cols := 3 if r.size.x >= 700 else 2
		for ry in rows:
			for rx in cols:
				var px := lerpf(r.position.x + 88.0, r.end.x - 88.0, float(rx) / maxf(1.0, float(cols - 1)))
				var py := lerpf(r.position.y + 84.0, r.end.y - 84.0, float(ry) / maxf(1.0, float(rows - 1)))
				var pt := Vector2(px, py).snapped(Vector2(4, 4))
				if pt.distance_to(game.player.position) < 120.0 or pt.distance_to(Vector2(512, 192)) < 120.0:
					continue
				if game.blocked(pt, 38):
					continue
				var has_approach := false
				for dir: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
					if not game.blocked(pt + dir * 36.0, 14) and not game.blocked(pt + dir * 24.0, 14):
						has_approach = true
						break
				if not has_approach:
					continue
				candidates.append(pt)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in range(candidates.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap: Vector2 = candidates[i]
		candidates[i] = candidates[j]
		candidates[j] = swap
	var limit := mini(22, candidates.size())
	for resource_index in limit:
		var prop := preload("res://scripts/expedition/expedition_prop.gd").new()
		prop.game = game
		prop.kind = "ore"
		prop.dungeon_ore = true
		prop.resource_key = preload("res://scripts/expedition/resource_catalog.gd").ore_for(game.planet().kind, rng.randi())
		prop.position = candidates[resource_index]
		targets.add_child(prop)


func enter(entry_index: int) -> bool:
	if inside or entry_index in used or game.state != "playing" or entry_index < 0 or entry_index >= ENTRIES.size():
		return false
	if not expedition.radio.delivery.is_empty():
		game.message = "Aguarde a entrega do comunicador antes de descer ao esgoto."
		game.message_time = 2
		return false
	expedition.radio.close_menu()
	used.append(entry_index)
	if entry_index < entry_markers.size():
		entry_markers[entry_index].explored = true
	index = entry_index
	saved = {
		"arena": game.arena,
		"obstacles": game.obstacles.duplicate(),
		"hazards": game.hazards.duplicate(),
		"portal": game.portal,
		"player": game.player.position,
		"boss_ref": game.boss_ref,
		"pending": game.pending,
		"drops": game.loot.drops.duplicate(true),
	}
	stash = Node2D.new()
	stash.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(stash)
	stash.hide()
	original_arena = game.get_node("Arena")
	game.remove_child(original_arena)
	stash.add_child(original_arena)
	for enemy in game.enemies.get_children():
		game.enemies.remove_child(enemy)
		stash.add_child(enemy)
	game.clear_container(game.bullets)
	game.loot.drops.clear()
	game.pending = 0
	expedition.targets.hide()
	expedition.targets.process_mode = Node.PROCESS_MODE_DISABLED
	for m: Node2D in entry_markers:
		m.hide()
	var layout := preload("res://scripts/expedition/dungeon_layout.gd").new()
	layout.variant = entry_index
	layout.name = "Arena"
	layout.z_index = -1
	game.add_child(layout)
	game.terrain_layout = layout
	layout.apply_to(game)
	targets = Node2D.new()
	add_child(targets)
	_spawn_dungeon_ores(layout)
	_scatter_sewer_loot(layout)
	inside = true
	boss_started = false
	guardian_spawned = false
	cleared = false
	population = 0
	ambush_index = 0
	wave_clock = 0.0
	warnings.clear()
	game.player.history.clear()
	game.player.echo_frames.clear()
	game.player.immunity = maxf(game.player.immunity, 1.2)
	game.configure_camera()
	game.target_grid_frame = -1
	game.message = I18n.t(NAMES[index]) + I18n.t(" / ESCURIDÃO E AMEAÇA ELEVADA / ENCONTRE O GUARDIÃO")
	game.message_time = 4.5
	expedition.queue_redraw()
	queue_redraw()
	return true


func leave() -> void:
	if not inside:
		return
	inside = false
	warnings.clear()
	game.clear_container(game.enemies)
	game.clear_container(game.bullets)
	var layout := game.get_node("Arena")
	game.remove_child(layout)
	layout.queue_free()
	stash.remove_child(original_arena)
	game.add_child(original_arena)
	for enemy in stash.get_children():
		stash.remove_child(enemy)
		game.enemies.add_child(enemy)
	stash.queue_free()
	remove_child(targets)
	targets.queue_free()
	targets = null
	expedition.targets.show()
	expedition.targets.process_mode = Node.PROCESS_MODE_INHERIT
	for m: Node2D in entry_markers:
		m.show()
	game.arena = saved.arena
	game.obstacles.assign(saved.obstacles)
	game.hazards.assign(saved.hazards)
	game.portal = saved.portal
	game.boss_ref = saved.boss_ref
	game.pending = saved.pending
	game.player.teleport_to(saved.player)
	game.loot.drops.assign(saved.drops)
	game.terrain_layout = original_arena
	game.player.history.clear()
	game.player.echo_frames.clear()
	game.player.immunity = maxf(game.player.immunity, 1.2)
	game.target_grid_frame = -1
	game.configure_camera()
	game.message = "RETORNO AO CANYON / A PRESSÃO CONTINUA"
	game.message_time = 3
	expedition.queue_redraw()
	queue_redraw()


func _spawn_sewer_enemy(is_boss: bool, pos: Vector2) -> void:
	game.spawn_enemy(is_boss, pos)
	var e: Node2D = game.enemies.get_child(-1)
	if is_instance_valid(e):
		var mult := 1.45 if is_boss else 1.35
		e.max_health = float(e.max_health) * mult
		e.health = e.max_health
		e.speed = float(e.speed) * 1.12
		if is_boss:
			boss = e


func tick(delta: float) -> void:
	if game.state != "playing":
		hint.hide()
		return
	hint.show()
	hint.position = Vector2(0, get_viewport_rect().size.y - 116)
	hint.size.x = get_viewport_rect().size.x
	if not inside:
		var entry_index := nearest_entry()
		hint.text = ""
		if entry_index >= 0:
			hint.text = "" if entry_index in used else "[%s]" % game.controls.hint("interact")
			if Input.is_action_just_pressed("interact") and game.combat_input_allowed("interact") and not expedition.radio.menu_open:
				enter(entry_index)
		return
	var at_exit: bool = game.player.position.distance_to(game.portal) < 100
	hint.text = "[%s]" % game.controls.hint("interact") if at_exit else ""
	if at_exit and Input.is_action_just_pressed("interact") and game.combat_input_allowed("interact"):
		leave()
		return
	for warning_index in range(warnings.size() - 1, -1, -1):
		var warning: Dictionary = warnings[warning_index]
		warning.left -= delta
		if warning.left > 0:
			continue
		_spawn_sewer_enemy(warning.boss, warning.pos)
		if warning.boss:
			guardian_spawned = true
		warnings.remove_at(warning_index)

	# 3 emboscadas progressivas nos túneis mais profundos (antes da câmara do Guardião)
	if not boss_started and game.player.position.y >= 450.0 and ambush_index < AMBUSH_Y.size() and game.player.position.y < AMBUSH_Y[ambush_index]:
		ambush_index += 1
		var gates: Array[Vector2] = game.get_node("Arena").spawn_gates()
		var spawned := 0
		for point: Vector2 in gates:
			if point.distance_to(game.player.position) > 130.0 and point.distance_to(game.player.position) < 900.0:
				warnings.append({"pos": point, "left": 0.65, "boss": false})
				spawned += 1
				if spawned >= 4:
					break
		game.play_sfx("boss_alert")
		game.message = "EMBOSCADA NO ESGOTO!"
		game.message_time = 2.5

	wave_clock -= delta
	if not boss_started and population < 38 and wave_clock <= 0:
		wave_clock = 1.8
		var gates: Array[Vector2] = game.get_node("Arena").spawn_gates()
		for count in 4:
			if game.enemies.get_child_count() + warnings.size() >= mini(40, game.mob_limit() - 1):
				break
			var point: Vector2 = gates[posmod(population + count, gates.size())]
			if point.distance_to(game.player.position) > 130:
				warnings.append({"pos": point, "left": 0.7, "boss": false})
				population += 1
	if not boss_started and game.player.position.y < 380:
		boss_started = true
		warnings.append({"pos": Vector2(512, 160), "left": 1.2, "boss": true})
		game.play_sfx("boss_alert")
		game.message = "GUARDIÃO DO ESGOTO"
		game.message_time = 3
	if guardian_spawned and not cleared and (not is_instance_valid(boss) or boss.is_queued_for_deletion()) and game.enemies.get_child_count() == 0 and warnings.is_empty():
		cleared = true
		completed.append(index)
		var supplies := 16 if int(game.progression.crafted.get("mars_salvage", 0)) > 0 else 12
		for material in ["scrap", "biomass"]:
			game.loot.drops.append({"pos": game.player.position + Vector2(24 if material == "scrap" else -24, 0), "type": "material", "key": material, "value": supplies, "age": 0.0})
		game.loot.roll_diagram(game.player.position, .04)
		game.loot.roll_document(game.player.position, game.loot.LORE_DROP_DUNGEON)
		game.loot.coins += 45
		game.message = "ESGOTO CONCLUÍDO / SUPRIMENTOS RECUPERADOS"
		game.message_time = 4
	queue_redraw()


func _draw() -> void:
	for warning in warnings:
		draw_arc(warning.pos, 34 if warning.boss else 24, 0, TAU, 20, Color("ffaa6e"), 3)


func _process(_delta: float) -> void:
	if is_instance_valid(hint) and game.state != "playing":
		hint.hide()
