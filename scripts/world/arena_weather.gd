extends Node2D

const Vfx = preload("res://scripts/combat/pixel_effects.gd")
const TORNADO_SAND := [
	preload("res://assets/effects/storms/tornado_sand_32x32_0.png"),
	preload("res://assets/effects/storms/tornado_sand_32x32_1.png"),
	preload("res://assets/effects/storms/tornado_sand_32x32_2.png"),
	preload("res://assets/effects/storms/tornado_sand_32x32_3.png"),
]
const TORNADO_JUPITER := [
	preload("res://assets/effects/storms/tornado_jupiter_32x32_0.png"),
	preload("res://assets/effects/storms/tornado_jupiter_32x32_1.png"),
	preload("res://assets/effects/storms/tornado_jupiter_32x32_2.png"),
	preload("res://assets/effects/storms/tornado_jupiter_32x32_3.png"),
]
const TORNADO_RIFT := [
	preload("res://assets/effects/storms/tornado_rift_32x32_0.png"),
	preload("res://assets/effects/storms/tornado_rift_32x32_1.png"),
	preload("res://assets/effects/storms/tornado_rift_32x32_2.png"),
	preload("res://assets/effects/storms/tornado_rift_32x32_3.png"),
]
const LIGHTNING_TEX: Texture2D = preload("res://assets/effects/storms/lightning_bolt_32x32.png")
const ICE_SHARD_TEX: Texture2D = preload("res://assets/effects/storms/ice_shard_storm_32x32.png")
const METEOR_TEX: Texture2D = preload("res://assets/effects/storms/meteor_storm_32x32.png")
const MAX_STRIKES := 48
const AMBIENT_PARTICLES := 180
var game: Node2D
var rng := RandomNumberGenerator.new()
const PLUTO_EVENTS := ["nitrogen","comets","rift","whiteout"]
var previous_event := ""
var event := ""
var active := false
var age := 0.0
var wait := 0.0
var warning := 2.0
var duration := 13.0
var pulse := 0.0
var sound_cd := 0.0
var vortices: Array[Dictionary] = []
var strikes: Array[Dictionary] = []
var motes: Array[Vector2] = []

func reset_room() -> void:
	previous_event = ""
	rng.seed = game.rng.randi()
	clear_active(rng.randf_range(8, 13))
	motes.clear()
	for i in (20 if game.mobile_optimized() else AMBIENT_PARTICLES):
		motes.append(Vector2(rng.randf_range(0, game.arena.size.x), rng.randf_range(0, game.arena.size.y)))

func clear_active(delay: float = 8.0) -> void:
	active = false
	event = ""
	age = 0
	wait = delay
	vortices.clear()
	strikes.clear()
	queue_redraw()

func random_point() -> Vector2:
	return Vector2(rng.randf_range(game.arena.position.x + 75, game.arena.end.x - 75), rng.randf_range(game.arena.position.y + 75, game.arena.end.y - 75))

func start_event(forced_event: String = "") -> void:
	clear_active()
	if game.run_mode == "endless":
		var choices: Array = PLUTO_EVENTS.filter(func(kind): return kind != previous_event)
		event = forced_event if forced_event in PLUTO_EVENTS else choices[rng.randi_range(0,choices.size()-1)]
		previous_event = event
	else:
		event = game.planet().weather
	active = true
	warning = 2.0
	duration = 22.0 if event == "chaos" else rng.randf_range(14, 18)
	pulse = warning
	sound_cd = 0
	var names := {"sand": "TEMPESTADE DE AREIA / evite o núcleo e use o dash!", "ice": "CHUVA DE GELO / saia das marcas azuis!", "jupiter": "TEMPESTADE DE JÚPITER / vórtice vermelho e raios!", "chaos": "CAOS TOTAL / areia, gelo, raios e meteoros!", "nitrogen":"ERUPÇÕES DE NITROGÊNIO / saia dos gêiseres marcados!", "comets":"CHUVA DE COMETAS / observe as áreas de impacto!", "rift":"FENDAS GRAVITACIONAIS / afaste-se dos núcleos!", "whiteout":"NEVASCA CÓSMICA / vento, gelo e pouco tempo para reagir!"}
	game.message = names[event]
	game.message_time = 3
	game.play_sfx("frost_warning" if event == "ice" else "boss_alert")
	if event in ["sand", "jupiter", "chaos", "rift"]:
		for i in (2 if event in ["chaos","rift"] else 1):
			var point := random_point()
			for attempt in 12:
				if point.distance_to(game.player.position) >= 300 and not game.blocked(point, 70): break
				point = random_point()
			vortices.append({"pos": point, "velocity": Vector2.RIGHT.rotated(rng.randf_range(0, TAU)) * (105 if event == "jupiter" else 90), "radius": 350.0 if event == "jupiter" else 300.0, "core": 94.0 if event == "jupiter" else 82.0})
	queue_redraw()

func add_strike(kind: String, at: Vector2) -> void:
	if strikes.size() >= (18 if game.mobile_optimized() else MAX_STRIKES): return
	var lead := 1.7 if kind == "nitrogen" else (1.4 if kind in ["comet","void"] else (1.35 if kind == "meteor" else 1.1))
	var radius := 100.0 if kind == "nitrogen" else (104.0 if kind == "meteor" else (96.0 if kind == "comet" else (72.0 if kind == "void" else (60.0 if kind == "lightning" else 44.0))))
	strikes.append({"kind": kind, "pos": at.clamp(game.arena.position + Vector2.ONE * 50, game.arena.end - Vector2.ONE * 50), "age": 0.0, "warning": lead, "duration": 3.0 if kind == "nitrogen" else 0.32, "radius": radius, "hit": false})

func player_slowdown(at: Vector2) -> float:
	if not active or age < warning or game.state != "playing": return 1.0
	for strike in strikes:
		if strike.kind == "nitrogen" and strike.age >= strike.warning and at.distance_to(strike.pos) < strike.radius:
			return 0.6
	return 0.85 if event == "whiteout" else 1.0


func player_force(at: Vector2) -> Vector2:
	if not active or age < warning: return Vector2.ZERO
	var result := Vector2(110,-40) if event == "whiteout" else Vector2.ZERO
	for vortex in vortices:
		var offset: Vector2 = vortex.pos - at
		var distance := offset.length()
		if distance > 1 and distance < vortex.radius:
			var toward := offset.normalized()
			result += toward * 150 * (1 - distance / vortex.radius * 0.4)
			if event == "jupiter": result += toward.rotated(PI / 2) * 100
	return result.limit_length(150)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(game) or game.state != "playing": return
	if not active:
		wait -= delta
		if wait <= 0: start_event()
		return
	age += delta
	sound_cd -= delta
	if age >= warning + duration:
		clear_active(rng.randf_range(7, 11) if game.planet_index == 3 or game.run_mode == "endless" else rng.randf_range(9, 15))
		return
	if age >= warning:
		var bounds: Rect2 = game.arena.grow(-80)
		for vortex in vortices:
			var next: Vector2 = vortex.pos + vortex.velocity * delta
			if next.x < bounds.position.x or next.x > bounds.end.x: vortex.velocity.x *= -1
			if next.y < bounds.position.y or next.y > bounds.end.y: vortex.velocity.y *= -1
			vortex.pos = (vortex.pos + vortex.velocity * delta).clamp(bounds.position, bounds.end)
			if game.player.position.distance_to(vortex.pos) < vortex.core:
				game.player.hurt(game.enemy_damage(), "Vórtice", vortex.pos)
				if game.state != "playing": return
		pulse -= delta
		if pulse <= 0:
			pulse = (1.15 if event == "jupiter" else 0.85) / (float(game.difficulty().waves)*1.2)
			if event in PLUTO_EVENTS:
				pulse = (2.4 if event == "nitrogen" else (1.5 if event == "comets" else 1.2)) / (float(game.difficulty().waves)*1.2)
				var kind: String = {"nitrogen":"nitrogen","comets":"comet","rift":"void","whiteout":"ice"}[event]
				var count := ceili((4 if event == "rift" else 7)*float(game.difficulty().waves))
				for i in count:
					add_strike(kind,game.player.position if i == 0 else random_point())
			if event in ["ice", "jupiter", "chaos"]:
				var kind := "lightning" if event == "jupiter" else "ice"
				var count := (12 if event == "chaos" else 8)
				count = maxi(3, ceili(count * float(game.difficulty().waves)))
				for i in count:
					if event == "chaos": kind = ["ice", "lightning", "meteor"][i % 3]
					add_strike(kind, game.player.position if i == 0 else random_point())
	for index in range(strikes.size() - 1, -1, -1):
		if index >= strikes.size(): continue
		var strike: Dictionary = strikes[index]
		strike.age += delta
		if strike.age >= strike.warning + strike.duration:
			strikes.remove_at(index)
			continue
		if strike.age < strike.warning: continue
		if not strike.hit:
			strike.hit = true
			game.fx.sparks(strike.pos, strike_color(strike.kind), 12, 110)
			if sound_cd <= 0:
				game.play_sfx("bomb" if strike.kind == "meteor" else "shield", strike.pos)
				sound_cd = 0.18
		if game.player.position.distance_to(strike.pos) < strike.radius:
			game.player.hurt(game.enemy_damage(), "Impacto orbital" if strike.kind in ["meteor", "comet"] else "Tempestade", strike.pos)
			if game.state != "playing": return
	queue_redraw()

func strike_color(kind: String) -> Color:
	if kind == "nitrogen": return Color("94f1d6")
	if kind == "comet": return Color("c3e9ff")
	if kind == "void": return Color("c9aaff")
	return Color("ffab70") if kind == "meteor" else (Color("f3c4ff") if kind == "lightning" else Color("91eaff"))

func _draw() -> void:
	if not active or not is_instance_valid(game) or game.state not in ["playing", "paused", "death"]: return
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var armed := age >= warning
	var sand := event in ["sand", "chaos"]
	var windy := event in ["sand", "jupiter", "chaos", "whiteout"]
	var bounds: Rect2 = game.fx.visible_bounds()
	var decoration_step := 1 if game.fx.quality > 0.7 else 2 if game.fx.quality > 0.4 else 3
	var wind_dir := Vector2(1.0, 0.24).normalized() if sand else (Vector2(1.0, -0.35).normalized() if event == "whiteout" else Vector2(0.45, 0.89).normalized())
	var streak_col := Color("f0b474", 0.34 if armed else 0.16) if sand else (Color("ef997e", 0.28 if armed else 0.14) if event == "jupiter" else Color("c8f0ff", 0.32 if armed else 0.16))
	for i in range(0, motes.size(), decoration_step):
		var speed_mul := 1.45 if armed else 0.85
		var drift := Vector2(age * (220 if sand else (175 if windy else 55)), age * (55 if sand else 310)) * speed_mul
		var at: Vector2 = game.arena.position + Vector2(fposmod(motes[i].x + drift.x, game.arena.size.x), fposmod(motes[i].y + drift.y, game.arena.size.y))
		if not bounds.has_point(at): continue
		if windy and i % 2 == 0:
			var streak_len := 26.0 + float(i % 4) * 10.0
			draw_line(at - wind_dir * streak_len, at, streak_col, 2.0)
		Vfx.draw_particle(self, at, Vector2.ONE * (14 if armed else 11), 1 if sand else 2, (i + int(age * 8)) % 4, Color(1, 1, 1, 0.65 if armed else 0.35))
	var tornado_frames: Array = TORNADO_RIFT if event == "rift" else (TORNADO_JUPITER if event in ["jupiter", "chaos"] else TORNADO_SAND)
	var frame_idx := int(age * 12.0) % 4
	var funnel_tex: Texture2D = tornado_frames[frame_idx]
	for vortex in vortices:
		var color := Color("b9c5ff") if event == "rift" else (Color("e9aa63") if event != "jupiter" else Color("ef997e"))
		var build_alpha := 1.0 if armed else clampf(0.32 + (age / maxf(0.1, warning)) * 0.55, 0.32, 0.88)
		# Sombra e anel de sucção violento no solo
		draw_circle(vortex.pos + Vector2(0, 10), vortex.core * 0.92, Color(0.05, 0.03, 0.08, 0.42 * build_alpha))
		draw_arc(vortex.pos, vortex.radius, 0, TAU, 48, Color(color, 0.28 * build_alpha), 2.5)
		draw_circle(vortex.pos, vortex.core, Color(color, 0.18 if armed else 0.06))
		draw_arc(vortex.pos, vortex.core, 0, TAU, 32, Color(color, 0.92 if armed else 0.55), 3.0)
		# 4 braços espirais de vento puxando para o núcleo do tornado
		var arm_count := 3 if game.mobile_optimized() else 4
		for arm in arm_count:
			var pts := PackedVector2Array()
			var base_ang := age * (6.2 if armed else 3.2) + float(arm) * (TAU / float(arm_count))
			for step in 7:
				var frac := float(step) / 6.0
				var r := lerpf(vortex.core * 0.35, vortex.radius * 0.72, frac)
				var a := base_ang - frac * 2.1
				pts.append(vortex.pos + Vector2.RIGHT.rotated(a) * r)
			draw_polyline(pts, Color(color, (0.48 if armed else 0.24)), 2.5)
		# Detritos orbitando a base do tornado
		for i in range(0, 14 if game.mobile_optimized() else 36, decoration_step):
			var angle: float = i * 2.39996 + age * (4.6 + (i % 3) * 0.9)
			var radius: float = vortex.core * (0.35 + float(i % 11) / 11.0 * 1.45)
			var at: Vector2 = vortex.pos + Vector2.RIGHT.rotated(angle) * radius
			Vfx.draw_particle(self, at, Vector2.ONE * 14, 2 if event == "rift" else 1, (i + int(age * 10)) % 4, Color(1, 1, 1, 0.85 if armed else 0.35))
		# Funil de tornado animado 32x32 em escala dramática
		var funnel_w: float = vortex.core * (2.65 if armed else 2.05)
		var funnel_h: float = funnel_w * 1.25
		var sway := sin(age * 11.0 + vortex.pos.x * 0.01) * (6.0 if armed else 2.5)
		var funnel_rect := Rect2(vortex.pos + Vector2(-funnel_w * 0.5 + sway, -funnel_h * 0.82), Vector2(funnel_w, funnel_h))
		draw_texture_rect(funnel_tex, funnel_rect, false, Color(1, 1, 1, build_alpha))
		# Arcos elétricos rasgando o tornado em Júpiter / Caos / Fenda
		if armed and event in ["jupiter", "chaos", "rift"] and int(age * 16.0) % 3 == 0:
			var bolt_col := Color("d6f6ff") if event != "rift" else Color("f2b8ff")
			var p0: Vector2 = vortex.pos + Vector2(-vortex.core * 0.55, -funnel_h * 0.55)
			var p1: Vector2 = vortex.pos + Vector2(sin(age * 29.0) * 28.0, -funnel_h * 0.30)
			var p2: Vector2 = vortex.pos + Vector2(vortex.core * 0.45, -10.0)
			draw_polyline(PackedVector2Array([p0, p1, p2]), bolt_col, 3.0)
	for strike in strikes:
		var color := strike_color(strike.kind)
		var impact: bool = strike.age >= strike.warning
		var at: Vector2 = strike.pos
		draw_circle(at, strike.radius, Color(color, 0.24 if impact else 0.06))
		draw_arc(at, strike.radius, 0, TAU, 24, color, 3.5 if impact else 2.0)
		if not impact:
			var prog := clampf(strike.age / strike.warning, 0.05, 1.0)
			draw_arc(at, strike.radius * prog, 0, TAU, 24, Color(color, 0.65), 2.0)
			draw_line(at - Vector2(8, 0), at + Vector2(8, 0), color, 2.0)
			draw_line(at - Vector2(0, 8), at + Vector2(0, 8), color, 2.0)
			var falling: Vector2 = at + Vector2(44, -180) * (1.0 - prog)
			if strike.kind in ["meteor", "comet"]:
				draw_texture_rect(METEOR_TEX, Rect2(falling - Vector2(34, 34), Vector2(68, 68)), false)
			elif strike.kind == "ice":
				draw_texture_rect(ICE_SHARD_TEX, Rect2(falling - Vector2(22, 22), Vector2(44, 44)), false)
			elif strike.kind != "lightning":
				Vfx.draw_particle(self, falling, Vector2(26, 30), 2, 0)
		elif strike.kind == "nitrogen":
			for i in 6:
				var height := fposmod(age*80+i*19,100)
				draw_rect(Rect2(at+Vector2((i%3-1)*18,-height),Vector2(6,12)),Color(color,0.7))
			draw_arc(at,strike.radius*0.75,0,TAU,24,Color(color,0.6),3)
		elif strike.kind == "lightning":
			draw_texture_rect(LIGHTNING_TEX, Rect2(at + Vector2(-46, -248), Vector2(92, 260)), false)
			draw_circle(at, strike.radius * 0.6, Color(1, 1, 1, 0.45))
		elif strike.kind in ["meteor", "comet"]:
			draw_circle(at, strike.radius * 0.75, Color("ffbe70", 0.35))
			for i in 8:
				var direction := Vector2.RIGHT.rotated(i * TAU / 8)
				draw_line(at + direction * 8, at + direction * strike.radius, color, 3)
		elif strike.kind == "ice":
			draw_texture_rect(ICE_SHARD_TEX, Rect2(at - Vector2(26, 36), Vector2(52, 52)), false)
			for i in 6:
				var direction := Vector2.RIGHT.rotated(i * TAU / 6)
				draw_line(at + direction * 8, at + direction * strike.radius * 0.85, color, 2.5)
		else:
			for i in 8:
				var direction := Vector2.RIGHT.rotated(i * TAU / 8)
				draw_line(at + direction * 8, at + direction * strike.radius, color, 3)
