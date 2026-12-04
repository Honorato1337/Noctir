extends Node2D

const GATE := Rect2(2300,1140,1700,48)
const NEST_POSITION := Vector2(3100,7000)
const EXIT := Vector2(3100,570)
const CACHE := Vector2(650,5050)
const REQUIRED = [NEST_POSITION,Vector2(2300,6050),Vector2(2500,5150),Vector2(3250,4080),Vector2(3650,3300),Vector2(3100,2580),Vector2(3250,1800)]
const OPTIONAL = [Vector2(4250,6730),Vector2(4700,5900),Vector2(4620,5120),Vector2(1800,4180),Vector2(1250,3520),Vector2(1580,2850),Vector2(2300,2500),Vector2(850,5350),Vector2(600,4750),Vector2(5750,5350),Vector2(6200,4250),Vector2(4580,1680),Vector2(5480,1320)]
const FORKS = [Vector2(2350,5500),Vector2(4720,5870),Vector2(3500,2710)]
const EXPERIMENTAL_ENEMY_LIMIT := 42
var game: Node2D
var radio: CanvasLayer
var targets: Node2D
var nests: Array[Node2D] = []
var required_destroyed := 0
var destroyed_nests := 0
var minerals := 0
var gate_open := false
var cache_collected := false
var warnings: Array[Dictionary] = []
var wave_clock := 12.0
var wave_number := 0
var boss_started := false
var final_boss: Node2D
var gate_visual: Node2D
var dungeons: Node2D
var director: RefCounted

func _ready() -> void:
	radio = preload("res://scripts/expedition/field_radio.gd").new()
	radio.game = game
	radio.expedition = self
	add_child(radio)
	targets = Node2D.new()
	targets.name = "FixedTargets"
	add_child(targets)
	gate_visual = marker("gate",GATE.position)
	for index in FORKS.size():
		var fork := marker("fork",FORKS[index])
		fork.direction = [Vector2(-1,.2),Vector2(1,-.4),Vector2(1,-1)][index].normalized()
	marker("exit",EXIT)
	dungeons = preload("res://scripts/expedition/optional_dungeons.gd").new(); dungeons.game = game; dungeons.expedition = self; add_child(dungeons)
	director = preload("res://scripts/expedition/canyon_director.gd").new(); director.expedition = self

func in_dungeon() -> bool: return is_instance_valid(dungeons) and dungeons.inside

func enemy_limit() -> int:
	return mini(game.mob_limit(),EXPERIMENTAL_ENEMY_LIMIT)

func marker(kind: String, at: Vector2) -> Node2D:
	var visual := preload("res://scripts/expedition/expedition_marker_art.gd").new()
	visual.kind = kind
	visual.position = at
	visual.font = game.font
	visual.show_behind_parent = true
	add_child(visual)
	return visual

func setup() -> void:
	game.pending = 0
	game.loot.coins = 40
	game.loot.launch_credit = 40
	game.obstacles.append(GATE)
	rebuild_navigation()
	for point: Vector2 in REQUIRED: create_prop(point,"nest",true)
	for point: Vector2 in OPTIONAL: create_prop(point,"nest",false)
	var layout = game.get_node("Arena")
	for point: Vector2 in layout.ore_positions:
		var clear: bool = not game.blocked(point,28) and layout.colony.ore_clear(point)
		for nest in nests:
			if nest.position.distance_to(point) < 80: clear = false
		if clear: create_prop(point,"ore",false)
	game.message = "EXPEDIÇÃO / 7 NINHOS PRINCIPAIS / [%s] COMUNICADOR" % game.controls.hint("radio")
	game.message_time = 5
	if not game.smoke_mode and game.preferences.canyon_tips_completed < 7:
		game.canyon_guidance = preload("res://scripts/expedition/canyon_guidance.gd").new()
		game.canyon_guidance.game = game
		add_child(game.canyon_guidance)

func create_prop(point: Vector2, kind: String, required: bool) -> Node2D:
	var prop := Node2D.new()
	prop.set_script(preload("res://scripts/expedition/expedition_prop.gd"))
	prop.game = game
	prop.expedition = self
	prop.kind = kind
	prop.required = required
	prop.resource_key = preload("res://scripts/expedition/resource_catalog.gd").ore_for(game.planet_index,targets.get_child_count())
	if game.blocked(point,32):
		var layout = game.get_node("Arena")
		point = layout.navigation.get_point_position(layout.nearest_open(point,layout.navigation))
	prop.position = point.snapped(Vector2(4,4))
	targets.add_child(prop)
	if kind == "nest": nests.append(prop)
	return prop

func rebuild_navigation() -> void:
	var layout = game.get_node("Arena")
	layout.build_navigation(game,layout.navigation,16)
	layout.build_navigation(game,layout.boss_navigation,46)

func respawn_allowed(point: Vector2) -> bool:
	if in_dungeon(): return not game.blocked(point,18)
	return gate_open or point.y > GATE.end.y+24

func objective() -> String:
	if in_dungeon(): return "DUNGEON / VOLTE AO ELEVADOR PARA RETORNAR" if dungeons.cleared else "DUNGEON / EXPLORE E ELIMINE O GUARDIÃO"
	if boss_started:
		return "DERROTE O BOSS FINAL" if is_instance_valid(final_boss) and not final_boss.is_queued_for_deletion() else "[E] CONCLUIR / MARCADOR FINAL"
	if gate_open: return "SIGA AO NORTE / CONFRONTO FINAL"
	return "NINHOS PRINCIPAIS %d/7 / MINÉRIOS %s / [%s] RÁDIO" % [required_destroyed,"∞" if game.progression.developer_mode else str(minerals),game.controls.hint("radio")]

func local_enemies(at: Vector2, radius: float) -> int:
	var count := 0
	for enemy in game.enemies.get_children():
		if not enemy.is_queued_for_deletion() and enemy.position.distance_to(at) < radius: count += 1
	return count

func queue_spawn(at: Vector2, owner: Node2D = null, miniboss: bool = false) -> bool:
	# Reserve space for the guardian and final boss under the shared hard cap.
	var limit: int = enemy_limit()-(1 if miniboss else 2)
	if warnings.size() >= 16 or game.enemies.get_child_count()+warnings.size() >= limit: return false
	var phase: float = game.rng.randf()*TAU
	for index in 16:
		var point := at+Vector2.from_angle(phase+index*TAU/16)*(110 if owner != null else 440)
		var occupied := false
		for warning in warnings:
			if warning.pos.distance_squared_to(point) < 48*48: occupied = true; break
		if occupied: continue
		if point.distance_to(game.player.position) > (220 if miniboss else 120) and not game.blocked(point,38 if miniboss else 22):
			warnings.append({"pos":point.snapped(Vector2(4,4)),"left":1.5 if miniboss else .9,"owner":owner,"miniboss":miniboss})
			return true
	return false

func tick(delta: float) -> void:
	dungeons.tick(delta)
	if in_dungeon(): return
	director.tick(delta)
	for index in range(warnings.size()-1,-1,-1):
		var warning: Dictionary = warnings[index]
		if warning.owner != null and (not is_instance_valid(warning.owner) or warning.owner.is_queued_for_deletion()):
			warnings.remove_at(index)
			continue
		warning.left -= delta
		if warning.left <= 0 and game.enemies.get_child_count() < enemy_limit():
			game.spawn_enemy(bool(warning.get("miniboss",false)),warning.pos)
			warnings.remove_at(index)
	for prop in nests:
		if not is_instance_valid(prop) or prop.is_queued_for_deletion(): continue
		if prop.position.distance_to(game.player.position) > 760: continue
		prop.spawn_clock -= delta
		if prop.spawn_clock <= 0 and queue_spawn(prop.position,prop):
			prop.spawn_clock = maxf(2.0,3.8-director.pressure*.25)
	wave_clock -= delta
	if wave_clock <= 0 and required_destroyed < REQUIRED.size():
		wave_number += 1
		for index in 5+director.pressure: queue_spawn(game.player.position)
		wave_clock = maxf(10,18-director.pressure*1.2)
		game.play_sfx("boss_alert")
		game.message = "HORDA %d / CONTINUE AVANÇANDO" % wave_number
		game.message_time = 2
	if game.pending > 0:
		if queue_spawn(game.player.position): game.pending -= 1
	if not cache_collected and game.player.position.distance_to(CACHE) < 45:
		cache_collected = true
		game.loot.coins += 20
		game.fx.floating(CACHE,"ROTA OPCIONAL / +20 MOEDAS",Color("ffaa6e"))
	if required_destroyed >= REQUIRED.size() and not gate_open:
		gate_open = true
		gate_visual.hide()
		game.obstacles.erase(GATE)
		rebuild_navigation()
		game.message = "PASSAGEM DO BOSS ABERTA / SIGA AO NORTE"
		game.message_time = 4
	if gate_open and not boss_started and game.player.position.y < GATE.position.y:
		boss_started = true
		game.spawn_enemy(true,EXIT,true)
		final_boss = game.boss_ref
		game.play_sfx("boss_alert")
	if boss_started and (not is_instance_valid(final_boss) or final_boss.is_queued_for_deletion()) and local_enemies(EXIT,700) == 0 and game.player.position.distance_to(EXIT) < 100 and Input.is_action_just_pressed("interact"):
		game.finish(true,"Expedição experimental concluída. Retorne à estação.")
	queue_redraw()

func _draw() -> void:
	if in_dungeon(): draw_radio(); return
	var nearest: Node2D = null
	var distance := INF
	for prop in nests:
		if not is_instance_valid(prop) or prop.is_queued_for_deletion() or not prop.required: continue
		var gap: float = prop.position.distance_to(game.player.position)
		if gap < distance:
			distance = gap
			nearest = prop
	var destination: Vector2 = nearest.position if nearest != null else EXIT
	var direction: Vector2 = game.player.position.direction_to(destination)
	var tip: Vector2 = game.player.position+direction*75
	draw_line(tip-direction*20,tip,Color("78fae6"),4)
	draw_line(tip,tip-direction.rotated(.6)*14,Color("78fae6"),4)
	draw_line(tip,tip-direction.rotated(-.6)*14,Color("78fae6"),4)
	for warning in warnings: draw_arc(warning.pos,30,0,TAU,24,Color("ffaa6e"),3)
	draw_radio()

func draw_radio() -> void:
	if is_instance_valid(radio) and (radio.menu_open or not radio.delivery.is_empty()):
		var at: Vector2 = radio.anchor+Vector2(0,radio.emerge*60)
		draw_rect(Rect2(at-Vector2(20,12),Vector2(40,24)),Color("12173d"))
		draw_rect(Rect2(at-Vector2(12,26),Vector2(24,28)),Color("6b74b2"))
		draw_rect(Rect2(at-Vector2(8,22),Vector2(16,10)),Color("78fae6"))
		draw_line(at+Vector2(0,-24),at+Vector2(0,-45),Color("c1d9f2"),4)
