extends Node2D

## Gerencia os props destrutíveis de `TilesDecoracao` nas arenas:
## - Dano por projéteis, golpe corpo a corpo e bomba orbital
## - Rachaduras, piscada de impacto, estilhaços e apagamento do halo luminoso
## - Liberação dinâmica de `decor_obstacles` e da malha A* após quebrar
## - Chance tática (20%) de soltar 1 moeda bônus durante combate ativo

var game: Node2D
var arena_node: Node2D
var decor_layer: TileMapLayer
var props: Array[Dictionary] = []
var rubble: Array[Dictionary] = []
var _rubble_node: Node2D
var _erased: Array[Dictionary] = []


class RubbleLayer extends Node2D:
	var owner_ref: Node2D

	func _draw() -> void:
		if not is_instance_valid(owner_ref):
			return
		for bit: Dictionary in owner_ref.rubble:
			var pos: Vector2 = bit.pos
			var c: Color = bit.color
			var a: Color = bit.accent
			var kind := str(bit.kind)
			var s := int(bit.seed)
			draw_rect(Rect2(pos + Vector2(-10, 4), Vector2(20, 7)), Color(0.03, 0.04, 0.08, 0.42))
			if kind == "crystal":
				for i in 5:
					var ox := float(((s + i * 17) % 21) - 10)
					var oy := float(((s + i * 29) % 15) - 6)
					draw_rect(Rect2(pos + Vector2(ox, oy), Vector2(5, 3)), c if i % 2 == 0 else a)
					draw_rect(Rect2(pos + Vector2(ox + 1, oy - 1), Vector2(2, 2)), Color("f0fcff"))
			elif kind == "wood":
				for i in 4:
					var ox := float(((s + i * 19) % 19) - 10)
					var oy := float(((s + i * 13) % 13) - 5)
					draw_rect(Rect2(pos + Vector2(ox, oy), Vector2(9, 3)), c if i % 2 == 0 else a)
					draw_rect(Rect2(pos + Vector2(ox, oy), Vector2(9, 1)), a.darkened(0.25))
			elif kind == "spore":
				for i in 5:
					var ox := float(((s + i * 23) % 19) - 9)
					var oy := float(((s + i * 11) % 13) - 5)
					draw_circle(pos + Vector2(ox, oy), 2.5 if i % 2 == 0 else 1.8, c if i % 2 == 0 else a)
			else:
				for i in 5:
					var ox := float(((s + i * 15) % 21) - 10)
					var oy := float(((s + i * 21) % 13) - 5)
					draw_rect(Rect2(pos + Vector2(ox, oy), Vector2(6, 4)), c if i % 2 == 0 else a)
					draw_rect(Rect2(pos + Vector2(ox + 1, oy + 1), Vector2(3, 2)), Color("12173d"))


func _ready() -> void:
	z_index = 1
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rubble_node = RubbleLayer.new()
	_rubble_node.name = "Rubble"
	_rubble_node.owner_ref = self
	_rubble_node.z_index = -2
	_rubble_node.z_as_relative = false
	_rubble_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_rubble_node)


func _prop_profile(atlas: Vector2i) -> Dictionary:
	if atlas == Vector2i(0, 2):
		return {"hp": 2.0, "color": Color("c88b55"), "accent": Color("6e4427"), "kind": "wood"}
	if atlas == Vector2i(3, 0):
		return {"hp": 2.0, "color": Color("58d9e8"), "accent": Color("1f6885"), "kind": "spore"}
	if atlas == Vector2i(4, 1):
		return {"hp": 2.0, "color": Color("8ee8ff"), "accent": Color("4b5d7a"), "kind": "metal"}
	if atlas == Vector2i(3, 2):
		return {"hp": 3.0, "color": Color("7ef2ff"), "accent": Color("b69bff"), "kind": "crystal"}
	if atlas == Vector2i(0, 3):
		return {"hp": 3.0, "color": Color("ff9e58"), "accent": Color("4a3d4f"), "kind": "metal"}
	if atlas in [Vector2i(2, 1), Vector2i(3, 1)]:
		return {"hp": 4.0, "color": Color("939db5"), "accent": Color("3a4259"), "kind": "stone"}
	return {"hp": 3.0, "color": Color("7ea6c8"), "accent": Color("29384d"), "kind": "metal"}


func restore_erased() -> void:
	if is_instance_valid(decor_layer):
		for saved: Dictionary in _erased:
			decor_layer.set_cell(saved.cell, int(saved.source_id), saved.atlas, int(saved.alt))
	_erased.clear()


func setup(p_game: Node2D, p_arena: Node2D, p_decor: TileMapLayer, entries: Array[Dictionary]) -> void:
	restore_erased()
	game = p_game
	arena_node = p_arena
	decor_layer = p_decor
	props.clear()
	rubble.clear()
	for entry: Dictionary in entries:
		var atlas: Vector2i = entry.atlas
		var prof := _prop_profile(atlas)
		var cell: Vector2i = entry.cell
		var source_id := p_decor.get_cell_source_id(cell) if is_instance_valid(p_decor) else 1
		var alt := p_decor.get_cell_alternative_tile(cell) if is_instance_valid(p_decor) else 0
		props.append({
			"cell": cell,
			"source_id": source_id,
			"atlas": atlas,
			"alt": alt,
			"pos": entry.pos,
			"rect": entry.rect,
			"hp": float(prof.hp),
			"max_hp": float(prof.hp),
			"hit_flash": 0.0,
			"shake_t": 0.0,
			"color": prof.color,
			"accent": prof.accent,
			"kind": prof.kind,
		})
	queue_redraw()
	if is_instance_valid(_rubble_node):
		_rubble_node.queue_redraw()


func _process(delta: float) -> void:
	var dirty := false
	for p: Dictionary in props:
		if float(p.hit_flash) > 0.0:
			p.hit_flash = maxf(0.0, float(p.hit_flash) - delta)
			dirty = true
		if float(p.shake_t) > 0.0:
			p.shake_t = maxf(0.0, float(p.shake_t) - delta)
			dirty = true
	if dirty:
		queue_redraw()


func damage_at(point: Vector2, radius: float, amount: float, hostile: bool = false) -> bool:
	for index in range(props.size() - 1, -1, -1):
		var p: Dictionary = props[index]
		var rect: Rect2 = p.rect
		if rect.grow(radius).has_point(point):
			_apply_damage(index, maxf(1.0, amount), hostile)
			return true
	return false


func damage_in_arc(origin: Vector2, direction: Vector2, max_range: float, amount: float) -> int:
	var hit_count := 0
	var dir := direction.normalized()
	for index in range(props.size() - 1, -1, -1):
		var p: Dictionary = props[index]
		var offset: Vector2 = p.pos - origin
		var dist := offset.length()
		if dist <= max_range + 12.0 and (dist < 20.0 or dir.dot(offset / dist) >= 0.25):
			_apply_damage(index, maxf(1.0, amount), false)
			hit_count += 1
	return hit_count


func damage_in_radius(origin: Vector2, radius: float, amount: float) -> int:
	var hit_count := 0
	for index in range(props.size() - 1, -1, -1):
		var p: Dictionary = props[index]
		if origin.distance_to(p.pos) <= radius + 14.0:
			_apply_damage(index, maxf(1.0, amount), false)
			hit_count += 1
	return hit_count


func damage_along_segment(from_pos: Vector2, to_pos: Vector2, radius: float, amount: float, hostile: bool = false) -> int:
	var hit_count := 0
	for index in range(props.size() - 1, -1, -1):
		var p: Dictionary = props[index]
		var closest := Geometry2D.get_closest_point_to_segment(p.pos, from_pos, to_pos)
		if (p.rect as Rect2).grow(radius).has_point(closest):
			_apply_damage(index, maxf(1.0, amount), hostile)
			hit_count += 1
	return hit_count


func _apply_damage(index: int, dmg: float, hostile: bool) -> void:
	var p: Dictionary = props[index]
	p.hp = float(p.hp) - dmg
	p.hit_flash = 0.12
	p.shake_t = 0.14
	if is_instance_valid(game):
		game.fx.sparks(p.pos, p.color, 4, 95)
		game.play_sfx("hit", p.pos)
	if float(p.hp) <= 0.0:
		_shatter_prop(index, hostile)
	else:
		queue_redraw()


func _shatter_prop(index: int, hostile: bool) -> void:
	var p: Dictionary = props[index]
	props.remove_at(index)
	_erased.append({"cell": p.cell, "source_id": p.source_id, "atlas": p.atlas, "alt": p.alt})
	if is_instance_valid(decor_layer):
		decor_layer.erase_cell(p.cell)
	var target_rect: Rect2 = p.rect
	if is_instance_valid(arena_node):
		for di in range(arena_node.decor_obstacles.size() - 1, -1, -1):
			var d_obs: Rect2 = arena_node.decor_obstacles[di]
			if d_obs == target_rect or d_obs.get_center().distance_to(p.pos) < 6.0:
				arena_node.decor_obstacles.remove_at(di)
		_reopen_navigation(target_rect)
		var lighting := arena_node.get_node_or_null("ArenaLighting")
		if is_instance_valid(lighting) and lighting.has_method("extinguish_at"):
			lighting.extinguish_at(p.pos, 32.0)
	rubble.append({
		"pos": p.pos,
		"color": p.color,
		"accent": p.accent,
		"kind": p.kind,
		"seed": abs(hash(p.cell)) + rubble.size() * 17,
	})
	if is_instance_valid(game):
		game.fx.sparks(p.pos, p.color, 10, 145)
		game.play_sfx("shield" if p.kind == "crystal" else "enemy_down", p.pos)
		if not hostile:
			game.fx.kick(1.4)
		if game.state == "playing" and not game.practice_mode and not game.smoke_mode and is_instance_valid(game.loot) and game.rng.randf() < 0.20:
			game.loot.drops.append({"pos": p.pos, "type": "coin", "value": 1, "age": 0.0, "boss": false})
			game.loot.queue_redraw()
	queue_redraw()
	if is_instance_valid(_rubble_node):
		_rubble_node.queue_redraw()


func _reopen_navigation(freed_rect: Rect2) -> void:
	if not is_instance_valid(arena_node) or not is_instance_valid(game):
		return
	for spec: Array in [[arena_node.navigation, 16.0], [arena_node.boss_navigation, 46.0]]:
		var grid: AStarGrid2D = spec[0]
		var clearance: float = float(spec[1])
		if grid.region.size == Vector2i.ZERO:
			continue
		var check_area := freed_rect.grow(clearance + 34.0)
		var c0 := Vector2i(((check_area.position - grid.offset) / grid.cell_size).floor()).clamp(grid.region.position, grid.region.end - Vector2i.ONE)
		var c1 := Vector2i(((check_area.end - grid.offset) / grid.cell_size).ceil()).clamp(grid.region.position, grid.region.end - Vector2i.ONE)
		for cx in range(c0.x, c1.x + 1):
			for cy in range(c0.y, c1.y + 1):
				var cell := Vector2i(cx, cy)
				var point := grid.get_point_position(cell)
				var solid: bool = not game.arena.grow(-clearance).has_point(point) or arena_node.perimeter_blocked(point, clearance)
				if not solid:
					for obstacle: Rect2 in game.obstacles:
						if obstacle.grow(clearance + 8).has_point(point):
							solid = true
							break
				if not solid:
					var d_pad := clearance * 0.5 if clearance >= 46 else clearance + 4
					for d_obs: Rect2 in arena_node.decor_obstacles:
						if d_obs.grow(d_pad).has_point(point):
							solid = true
							break
				grid.set_point_solid(cell, solid)


func _draw() -> void:
	for p: Dictionary in props:
		var ratio: float = float(p.hp) / maxf(1.0, float(p.max_hp))
		if ratio >= 0.99 and float(p.hit_flash) <= 0.0:
			continue
		var shake := Vector2.ZERO
		if float(p.shake_t) > 0.0:
			shake = Vector2(sin(Time.get_ticks_msec() * 0.14 + float(p.pos.x)), cos(Time.get_ticks_msec() * 0.17)) * 2.0
		var at: Vector2 = p.pos + shake
		if ratio < 0.99:
			# Desenha rachaduras nitidas no sprite intacto já avariado
			draw_line(at + Vector2(-7, -8), at + Vector2(1, 0), Color("0d0e1a"), 2.0)
			draw_line(at + Vector2(1, 0), at + Vector2(-4, 7), Color("0d0e1a"), 2.0)
			if ratio < 0.55:
				draw_line(at + Vector2(1, 0), at + Vector2(8, -4), Color("0d0e1a"), 2.0)
				draw_line(at + Vector2(3, 2), at + Vector2(7, 9), Color("0d0e1a"), 2.0)
		if float(p.hit_flash) > 0.0:
			draw_rect(Rect2(at - Vector2(12, 12), Vector2(24, 24)), Color(1, 0.96, 0.88, 0.45))
