extends Node2D

const I18n = preload("res://scripts/core/i18n.gd")
var game: Node2D
var clock := 0.0
var signal_at := Vector2.INF
var reward := false
var next_special := 0.0
var group := 0
var anchor := Vector2.INF

func reset(owner_game: Node2D, radio: bool) -> void:
	game = owner_game
	clock = 0
	next_special = 0
	group = 0
	anchor = Vector2.INF
	signal_at = Vector2.INF
	reward = false
	game.player.evolution.reset_room()
	if radio:
		for i in 24:
			var point: Vector2 = game.player.position + Vector2.from_angle(i*2.4 + game.room) * 270
			if game.arena.grow(-40).has_point(point) and not game.blocked(point,24) and game.player.position.distance_to(point)>200:
				var path: PackedVector2Array = game.get_node("Arena").route(game.player.position,point,14)
				if path.is_empty(): continue
				signal_at = point
				break
	queue_redraw()

func tick(delta: float) -> void:
	clock += delta
	if not signal_at.is_finite(): return
	var last_tick := int((clock-delta)*20)
	if game.player.position.distance_squared_to(signal_at) < 42*42:
		reward = true
		game.player.evolution.signals += 1
		game.play_sfx("coin_bonus",signal_at)
		game.fx.floating(signal_at,I18n.t("Oferta garantida"),Color("80ffda"))
		signal_at = Vector2.INF
	elif clock >= 18:
		signal_at = Vector2.INF
	if not signal_at.is_finite() or last_tick != int(clock*20): queue_redraw()

func _draw() -> void:
	if not signal_at.is_finite() or game.state not in ["playing","paused"]: return
	var at := to_local(signal_at)
	draw_circle(at,39,Color("102637cb"))
	draw_arc(at,38,-PI/2,TAU*(1-clock/18)-PI/2,36,Color("82ffcf"),4)
	draw_line(at+Vector2(0,-6),at+Vector2(0,12),Color.WHITE,4)
	draw_circle(at+Vector2(0,-8),4,Color.WHITE)
	for side in [0.0,PI]:
		for r in [11,19]: draw_arc(at+Vector2(0,-8),r,side-.7,side+.7,10,Color("82ffcf"),2)
	draw_string(preload("res://fonts/interface_readable.tres"),at+Vector2(-80,56),I18n.t("Sinal • oferta"),HORIZONTAL_ALIGNMENT_CENTER,160,15,Color.WHITE)

func batch_limit(batch: int) -> int:
	if game.boss_spawned or game.room_spawn_index >= game.wave_total: return batch
	var size := ceili(game.wave_total/3.0)
	var sent: int = game.wave_total - game.pending
	if sent >= size*(group+1) and group < 2:
		if clock < 5*(group+1) and game.phase_kills < group*size + ceili(size*0.5) and game.enemies.get_child_count() > 0:
			return 0
		group += 1
		anchor = Vector2.INF
	return mini(batch, size*(group+1)-sent)

func entry_gate(gates: Array) -> Vector2:
	if game.room != 0 or game.boss_spawned or game.experimental_mode or game.run_mode == "endless": return Vector2.INF
	if not anchor.is_finite():
		var best := -INF
		for gate: Vector2 in gates:
			if gate.distance_to(game.player.position) < 350: continue
			var score: float = game.player.position.direction_to(gate).dot(Vector2.from_angle(group*PI*.5))
			if score > best:
				best = score
				anchor = gate
	if anchor.distance_to(game.player.position) < 330: return Vector2.INF
	return anchor

# Each set of eight keeps the three native kinds and introduces two threats.
func nexo_species(index: int) -> StringName:
	match (index - 1) % 24:
		0: return &"spitter"
		5, 11: return &"gorilla"
		10: return &"sludge"
		16: return &"mantis"
		21: return &"ember"
	return &""

func allow_gravity() -> bool:
	if clock < next_special: return false
	next_special = clock + 1.1
	return true

func allow_warning(enemy: Node2D) -> bool:
	if game.room == 12 and is_instance_valid(game.boss_ref) and game.boss_ref.super_telegraph > 0: return false
	if enemy.kind == 1 and game.planet_index == 2 and fmod(game.environment_clock,7.0) > 3.45 and clock < 7: return false
	if clock < next_special: return false
	next_special = clock + (1.1 if enemy.kind == 2 else (0.45 if game.mobile_optimized() else 0.3))
	return true

func directed_key() -> String:
	if not reward: return ""
	for weapon in [game.player.weapon_id, game.player.primary,game.player.sidearm]:
		var key: String = game.player.evolution.MODULES.get(weapon,"")
		if key != "" and key not in game.chosen_upgrades and game.upgrade_compatible(key): return key
	return "damage"
