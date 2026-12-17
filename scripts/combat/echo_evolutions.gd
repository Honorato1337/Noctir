extends RefCounted

const I18n = preload("res://scripts/core/i18n.gd")
const MODULES := {"original":"speed", "shotgun":"spread", "laser":"rate", "chainsaw":"damage", "minigun":"rate"}
const TITLES := {"original":"Tiro de retorno", "shotgun":"Pinça", "laser":"Fogo cruzado", "chainsaw":"Rastro de corte", "minigun":"Giro sincronizado"}
var blades: Array[Dictionary] = []
var pulse_ready := 0.0
var blade_ready := 0.0
var used := false

var signals := 0

func reset_room() -> void:
	blades.clear()
	pulse_ready = 0
	blade_ready = 0

static func hint(player: Node2D, key: String) -> String:
	for weapon in [player.weapon_id, player.primary, player.sidearm]:
		if MODULES.get(weapon) == key and key not in player.game.chosen_upgrades:
			return I18n.t(TITLES[weapon])
	return ""

func laser_hit(game: Node2D, target: Node2D, echo: bool, damage: float) -> void:
	if "rate" not in game.chosen_upgrades or target.get_parent() != game.enemies: return
	var now: float = game.player.clock
	target.set_meta("beam_echo" if echo else "beam_live", now)
	if now < pulse_ready or now - float(target.get_meta("beam_live" if echo else "beam_echo", -10.0)) > 0.4: return
	pulse_ready = now + 1.0
	game.fx.explosion(target.position, Color("77eeff"), 12)
	for other in game.enemies.get_children():
		if other != target and not other.is_queued_for_deletion() and other.position.distance_squared_to(target.position) < 8100 and target.has_clear_path(target.position,other.position):
			other.hurt(damage)

func leave_blade(game: Node2D, at: Vector2) -> void:
	if "damage" not in game.chosen_upgrades or game.player.clock < blade_ready: return
	blade_ready = game.player.clock + 0.18
	blades.append({"pos":at,"until":game.player.clock + 0.72, "hits":{}})

func tick(player: Node2D) -> void:
	while not blades.is_empty() and blades[0].until <= player.clock: blades.pop_front()
	if blades.is_empty(): return
	var enemies: Array = player.game.enemies.get_children()
	for blade in blades:
		for target in enemies:
			if target.is_queued_for_deletion(): continue
			var id: int = target.get_instance_id()
			if blade.hits.has(id) or target.position.distance_to(blade.pos) > target.radius + 22: continue
			if target.has_clear_path(blade.pos,target.position):
				blade.hits[id] = true
				target.hurt(player.damage * 0.45)

func draw(player: Node2D) -> void:
	for blade in blades:
		player.draw_arc(blade.pos-player.position, 21, player.clock*6, player.clock*6+5, 12, Color("74eada"), 3)
	if not player.game.preferences.access.echo_marker or not player.rewind_ready or player.history.size() < 60: return
	var center: Vector2 = player.history[0].pos - player.position
	if center.length_squared() < 1600: return
	for width in [6, 2]:
		var color := Color("09182d") if width == 6 else Color("78ffde")
		player.draw_arc(center, 14, 0, TAU, 16, color, width)
		player.draw_line(center+Vector2(-7,-2),center+Vector2(7,-2),color,width)
		player.draw_polyline(PackedVector2Array([center+Vector2(-18,24),center+Vector2(-12,14),center+Vector2(12,14),center+Vector2(18,24)]),color,width)
