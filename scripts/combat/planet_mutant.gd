extends RefCounted

# The animation key also selects the attack. Keep planet kind for mixed waves.
const Planets = preload("res://scripts/world/planets.gd")
const TRAITS := {
	# Trigger range, warning, cooldown, body radius and movement multiplier.
	&"spitter": {"reach": 315.0, "warning": 0.55, "cooldown": 3.3, "radius": 16, "speed": 0.92},
	&"ember": {"reach": 295.0, "warning": 0.85, "cooldown": 5.0, "radius": 17, "speed": 0.86},
	&"gorilla": {"reach": 155.0, "warning": 0.72, "cooldown": 3.9, "radius": 21, "speed": 1.1},
	&"mantis": {"reach": 112.0, "warning": 0.52, "cooldown": 1.9, "radius": 19, "speed": 1.16},
	&"sludge": {"reach": 320.0, "warning": 1.0, "cooldown": 5.3, "radius": 16, "speed": 0.8},
}
const SLASH_HALF_ANGLE := PI * 0.32
const FAN_STEP := 0.25
const SPOKES := 8

var species: StringName
var traits: Dictionary
var aim := Vector2.RIGHT
var windup := 0.0

static func select_species(kind: int, index: int) -> StringName:
	# Coprime periods keep all variants reachable when Nexo cycles three kinds.
	match kind:
		Planets.MARS.kind:
			if index % 8 == 3: return &"spitter"
			if index % 8 == 6: return &"ember"
		Planets.JUPITER.kind:
			if index % 5 == 0: return &"gorilla"
		Planets.NEPTUNE.kind:
			if index % 8 == 3: return &"sludge"
			if index % 8 == 6: return &"mantis"
	return &""

func _init(key: StringName) -> void:
	species = key
	traits = TRAITS[key]

func update_sprite(enemy: Node2D, sprite: AnimatedSprite2D) -> void:
	var game: Node2D = enemy.game
	var facing: float = aim.x if windup > 0 else game.player.position.x - enemy.position.x
	sprite.flip_h = facing < 0
	sprite.speed_scale = 1.65 if windup > 0 else 1.0
	sprite.modulate = Color(2, 2, 2) if enemy.hit_flash > 0 else Color.WHITE
	if game.state != "playing":
		sprite.pause()
	elif not sprite.is_playing():
		sprite.play(species)

func motion(enemy: Node2D, delta: float, chase: Vector2, direction: Vector2, distance: float, obstructed: bool) -> Vector2:
	if windup > 0:
		windup = maxf(0.0, windup - delta)
		if windup <= 0:
			_release(enemy)
			enemy.shot_cd = traits.cooldown
			enemy.attack_visual_time = 0.16
		return Vector2.ZERO
	if enemy.attack_visual_time > 0:
		return Vector2.ZERO
	if obstructed or distance > traits.reach:
		return chase * enemy.speed
	if enemy.shot_cd <= 0 and enemy.game.director.clock >= enemy.game.director.next_special and enemy.has_clear_path(enemy.position, enemy.game.player.position) and enemy.game.director.allow_warning(enemy):
		aim = direction if not direction.is_zero_approx() else Vector2.RIGHT
		windup = traits.warning
		# Field warnings and damage share the exact same fixed world coordinates.
		if species == &"ember":
			for i in 3:
				var point: Vector2 = enemy.game.player.position + aim * (i - 1) * 64.0
				if (point - enemy.position).dot(aim) > 0 and enemy.has_clear_path(enemy.position, point):
					enemy.game.encounters.add_field("blast", point, 25, windup + i * 0.2, 0.23, enemy, 0, enemy.display_name())
		elif species == &"sludge":
			enemy.game.encounters.add_field("frost", enemy.game.player.position, 48, windup, 1.7, enemy, 0, enemy.display_name())
		return Vector2.ZERO
	if species == &"mantis" or species == &"gorilla":
		return chase * enemy.speed if distance > traits.reach * 0.72 else Vector2.ZERO
	return -direction * enemy.speed * 0.6 if distance < 155 else Vector2.ZERO

func _release(enemy: Node2D) -> void:
	var game: Node2D = enemy.game
	match species:
		&"spitter":
			for i in range(-1, 2):
				_shoot(enemy, aim.rotated(i * FAN_STEP))
		&"gorilla":
			for i in SPOKES:
				_shoot(enemy, aim.rotated(i * TAU / SPOKES))
			game.fx.sparks(enemy.position, Color("d3a3ff"), 8, 95)
		&"mantis":
			var offset: Vector2 = game.player.position - enemy.position
			if offset.length() <= traits.reach and (offset.is_zero_approx() or absf(aim.angle_to(offset)) <= SLASH_HALF_ANGLE):
				if enemy.has_clear_path(enemy.position, game.player.position):
					game.player.hurt(game.enemy_damage(), enemy.display_name(), enemy.position)
			game.fx.sparks(enemy.position + aim * 38, Color("b5eeff"), 6, 75)

func _shoot(enemy: Node2D, direction: Vector2) -> void:
	# game.shoot normally starts 35 px ahead. Start at the body to respect nearby cover.
	var shot: Node2D = enemy.game.shoot(enemy.position, direction, 1, true)
	if shot != null:
		shot.source_name = enemy.display_name()
		shot.position = enemy.position + direction * enemy.radius

func draw_attack(enemy: Node2D) -> void:
	if windup <= 0 and enemy.attack_visual_time <= 0:
		return
	var progress: float = 1.0 - windup / traits.warning
	match species:
		&"spitter":
			for i in range(-1, 2):
				_draw_ray(enemy, aim.rotated(i * FAN_STEP), 120, progress, Color("d6fb68"))
		&"gorilla":
			for i in SPOKES:
				_draw_ray(enemy, aim.rotated(i * TAU / SPOKES), 82, progress, Color("edbaff"))
		&"mantis":
			var left := aim.angle() - SLASH_HALF_ANGLE
			var right := aim.angle() + SLASH_HALF_ANGLE
			var color := Color("a1eeff")
			var reach: float = traits.reach
			enemy.draw_line(Vector2.ZERO, Vector2.from_angle(left) * reach, color, 2)
			enemy.draw_line(Vector2.ZERO, Vector2.from_angle(right) * reach, color, 2)
			enemy.draw_arc(Vector2.ZERO, reach, left, right, 24, color, 2)
			enemy.draw_arc(Vector2.ZERO, reach * progress, left, right, 24, Color.WHITE, 5 if windup <= 0 else 2)

func _draw_ray(enemy: Node2D, direction: Vector2, length: float, progress: float, color: Color) -> void:
	var start: Vector2 = direction * (enemy.radius + 4)
	enemy.draw_line(start, direction * length, Color("0b1026"), 4)
	enemy.draw_line(start, direction * length, color, 2)
	enemy.draw_circle(start.lerp(direction * length, progress), 3, Color.WHITE)
