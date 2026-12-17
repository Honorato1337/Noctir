extends Node2D

const PlanetMutant = preload("res://scripts/combat/planet_mutant.gd")
const Names = preload("res://scripts/combat/enemy_names.gd")
const I18n = preload("res://scripts/core/i18n.gd")
const PIRANHA_FRAMES := preload("res://assets/mobs_marte/piranha/piranha_frames.tres")
const HIT_FLASH_SHADER := preload("res://scripts/combat/hit_flash.gdshader")

enum PiranhaBite { CHASE, WINDUP, LUNGE, RECOVERY }

const PIRANHA_TRIGGER_DISTANCE := 90.0
const PIRANHA_WINDUP := 0.32
const PIRANHA_LUNGE_DURATION := 0.24
const PIRANHA_LUNGE_SPEED := PIRANHA_TRIGGER_DISTANCE / PIRANHA_LUNGE_DURATION
const PIRANHA_RECOVERY := 0.85

var flash_mat: ShaderMaterial
var _last_flash_amt := -1.0
var _last_shield_tint := false

var visual_tick := 0.0
var mars_only := false
var obstruction_tick := 0.0
var cached_obstructed := false
var perception_started := false
var separation_tick := 0.0
var cached_separation := Vector2.ZERO
var attack_visual_time := 0.0
var final_spin_time := 0.0
var final_rotation := 0.0
var final_dashing := false
var is_dashing := false
@onready var jupiter_visual: AnimatedSprite2D = $JupiterVisual
@onready var jupiter_boss_visual: AnimatedSprite2D = $JupiterBossVisual
@onready var jupiter_super_visual: AnimatedSprite2D = $JupiterSuperVisual
@onready var final_visual: AnimatedSprite2D = $FinalVisual

var game: Node2D
var kind := 0
var mutant: PlanetMutant
@onready var mutant_visual: AnimatedSprite2D = $MutantVisual
var mars_piranha := false
var piranha_bite := PiranhaBite.CHASE
var piranha_bite_time := 0.0
var piranha_bite_direction := Vector2.RIGHT
var jupiter_role := 0
var storm_windup := 0.0
var storm_aim := Vector2.RIGHT
var charge_trail_cd := 0.0
var boss := false
var superboss := false
var god := false
var shield := 0.0
var max_shield := 0.0
var boss_warning := false
var boss_dash_cycle := -1
var boss_locked_dir := Vector2.RIGHT
var super_phase := 1
var super_attack_timer := 1.8
var super_telegraph := 0.0
var super_attack_index := 0
var super_aim := Vector2.RIGHT
var super_followups: Array[Dictionary] = []
var super_gap_angle := 0.0
var super_aura_timer := 0.0
var health := 3.0
var max_health := 3.0
@export var speed := 75.0
@export var radius := 14.0
@export var use_placeholder_graphics := true
var age := 0.0
var shot_cd := 2.0
var hit_flash := 0.0
var charge_dir := Vector2.ZERO
var charge_phase := 0.0
var route_clock := 0.0
var route_points := PackedVector2Array()
@onready var neptune_super_visual: AnimatedSprite2D = $NeptuneSuperVisual
@onready var neptune_boss_visual: AnimatedSprite2D = $NeptuneBossVisual
@onready var neptune_visual: AnimatedSprite2D = $NeptuneVisual
@onready var mars_visual: AnimatedSprite2D = $MarsVisual
@onready var mars_boss_visual: AnimatedSprite2D = $MarsBossVisual
@onready var mars_super_visual: AnimatedSprite2D = $MarsSuperVisual

func configure_mob(index: int) -> void:
	if mars_piranha:
		return
	var species := PlanetMutant.select_species(kind, index)
	if game.room == 12:
		species = game.director.nexo_species(index)
	if game.room == 0 and game.run_mode == "campaign" and not game.experimental_mode and game.director.group < 2:
		if species == &"ember" or game.director.group == 0: return
	if species != &"":
		mutant = PlanetMutant.new(species)
		radius = mutant.traits.radius
		speed *= mutant.traits.speed
		if species == &"gorilla":
			health *= 1.35

func _ready() -> void:
	if mutant:
		mars_visual.hide()
		mutant_visual.show()
		mutant_visual.animation = mutant.species
		if mutant.species == &"mantis":
			mutant_visual.position = Vector2(-2, 6)
		elif mutant.species != &"sludge":
			mutant_visual.scale = Vector2(2, 2)
	elif mars_piranha:
		mars_visual.sprite_frames = PIRANHA_FRAMES
	separation_tick = randf_range(0.0, 0.1)
	update_visual()

func _process(_delta: float) -> void:
	if is_instance_valid(game) and (game.mobile_optimized() or (kind == 0 and not boss and not god)):
		visual_tick += _delta
		if visual_tick < 1.0/30: return
		visual_tick = 0
	update_visual()

func _sync_hit_shader() -> void:
	if not is_instance_valid(game) or game.smoke_mode or game.mobile_optimized():
		return
	var amt := 0.85 if hit_flash > 0 else 0.0
	var shield_tint := shield > 0
	if flash_mat == null:
		if amt <= 0.0:
			return
		flash_mat = ShaderMaterial.new()
		flash_mat.shader = HIT_FLASH_SHADER
		for sprite: AnimatedSprite2D in [mars_visual, mars_boss_visual, mars_super_visual, neptune_visual, neptune_boss_visual, neptune_super_visual, jupiter_visual, jupiter_boss_visual, jupiter_super_visual, final_visual, mutant_visual]:
			if is_instance_valid(sprite):
				sprite.material = flash_mat
	if not is_equal_approx(amt, _last_flash_amt):
		_last_flash_amt = amt
		flash_mat.set_shader_parameter("flash_amount", amt)
	if shield_tint != _last_shield_tint:
		_last_shield_tint = shield_tint
		flash_mat.set_shader_parameter("flash_color", Color(0.55, 0.95, 1.0, 1.0) if shield_tint else Color(1.0, 0.96, 0.9, 1.0))

func update_visual() -> void:
	_sync_hit_shader()
	if mutant:
		mutant.update_sprite(self, mutant_visual)
		return
	# Transform only artwork; movement, warnings and collision keep world axes.
	var pulse := sin(age*7)
	if kind == 0 and not boss and not god:
		if not mars_only:
			mars_only = true
			for sprite in [mars_boss_visual,mars_super_visual,neptune_visual,neptune_boss_visual,neptune_super_visual,jupiter_visual,jupiter_boss_visual,jupiter_super_visual,final_visual]:
				sprite.hide()
				sprite.pause()
			mars_visual.show()
		mars_visual.scale = Vector2(2*(1+.07*pulse),2*(1-.07*pulse))
		mars_visual.position.y = -absf(pulse)*3
		if is_instance_valid(game) and is_instance_valid(game.player):
			mars_visual.flip_h = game.player.position.x < position.x
			if mars_piranha:
				# The authored piranha sprite faces left.
				mars_visual.flip_h = game.player.position.x > position.x
				mars_visual.speed_scale = 3.0 if piranha_bite == PiranhaBite.LUNGE else 1.0
				if piranha_bite in [PiranhaBite.WINDUP, PiranhaBite.LUNGE]:
					mars_visual.flip_h = piranha_bite_direction.x > 0.0
					mars_visual.scale = Vector2(1.85, 1.65) if piranha_bite == PiranhaBite.WINDUP else Vector2(2.25, 1.8)
			mars_visual.modulate = Color(2,2,2) if hit_flash > 0 else Color.WHITE
			if game.state == "playing":
				if not mars_visual.is_playing(): mars_visual.play(&"walk")
			else: mars_visual.pause()
		return
	mars_only = false
	mars_visual.scale = Vector2(2*(1+.07*pulse),2*(1-.07*pulse))
	mars_visual.position.y = -absf(pulse)*3
	mars_boss_visual.rotation = sin(age*3)*.04
	mars_boss_visual.scale = Vector2(3,3*(1+.035*sin(age*4)))
	mars_super_visual.scale = Vector2(2*(1+.05*sin(age*5)),2*(1-.07*sin(age*5)))
	neptune_visual.position.y = -4-sin(age*4)*5
	neptune_visual.rotation = sin(age*3)*.08
	neptune_boss_visual.position.y = -absf(sin(age*4))*7
	neptune_boss_visual.rotation = sin(age*3)*.05
	neptune_super_visual.position.y = -absf(sin(age*6))*9
	neptune_super_visual.rotation = sin(age*6)*.035
	jupiter_visual.rotation = age*9 if jupiter_role == 0 and charge_phase >= 1.95 else sin(age*3)*.06
	jupiter_visual.position.y = -absf(sin(age*4))*3
	jupiter_visual.visible = kind == 2 and not boss and not god
	if jupiter_visual.visible:
		jupiter_visual.modulate = Color(2,2,2) if hit_flash > 0 else Color.WHITE
		# Scripted frames line up with the windup and release, including on pause.
		var charging: bool = jupiter_role == 0 and charge_phase >= 1.35
		if storm_windup > 0 or charging or attack_visual_time > 0:
			jupiter_visual.animation = &"attack"
			jupiter_visual.frame = 0 if storm_windup > 0 or (charging and charge_phase < 1.95) else (1 if charging or attack_visual_time > .15 else 2)
		else:
			jupiter_visual.animation = &"idle"
			jupiter_visual.frame = 0
		jupiter_visual.pause()
	update_jupiter_boss_visual()
	final_visual.visible = god
	if final_visual.visible:
		final_visual.modulate = Color(2,2,2) if hit_flash > 0 else Color.WHITE
		final_visual.rotation = final_rotation
		if is_instance_valid(game) and game.state == "playing": final_visual.play(&"walk")
		else: final_visual.pause()
	else: final_visual.pause()
	neptune_super_visual.visible = kind == 1 and superboss and not god
	if neptune_super_visual.visible and is_instance_valid(game):
		neptune_super_visual.modulate = Color(2,2,2) if hit_flash > 0 else Color.WHITE
		neptune_super_visual.flip_h = game.player.position.x < position.x
		if game.state == "playing": neptune_super_visual.play(&"walk")
		else: neptune_super_visual.pause()
	else: neptune_super_visual.pause()
	neptune_boss_visual.visible = kind == 1 and boss and not superboss
	if neptune_boss_visual.visible and is_instance_valid(game):
		neptune_boss_visual.modulate = Color(2,2,2) if hit_flash > 0 else Color.WHITE
		neptune_boss_visual.flip_h = game.player.position.x < position.x
		if game.state == "playing": neptune_boss_visual.play(&"walk")
		else: neptune_boss_visual.pause()
	else: neptune_boss_visual.pause()
	neptune_visual.visible = kind == 1 and not boss
	if neptune_visual.visible and is_instance_valid(game):
		neptune_visual.modulate = Color(2,2,2) if hit_flash > 0 else Color.WHITE
		neptune_visual.flip_h = game.player.position.x < position.x
		if game.state == "playing": neptune_visual.play(&"walk")
		else: neptune_visual.pause()
	else: neptune_visual.pause()
	mars_super_visual.visible = kind == 0 and superboss and not god
	if mars_super_visual.visible and is_instance_valid(game):
		mars_super_visual.modulate = Color(2, 2, 2) if hit_flash > 0 else Color.WHITE
		mars_super_visual.flip_h = game.player.position.x < position.x
		if game.state == "playing":
			mars_super_visual.play(&"walk")
		else:
			mars_super_visual.pause()
	else:
		mars_super_visual.pause()
	mars_boss_visual.visible = kind == 0 and boss and not superboss
	if mars_boss_visual.visible and is_instance_valid(game):
		mars_boss_visual.modulate = Color(2, 2, 2) if hit_flash > 0 else Color.WHITE
		mars_boss_visual.flip_h = game.player.position.x < position.x
		if game.state == "playing":
			mars_boss_visual.play(&"walk")
		else:
			mars_boss_visual.pause()
	else:
		mars_boss_visual.pause()
	mars_visual.visible = kind == 0 and not boss
	if not mars_visual.visible or not is_instance_valid(game):
		mars_visual.pause()
		return
	mars_visual.modulate = Color(2, 2, 2) if hit_flash > 0 else Color.WHITE
	if is_instance_valid(game.player):
		mars_visual.flip_h = game.player.position.x < position.x
	if game.state == "playing":
		mars_visual.play(&"walk")
	else:
		mars_visual.pause()

func update_jupiter_boss_visual() -> void:
	jupiter_boss_visual.visible = kind == 2 and boss and not superboss and not god
	jupiter_super_visual.visible = kind == 2 and superboss and not god
	var dashing := boss and not boss_warning and fmod(age, 3.2) >= 2.55
	for sprite: AnimatedSprite2D in [jupiter_boss_visual, jupiter_super_visual]:
		if not sprite.visible:
			sprite.pause()
			continue
		# Use combat time for animation: pause freezes frames and transforms together.
		sprite.frame = int(age * 12) % sprite.sprite_frames.get_frame_count(&"walk")
		sprite.pause()
		sprite.modulate = Color(2, 2, 2) if hit_flash > 0 else Color.WHITE
		var size := 2.9 if superboss else 2.0
		var pulse := sin(age * 6) * (.06 if super_telegraph > 0 else .025)
		sprite.scale = Vector2(size * (1 + pulse), size * (1 - pulse))
		if superboss:
			# Orbiting fragments roll around the core; the windup trembles before release.
			sprite.rotation = age * .65 + (sin(age * 35) * .09 if super_telegraph > 0 else 0.0)
			sprite.position.y = -absf(sin(age * 4.5)) * 7
		else:
			# Segmented armor floats, then tumbles with the charge.
			sprite.rotation = age * 10 if dashing else sin(age * 2.5) * .12
			sprite.position.y = -absf(sin(age * 3.5)) * 5
		if boss_warning:
			sprite.position.y += sin(age * 40) * 2

func _physics_process(delta: float) -> void:
	if not is_instance_valid(game) or game.state != "playing" or is_queued_for_deletion():
		return
	age += delta
	attack_visual_time = maxf(0, attack_visual_time-delta)
	final_spin_time = maxf(0, final_spin_time-delta)
	hit_flash -= delta
	shot_cd -= delta*game.enemy_ability_rate()
	var direction: Vector2 = position.direction_to(game.player.position)
	var distance: float = position.distance_to(game.player.position)
	if mars_piranha and _tick_piranha_bite(delta, direction, distance):
		queue_redraw()
		return
	var chase := direction
	route_clock -= delta
	obstruction_tick -= delta
	# Perception can be sampled; actor/projectile collision stays immediate.
	# Staggered caches avoid every enemy tracing the whole canyon every frame.
	if obstruction_tick <= 0:
		var period := .2 if game.mobile_optimized() else (.05 if boss else .1)
		obstruction_tick = period if perception_started else period*(.5+separation_tick*5)
		perception_started = true
		cached_obstructed = false
		var step_size := 32 if game.experimental_mode else 16
		for step in range(1, int(distance / step_size) + 1):
			if game.blocked(position + direction * step * step_size, radius + 4):
				cached_obstructed = true
				break
	var obstructed := cached_obstructed
	if obstructed:
		if route_clock <= 0:
			route_points = game.get_node("Arena").route(position, game.player.position, radius)
			route_clock = 0.35
		while not route_points.is_empty() and position.distance_to(route_points[0]) < 18:
			route_points.remove_at(0)
		if not route_points.is_empty():
			chase = position.direction_to(route_points[0])
	elif not route_points.is_empty():
		route_points.clear()
	var motion := chase * speed
	is_dashing = false
	if mutant:
		motion = mutant.motion(self, delta, chase, direction, distance, obstructed)
	elif kind == 1:
		# Reposition around cover even when already within shooting range.
		motion *= 1.0 if obstructed or distance > 240 else (-0.7 if distance < 150 else 0.0)
	elif kind == 2 and (boss or jupiter_role == 0):
		charge_phase = fmod(age, 2.7)
		if charge_phase < 1.35:
			charge_dir = direction
			motion *= 0.6
		elif charge_phase < 1.95:
			motion = Vector2.ZERO
		else:
			motion = charge_dir * speed * 4.4
			if not boss:
				is_dashing = true
				charge_trail_cd -= delta
				if charge_trail_cd <= 0:
					charge_trail_cd = .4
					game.encounters.add_field("storm", position, 32, .85, .25, self)
	elif kind == 2:
		motion *= 1.0 if obstructed or distance > 270 else (-.6 if distance < 160 else .2)
	if kind == 2 and not boss and not mutant:
		tick_jupiter_mob(delta, direction)
		if storm_windup > 0:
			motion *= .25
	if boss:
		motion = boss_motion(chase, direction, distance, obstructed)
	if god:
		if final_dashing or final_spin_time > 0:
			final_rotation = wrapf(final_rotation + delta * (TAU * 3 if final_dashing else TAU * 1.5), -PI, PI)
		else:
			final_rotation = rotate_toward(final_rotation, 0, delta * TAU * 2)
	motion *= game.deployables.enemy_slowdown(position, boss)
	# Cache the local separation force on mobile instead of scanning every tick.
	separation_tick -= delta
	if separation_tick <= 0:
		separation_tick = .15 if game.mobile_optimized() else .1
		cached_separation = Vector2.ZERO
		for other in game.enemies.get_children():
			if other == self or other.is_queued_for_deletion(): continue
			var gap: Vector2 = position-other.position
			var reach: float = radius + other.radius + 5
			if gap.length_squared() < reach * reach:
				cached_separation += gap.normalized()*75
		var dep_container: Node2D = game.active_deposit_container()
		if is_instance_valid(dep_container):
			for dep in dep_container.get_children():
				if is_queued_for_deletion() or not is_instance_valid(dep) or dep.is_queued_for_deletion(): continue
				if dep.kind != "ore" and dep.kind != "nest": continue
				if dep.kind == "ore" and is_dashing: continue
				var gap: Vector2 = position - dep.position
				var reach: float = radius + dep.radius + 14.0
				if gap.length_squared() < reach * reach:
					var dir := Vector2.RIGHT if gap.is_zero_approx() else gap.normalized()
					cached_separation += dir * 85.0 + dir.orthogonal() * 35.0
	if not is_dashing and not (mutant and mutant.windup > 0):
		motion += cached_separation
	if is_dashing:
		smash_dash_obstacles(motion * delta)
	game.move_actor(self, motion * delta, radius)
	if not mutant and not mars_piranha and distance < radius + 13:
		game.player.hurt(game.enemy_damage(), display_name(), position)
	if superboss:
		tick_superboss(delta)
	if not mutant and not superboss and (kind == 1 or boss) and shot_cd <= 0:
		shot_cd = maxf(0.75, 1.25 - game.room * 0.03) if boss else 2.4
		if boss:
			var count: int = (16 if health < max_health * 0.5 else 10) + game.planet_index * 2
			for i in count:
				game.shoot(position, Vector2.RIGHT.rotated(TAU * i / count + age * 0.3), 1, true)
			var predicted: Vector2 = game.player.position + game.player.velocity.limit_length(350) * .24
			for angle in [-.08, 0, .08]:
				game.shoot(position, position.direction_to(predicted).rotated(angle), 1, true)
		else:
			for angle in [-0.1, 0.1]:
				game.shoot(position, direction.rotated(angle), 1, true)
	queue_redraw()

func _tick_piranha_bite(delta: float, direction: Vector2, distance: float) -> bool:
	match piranha_bite:
		PiranhaBite.CHASE:
			if distance > PIRANHA_TRIGGER_DISTANCE or not has_clear_path(position, game.player.position):
				return false
			piranha_bite_direction = direction if direction != Vector2.ZERO else Vector2.RIGHT
			piranha_bite = PiranhaBite.WINDUP
			piranha_bite_time = PIRANHA_WINDUP
		PiranhaBite.WINDUP:
			piranha_bite_time -= delta
			if piranha_bite_time <= 0.0:
				piranha_bite = PiranhaBite.LUNGE
				piranha_bite_time = PIRANHA_LUNGE_DURATION
		PiranhaBite.LUNGE:
			var start := position
			var slowdown: float = game.deployables.enemy_slowdown(position, false)
			var travel := PIRANHA_LUNGE_SPEED * minf(delta, piranha_bite_time) * slowdown
			game.move_actor(self, piranha_bite_direction * travel, radius)
			var closest := Geometry2D.get_closest_point_to_segment(game.player.position, start, position)
			var hit := closest.distance_to(game.player.position) < radius + 13.0 and has_clear_path(closest, game.player.position)
			piranha_bite_time -= delta
			if hit or piranha_bite_time <= 0.0 or (position - start).dot(piranha_bite_direction) < travel * 0.5:
				piranha_bite = PiranhaBite.RECOVERY
				piranha_bite_time = PIRANHA_RECOVERY
			if hit:
				game.player.hurt(game.enemy_damage(), display_name(), position)
		PiranhaBite.RECOVERY:
			piranha_bite_time -= delta
			if piranha_bite_time <= 0.0:
				piranha_bite = PiranhaBite.CHASE
				return false
	return true


func has_clear_path(origin: Vector2, target: Vector2) -> bool:
	var steps := maxi(1, ceili(origin.distance_to(target) / 8.0))
	for step in range(1, steps + 1):
		if game.blocked(origin.lerp(target, float(step) / steps), 4.0):
			return false
	return true


func hurt(amount: float) -> void:
	if is_queued_for_deletion():
		return
	if shield > 0:
		var absorbed := minf(shield, amount)
		shield -= absorbed
		amount -= absorbed
		game.fx.sparks(position, Color("91eaff"), 8, 140)
		if shield <= 0:
			game.fx.explosion(position, Color("91eaff"), 70)
			game.fx.floating(position + Vector2(-65, -65), I18n.t("ESCUDO QUEBRADO"), Color("91eaff"))
			game.play_sfx("shield", position)
		if amount <= 0:
			hit_flash = 0.0 if game.preferences.access.reduce_flashes else 0.1
			game.play_sfx("hit", position, _biome_sfx_pitch())
			queue_redraw()
			return
	health -= amount
	game.play_sfx("hit", position, _biome_sfx_pitch())
	hit_flash = 0.0 if game.preferences.access.reduce_flashes else 0.10
	game.fx.sparks(position, Color("ffe5a0"), 5, 100)
	if not is_instance_valid(game.preferences) or game.preferences.show_damage_numbers:
		game.fx.floating(position + Vector2(-8, -20), str(snappedf(amount, 0.1)), Color("fff1b8"))
	if health <= 0:
		game.contracts.record("kill")
		if boss:
			game.contracts.record("boss")
		if superboss:
			game.contracts.record("superboss")
			game.reward_planet_superboss()
		game.encounters.clear_owner(self)
		game.kills += 1
		game.phase_kills += 1
		game.score += 1000 if superboss else (500 if boss else 50)
		game.play_sfx("bomb" if boss else "enemy_down", position, 1.0 if boss else _biome_sfx_pitch())
		game.burst(position, game.planet().enemy)
		game.loot.enemy_died(position, boss, superboss)
		game.fx.explosion(position, game.planet().enemy, 100 if boss else 22)
		if boss or superboss:
			game.fx.trigger_hitstop(0.045)
		queue_free()

func tick_jupiter_mob(delta: float, direction: Vector2) -> void:
	if storm_windup > 0:
		storm_windup -= delta
		if storm_windup <= 0:
			attack_visual_time = .3
			if jupiter_role == 2:
				game.encounters.add_field("gravity", position, 210, .8, 2.4, self, 130)
			for i in (3 if jupiter_role == 2 else 5):
				if game.bullets.get_child_count() >= game.projectile_limit():
					break
				var count := 3 if jupiter_role == 2 else 5
				game.shoot(position, storm_aim.rotated((i - (count - 1) * .5) * .13), 1, true)
			game.fx.sparks(position, Color("d3a3ff"), 16, 130)
			shot_cd = 4.5 if jupiter_role == 2 else 2.2
	elif shot_cd <= 0 and jupiter_role != 0:
		if jupiter_role == 2 and not game.director.allow_gravity(): return
		storm_windup = .7
		storm_aim = direction
		game.fx.sparks(position, Color("fff0ac"), 8, 60)

func superboss_name() -> String:
	return Names.name_for(kind, true, true, god, jupiter_role)

func boss_motion(chase: Vector2, direction: Vector2, distance: float, obstructed: bool) -> Vector2:
	final_dashing = false
	is_dashing = false
	var period: float = 2.7 if god else [3.5, 4.0, 3.2][kind]
	var phase := fmod(age, period)
	var cycle := floori(age / period)
	var warning_start := period - 1.3
	var dash_start := period - .65
	boss_warning = phase >= warning_start and phase < dash_start
	if boss_warning:
		if boss_dash_cycle != cycle:
			boss_dash_cycle = cycle
			var predicted: Vector2 = game.player.position + game.player.velocity.limit_length(350) * .28
			boss_locked_dir = position.direction_to(predicted)
			if kind == 1:
				boss_locked_dir = direction.rotated(PI / 2 * (-1 if cycle % 2 else 1))
		return Vector2.ZERO
	if phase >= dash_start:
		final_dashing = god
		is_dashing = true
		return boss_locked_dir * (880 if god else (680 if kind == 1 else 760))
	if obstructed:
		return chase * speed
	if kind == 1 or god:
		var orbit := direction.rotated(PI / 2 * (-1 if cycle % 2 else 1)) * speed * .8
		return orbit + direction * (speed if distance > 330 else (-speed if distance < 210 else 0))
	if kind == 2:
		var predicted: Vector2 = game.player.position + game.player.velocity.limit_length(350) * .35
		return position.direction_to(predicted) * speed * 1.2
	return chase * speed

func tick_superboss(delta: float) -> void:
	var phase := 3 if health < max_health * 0.25 else (2 if health < max_health * 0.55 else 1)
	if phase != super_phase:
		super_phase = phase
		game.message = "BOSS • %s • FASE %d" % [superboss_name(), phase]
		game.message_time = 2.5
		game.pending += ceili(8*game.wave_factor())
		game.encounters.clear_owner(self)
		super_followups.clear()
		super_telegraph = 0
		super_attack_timer = 1.2
		if god:
			shield = maxf(shield, max_shield * .35)
		# A short break in projectiles makes the new phase readable.
		for bullet in game.bullets.get_children():
			if bullet.hostile:
				bullet.queue_free()
		game.fx.explosion(position, game.planet().accent, 100)
		game.play_sfx("boss_alert")
		var hud_node := game.get_node_or_null("UI/HUD")
		if is_instance_valid(hud_node) and is_instance_valid(hud_node.get("visual_hud")):
			hud_node.visual_hud.show_boss_banner("%s — FASE %d" % [superboss_name(), super_phase], "PADRÃO DE ATAQUE INTENSIFICADO", game.planet().accent, 2.4)
	# Cosmetic corona and satellites are visually dense but never cause damage.
	super_aura_timer -= delta
	if super_aura_timer <= 0:
		super_aura_timer = 0.12
		var satellites := 3 if game.mobile_optimized() else 8
		for i in satellites:
			var at := position + Vector2.RIGHT.rotated(age + i * TAU / satellites) * (radius + 24)
			game.fx.sparks(at, game.planet().accent, 3, 85)
	for index in range(super_followups.size() - 1, -1, -1):
		super_followups[index].delay -= delta
		if super_followups[index].delay <= 0:
			var salvo: Dictionary = super_followups[index]
			super_followups.remove_at(index)
			fire_super_layer(salvo.pattern, salvo.layer)
	if super_telegraph > 0:
		super_telegraph -= delta
		if super_telegraph <= 0:
			fire_super_attack()
			super_attack_index += 1
			super_attack_timer = 2.2 - super_phase * 0.25
	else:
		super_attack_timer -= delta*game.enemy_ability_rate()
		if super_attack_timer <= 0:
			super_telegraph = 0.9
			super_aim = position.direction_to(game.player.position + game.player.velocity.limit_length(350) * .25)
			super_gap_angle = super_aim.angle() + 0.7
			game.fx.sparks(position, game.planet().accent, 24, 75)

func fire_super_attack() -> void:
	var pattern := super_attack_index % 3
	if god and pattern != 1: final_spin_time = .65
	game.encounters.super_attack(self, pattern)
	fire_super_layer(pattern, 0)
	for layer in range(1, super_phase + 1):
		super_followups.append({"delay": layer * 0.24, "pattern": pattern, "layer": layer})
	game.fx.sparks(position, game.planet().accent, 100, 220)

func fire_super_layer(pattern: int, layer: int) -> void:
	match pattern:
		0:
			var count := 32 + super_phase * 8
			for i in count:
				var angle := i * TAU / count + layer * 0.09
				# All layers share a generous safe corridor, shown during the warning.
				if absf(angle_difference(angle, super_gap_angle)) > 0.30:
					super_shard(Vector2.RIGHT.rotated(angle), 130 + super_phase * 12 + layer * 5)
		1:
			for side in [-1, 1]:
				for i in 7 + super_phase * 2:
					var direction := super_aim.rotated((i - (6 + super_phase * 2) / 2.0) * 0.11 + side * 0.48)
					super_shard(direction, 155 + layer * 8, Vector2(-super_aim.y, super_aim.x) * side * 65)
		2:
			for arm in 6:
				for i in super_phase + 2:
					super_shard(Vector2.RIGHT.rotated(arm * TAU / 6 + super_gap_angle + layer * 0.13 + (i - (super_phase + 1) / 2.0) * 0.10), 145 + layer * 10)
	game.fx.sparks(position, game.planet().accent, 40, 150)

func super_shard(direction: Vector2, velocity: float, offset: Vector2 = Vector2.ZERO) -> void:
	if game.bullets.get_child_count() >= game.projectile_limit():
		return
	var bullet = game.shoot(position + offset + direction * (radius - 20), direction, 1, true)
	if bullet == null: return
	bullet.velocity = direction * velocity*1.18
	bullet.radius = 5
	bullet.life = 3.5

func _draw() -> void:
	if not is_instance_valid(game):
		return
	if mutant:
		mutant.draw_attack(self)
	if mars_piranha and piranha_bite == PiranhaBite.WINDUP:
		draw_line(piranha_bite_direction * radius, piranha_bite_direction * PIRANHA_TRIGGER_DISTANCE, Color(1, 0.72, 0.35, 0.85), 3)
	if not use_placeholder_graphics:
		return
	var color: Color = Color.WHITE if hit_flash > 0 else (game.planet().enemy if god else game.Planets.BY_KIND[mini(kind, 2)].enemy)
	draw_circle(Vector2(0, 8), radius + 2, Color(0, 0, 0, 0.25))
	var sprite_body := kind == 0 or (kind == 1 and not god) or kind == 2 or god
	if sprite_body:
		pass
	elif god:
		var points := PackedVector2Array()
		for i in 12:
			points.append(Vector2.RIGHT.rotated(i * TAU / 12 - PI / 2) * radius * (1.5 if i % 2 == 0 else .7))
		draw_colored_polygon(points, Color("d6b2ff"))
		for i in 8:
			var at := Vector2.RIGHT.rotated(age * .6 + i * TAU / 8) * (radius + 35)
			draw_circle(at, 7, Color("ffe5a0"))
	elif kind == 0:
		for i in 6:
			var point := Vector2.RIGHT.rotated(TAU * i / 6) * radius
			draw_line(point * 0.7, point * 1.5 + Vector2(0, sin(age * 10 + i) * 3), color, 3)
		draw_circle(Vector2.ZERO, radius, color)
	elif kind == 1:
		for i in 4:
			var point := Vector2.RIGHT.rotated(i * PI / 2) * radius * 1.2
			draw_rect(Rect2(point.snapped(Vector2(2, 2)) - Vector2(3, 3), Vector2(6, 6)), color)
		var points := PackedVector2Array([Vector2(0, -radius), Vector2(radius * 0.7, -radius * 0.7), Vector2(radius, 0), Vector2(radius * 0.7, radius * 0.7), Vector2(0, radius), Vector2(-radius * 0.7, radius * 0.7), Vector2(-radius, 0), Vector2(-radius * 0.7, -radius * 0.7)])
		draw_colored_polygon(points, color)
		draw_line(Vector2(-radius * 0.6, 0), Vector2(radius * 0.6, 0), Color("e3fcff"), 2)
	else:
		draw_rect(Rect2(Vector2(-radius, -radius), Vector2.ONE * radius * 2), color)
		if not boss and jupiter_role == 1:
			draw_line(Vector2(-radius, 0), Vector2(radius, 0), Color("fff0ac"), 4)
		elif not boss and jupiter_role == 2:
			draw_arc(Vector2.ZERO, radius + 7, age, age + TAU * .85, 20, Color("87e8ff"), 3)
		if storm_windup > 0:
			draw_line(Vector2.ZERO, storm_aim * 250, Color(1, .7, .9, .65), 2)
		if charge_phase >= 1.5 and charge_phase < 2.1:
			draw_line(Vector2.ZERO, charge_dir * 150, Color(1, 0.4, 0.5, 0.5), 2)
	if not sprite_body:
		draw_circle(Vector2(0, -2), radius * 0.43, Color("202338"))
		draw_circle(Vector2(3, -4), radius * 0.17, Color("fff1b8"))
	if kind == 2 and not boss and not mutant:
		if jupiter_role == 1: draw_line(Vector2(-10, radius+4), Vector2(10, radius+4), Color("fff0ac"), 2)
		elif jupiter_role == 2: draw_arc(Vector2.ZERO, radius+7, age, age+TAU*.85, 20, Color("87e8ff"), 2)
		if storm_windup > 0: draw_line(Vector2.ZERO, storm_aim*250, Color(1,.7,.9,.65), 2)
		if jupiter_role == 0 and charge_phase >= 1.35 and charge_phase < 1.95: draw_line(Vector2.ZERO,charge_dir*150,Color(1,.4,.5,.5),2)
	if boss or health < max_health:
		draw_rect(Rect2(-radius, -radius - 13, radius * 2, 4), Color("181828"))
		draw_rect(Rect2(-radius, -radius - 13, radius * 2 * maxf(health / max_health, 0), 4), Color("ff7e8d"))
	if shield > 0:
		draw_arc(Vector2.ZERO, radius + 13, 0, TAU, 40, Color("78dfff"), 4)
		draw_rect(Rect2(-radius, -radius - 20, radius * 2 * shield / max_shield, 4), Color("78dfff"))
	if boss_warning:
		draw_line(Vector2.ZERO, boss_locked_dir * 360, Color(1, .78, .4, .8), 4)
	if superboss:
		for ring in 3:
			draw_arc(Vector2.ZERO, radius + 18 + ring * 14, -age * (ring + 1), -age * (ring + 1) + TAU * 0.72, 32, Color(game.planet().accent, 0.35), 2)
		draw_arc(Vector2.ZERO, radius + 8, age, age + TAU * 0.8, 24, Color(game.planet().accent, 0.8), 3)
		for i in 6:
			var at := Vector2.RIGHT.rotated(age * 0.5 + i * TAU / 6) * (radius + 12)
			draw_rect(Rect2(at.snapped(Vector2(2, 2)) - Vector2(3, 3), Vector2(6, 6)), game.planet().accent)
		if super_telegraph > 0:
			draw_arc(Vector2.ZERO, radius + 16, 0, TAU, 32, Color("fff0ac"), 3)
			if super_attack_index % 3 == 1:
				draw_line(Vector2.ZERO, super_aim * 300, Color(1, 0.9, 0.6, 0.7), 3)
			elif super_attack_index % 3 == 0:
				for side in [-1, 1]:
					draw_line(Vector2.ZERO, Vector2.RIGHT.rotated(super_gap_angle + side * 0.30) * 320, Color(0.45, 1, 0.8, 0.65), 2)

func smash_dash_obstacles(step_vec: Vector2) -> void:
	## Esmaga minérios e props destrutíveis de cenário ao longo do trajeto do dash inimigo.
	var dest_pos := position + step_vec
	var smash_reach := radius + 8.0
	if game.has_node("Arena"):
		var arena_node := game.get_node("Arena")
		if arena_node.has_method("damage_props_along_segment"):
			var hit_props: int = arena_node.damage_props_along_segment(position, dest_pos, smash_reach, 10.0 if boss else 4.0, true)
			if hit_props > 0:
				game.fx.kick(2.0 if boss else 1.1)
	var dep_container: Node2D = game.active_deposit_container()
	if is_instance_valid(dep_container):
		for dep in dep_container.get_children():
			if not is_instance_valid(dep) or dep.is_queued_for_deletion() or dep.kind != "ore":
				continue
			var closest := Geometry2D.get_closest_point_to_segment(dep.position, position, dest_pos)
			var reach: float = smash_reach + float(dep.radius)
			if closest.distance_squared_to(dep.position) <= reach * reach:
				var dep_pos: Vector2 = dep.position
				dep.hurt(12.0 if boss else 8.0)
				if dep.is_queued_for_deletion():
					game.fx.sparks(dep_pos, Color("ffd28a"), 10, 145)
					game.play_sfx("enemy_down", dep_pos)
					game.fx.kick(2.0 if boss else 1.2)
					if is_instance_valid(game.loot):
						game.loot.queue_redraw()


func display_name() -> String:
	if mutant:
		return I18n.t(Names.MUTANTS[mutant.species])
	if mars_piranha:
		return I18n.t("PIRANHA MARCIANA")
	return Names.name_for(kind, boss, superboss, god, jupiter_role)

func _biome_sfx_pitch() -> float:
	if not is_instance_valid(game):
		return 1.0
	return [1.00, 0.86, 1.16, 0.94, 1.10][clampi(game.planet_index, 0, 4)]
