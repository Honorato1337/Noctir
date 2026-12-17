extends RefCounted

const Weapons = preload("res://scripts/combat/weapon_catalog.gd")
const TRACE_STEP := 4.0
const WALL_CLEARANCE := 3.0


static func cast(game: Node2D, origin: Vector2, aim: Vector2, key: String, amount: float, sequence: int, echo := false) -> void:
	if aim.is_zero_approx():
		return
	var direction := aim.normalized()
	var laser := key == "laser"
	var distance := float(Weapons.reach(key))
	var wall := false
	if echo and not laser: game.player.evolution.leave_blade(game,origin)
	for step in range(1, ceili(distance / TRACE_STEP) + 1):
		var offset := minf(step * TRACE_STEP, distance)
		var point := origin + direction * offset
		if not game.arena.has_point(point) or game.blocked(point, WALL_CLEARANCE):
			distance = offset
			wall = true
			break

	var candidates: Array[Dictionary] = []
	for target in game.damage_targets():
		if not is_instance_valid(target) or target.is_queued_for_deletion():
			continue
		var offset: Vector2 = target.position - origin
		var projection := offset.dot(direction)
		var radius: float = target.radius + (3.0 if laser else 10.0)
		if laser and target.shield > 0:
			radius += 13.0
		var perpendicular_squared := maxf(0.0, offset.length_squared() - projection * projection)
		if perpendicular_squared >= radius * radius:
			continue
		var half_chord := sqrt(radius * radius - perpendicular_squared)
		var entry := maxf(0.0, projection - half_chord)
		if projection >= 0.0 and entry < distance:
			candidates.append({"target":target, "entry":entry})
	candidates.sort_custom(func(a, b): return a.entry < b.entry)

	var piercing := laser and sequence > 0 and sequence % 4 == 0
	var hits_left := 2 if piercing else 1
	for hit in candidates:
		var target: Node2D = hit.target
		if not is_instance_valid(target) or target.is_queued_for_deletion():
			continue
		if laser and target.is_in_group("expedition_static"):
			target.hurt_from_projectile(amount)
		else:
			if laser: game.player.evolution.laser_hit(game,target,echo,amount)
			target.hurt(amount)
		hits_left -= 1
		if hits_left == 0:
			distance = hit.entry
			wall = false
			break

	var impact := origin + direction * distance
	if wall:
		var arena := game.get_node_or_null("Arena")
		if arena != null and arena.has_method("damage_prop_at"):
			arena.damage_prop_at(impact, WALL_CLEARANCE + 4.0, amount)
	if laser:
		var start := origin + direction * minf(36.0, distance * 0.5)
		game.fx.laser_beam(start, impact, piercing)
	elif wall or hits_left == 0:
		game.fx.sparks(impact, Color("ffb354") if wall else Color("ffe577"), 4, 95, 1)
