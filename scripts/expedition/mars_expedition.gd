extends Node2D

const I18n = preload("res://scripts/core/i18n.gd")
const GATE := Rect2(2464,880,32,250)
const NEST_POSITION := Vector2(2040,1000)
const EXIT := Vector2(2720,1000)
const CACHE := Vector2(1110,350)
var game: Node2D
var radio: CanvasLayer
var nest: Node2D
var nest_destroyed := false
var gate_open := false
var cache_collected := false
var budget := 14
var initial_budget := 6
var warning_left := 0.0
var spawn_wait := .8
var warning_position := Vector2.ZERO

func _ready() -> void:
	radio = preload("res://scripts/expedition/field_radio.gd").new()
	radio.game = game
	radio.expedition = self
	add_child(radio)

func setup() -> void:
	game.pending = 0
	game.boss_spawned = false
	game.loot.coins = 40
	game.obstacles.append(GATE)
	rebuild_navigation()
	nest = game.Enemy.instantiate()
	nest.set_script(preload("res://scripts/expedition/experimental_nest.gd"))
	nest.game = game
	nest.expedition = self
	nest.position = NEST_POSITION
	game.enemies.add_child(nest)
	game.message = "MARTE EXPERIMENTAL / [%s] COMUNICADOR" % game.controls.hint("radio")
	game.message_time = 6

func rebuild_navigation() -> void:
	var arena = game.get_node("Arena")
	arena.build_navigation(game,arena.navigation,16)
	arena.build_navigation(game,arena.boss_navigation,46)

func objective() -> String:
	if gate_open: return I18n.t("ATRAVESSE A PASSAGEM / [E] CONCLUIR NO MARCADOR")
	if nest_destroyed: return I18n.t("ELIMINE A HORDA / ENTRADAS RESTANTES %d" % initial_budget)
	return I18n.t("DESTRUA O NINHO / [%s] COMUNICADOR" % game.controls.hint("radio"))

func tick(delta: float) -> void:
	spawn_wait -= delta
	if warning_left > 0:
		warning_left -= delta
		if warning_left <= 0 and (initial_budget > 0 or not nest_destroyed) and game.enemies.get_child_count() < game.mob_limit():
			game.spawn_enemy(false,warning_position)
			if initial_budget > 0: initial_budget -= 1
			else: budget -= 1
			game.target_grid_frame = -1
	elif (initial_budget > 0 or (not nest_destroyed and budget > 0)) and spawn_wait <= 0 and game.enemies.get_child_count() < game.mob_limit():
		for index in 8:
			var candidate: Vector2 = NEST_POSITION+Vector2.from_angle(index*TAU/8)*180
			if not game.blocked(candidate,18) and candidate.distance_to(game.player.position) >= 140:
				warning_position = candidate.snapped(Vector2(2,2))
				warning_left = .9
				spawn_wait = 1.8
				break
	if nest_destroyed and initial_budget == 0: warning_left = 0
	if not cache_collected and game.player.position.distance_to(CACHE) < 35:
		cache_collected = true
		game.loot.coins += 20
		game.fx.floating(CACHE,"+20",Color("ffaa6e"))
	var live := 0
	for enemy in game.enemies.get_children():
		if not enemy.is_queued_for_deletion(): live += 1
	if nest_destroyed and initial_budget == 0 and live == 0 and not gate_open:
		gate_open = true
		game.obstacles.erase(GATE)
		rebuild_navigation()
		game.play_sfx("stage_clear")
		game.message = "PASSAGEM ABERTA / SIGA PARA LESTE"
		game.message_time = 4
	if gate_open and game.player.position.distance_to(EXIT) < 90 and Input.is_action_just_pressed("interact"):
		game.finish(true, I18n.t("Trecho experimental concluído. Retorne à estação."))
	queue_redraw()

func _draw() -> void:
	if not gate_open:
		draw_rect(GATE,Color("12173d"))
		for y in range(int(GATE.position.y)+8,int(GATE.end.y),24): draw_rect(Rect2(GATE.position.x+4,y,24,8),Color("ff695a"))
	else:
		draw_line(GATE.get_center(),EXIT,Color("78fae6"),3)
	draw_rect(Rect2(EXIT-Vector2(30,30),Vector2(60,60)),Color("78fae6"),false,4)
	if not cache_collected:
		draw_rect(Rect2(CACHE-Vector2(15,12),Vector2(30,24)),Color("12173d"))
		draw_rect(Rect2(CACHE-Vector2(10,8),Vector2(20,16)),Color("ffaa6e"))
	if warning_left > 0:
		draw_arc(warning_position,30,0,TAU,24,Color("ffaa6e"),3)
	if is_instance_valid(radio) and (radio.menu_open or not radio.delivery.is_empty()):
		var at: Vector2 = radio.anchor+Vector2(0,radio.emerge*60)
		draw_rect(Rect2(at-Vector2(20,12),Vector2(40,24)),Color("12173d"))
		draw_rect(Rect2(at-Vector2(12,26),Vector2(24,28)),Color("6b74b2"))
		draw_rect(Rect2(at-Vector2(8,22),Vector2(16,10)),Color("78fae6"))
		draw_line(at+Vector2(0,-24),at+Vector2(0,-45),Color("c1d9f2"),4)