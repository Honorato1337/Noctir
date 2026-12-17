extends Node2D

const ATLAS_TEX: Texture2D = preload("res://assets/effects/projectiles_16x16.png")

var velocity := Vector2.ZERO
var damage := 1.0
var hostile := false
var source_name := ""
var frost := false
var echo := false
var life := 2.5
@export var radius := 4.0
@export var use_placeholder_graphics := true
var game: Node2D
var pull_origin := Vector2.INF
var mark_shot := false
var return_shot := false
var knockback := 0.0
var pierces := 0
var hit_ids: Array[int] = []

func _physics_process(delta: float) -> void:
	if not is_instance_valid(game) or not game.firing_allowed() or (hostile and game.state != "playing"):
		return
	life -= delta
	position += velocity * delta
	var hit_wall: bool = game.blocked(position, radius)
	if life <= 0 or not game.arena.has_point(position) or hit_wall:
		if hit_wall:
			var arena_node := game.get_node_or_null("Arena")
			if is_instance_valid(arena_node) and arena_node.has_method("damage_prop_at"):
				arena_node.damage_prop_at(position, radius + 4.0, damage, hostile)
		game.fx.sparks(position, Color("78dfff") if frost else (Color("ff707d") if hostile else Color("ffe5a0")), 3, 65)
		queue_free()
		return
	if hostile:
		if position.distance_squared_to(game.player.position) < (radius + 13) * (radius + 13):
			var cause := source_name if not source_name.is_empty() else ("Estilhaço de gelo" if frost else "Disparo inimigo")
			game.player.hurt(maxi(1, ceili(damage)), cause, game.player.position - velocity)
			queue_free()
	else:
		for enemy in game.projectile_targets(position):
			if not is_instance_valid(enemy) or enemy.is_queued_for_deletion(): continue
			if enemy.get_instance_id() in hit_ids: continue
			var reach: float = radius + enemy.radius + (13 if enemy.shield > 0 else 0)
			if position.distance_squared_to(enemy.position) < reach * reach:
				if enemy.is_in_group("expedition_static"):
					enemy.hurt_from_projectile(damage)
				else:
					if mark_shot:
						enemy.set_meta("return_until",game.player.clock + 5.0)
						game.fx.sparks(enemy.position,Color("79ffdf"),4,45)
					elif return_shot and float(enemy.get_meta("return_until",-1)) >= game.player.clock:
						pierces = 1
						return_shot = false
						enemy.remove_meta("return_until")
					enemy.hurt(damage)
				hit_ids.append(enemy.get_instance_id())
				if pull_origin.is_finite() and not enemy.is_queued_for_deletion() and not enemy.is_in_group("expedition_static"):
					if not enemy.boss: game.move_actor(enemy,(pull_origin-enemy.position).limit_length(knockback),enemy.radius)
				elif knockback > 0 and not enemy.is_queued_for_deletion() and not enemy.is_in_group("expedition_static"): game.move_actor(enemy,velocity.normalized()*knockback*(0.2 if enemy.boss else 1.0),enemy.radius)
				if pierces > 0: pierces -= 1
				else: queue_free()
				break
	# Shape and color are fixed at spawn; moving the node needs no redraw.

func _draw() -> void:
	if not use_placeholder_graphics:
		return
	var color := Color("ff707d") if hostile else (Color("71eadb") if echo else Color("ffe5a0"))
	if frost:
		color = Color("78dfff")
	if velocity.length_squared() > 1.0:
		draw_line(-velocity.normalized() * 10, Vector2.ZERO, Color(color, 0.55), maxf(1.5, radius * 1.1))
	if hostile and is_instance_valid(game) and game.preferences.access.contrast:
		draw_circle(Vector2.ZERO, radius + 5, Color("080b18"))
		draw_circle(Vector2.ZERO, radius + 3, Color.WHITE)
		draw_circle(Vector2.ZERO, radius + 1, Color("080b18"))
		if frost:
			draw_colored_polygon(PackedVector2Array([Vector2.UP * radius, Vector2.RIGHT * radius, Vector2.DOWN * radius, Vector2.LEFT * radius]), Color("56efff"))
		else:
			draw_circle(Vector2.ZERO, radius, Color("ffbf35"))
		return
	if ATLAS_TEX:
		var frame := 2 if frost else (1 if hostile else (3 if echo else 0))
		var src := Rect2(frame * 16, 0, 16, 16)
		var draw_size := clampf(radius * 3.5, 14.0, 32.0)
		draw_texture_rect_region(ATLAS_TEX, Rect2(-draw_size * 0.5, -draw_size * 0.5, draw_size, draw_size), src)
		return
	draw_circle(Vector2.ZERO, radius + 3, Color(color, 0.15))
	if hostile:
		draw_line(-velocity.normalized() * 10, Vector2.ZERO, Color("12173d"), radius * 1.9 + 2.0)
		draw_circle(Vector2.ZERO, radius + 2.0, Color("12173d"))
	draw_line(-velocity.normalized() * 10, Vector2.ZERO, color, radius * 1.5)
	if frost:
		draw_colored_polygon(PackedVector2Array([Vector2(0, -radius - 2), Vector2(radius, 0), Vector2(0, radius + 2), Vector2(-radius, 0)]), color)
		draw_rect(Rect2(-1, -2, 2, 4), Color("fff5e8"))
	else:
		draw_circle(Vector2.ZERO, radius, color)
		if hostile:
			draw_circle(Vector2.ZERO, maxf(1.5, radius * 0.45), Color("fff5e8"))
