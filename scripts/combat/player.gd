extends Node2D

const I18n = preload("res://scripts/core/i18n.gd")
const Skins = preload("res://scripts/core/skin_catalog.gd")
const HIT_FLASH_SHADER := preload("res://scripts/combat/hit_flash.gdshader")
var player_flash_mat: ShaderMaterial
const Weapons = preload("res://scripts/combat/weapon_catalog.gd")
const WeaponAttacks = preload("res://scripts/combat/weapon_attacks.gd")
var available_weapons: Array[String] = ["original"]
var sidearm := "original"
var primary := ""
var weapon_levels: Dictionary = {}
var shot_number := 0
var spin := 0
var idle_fire := 1.0
var precision_ready := false
var swing_time := 0.0
var last_shot_damage := 1.0
var spread_damage_factor := 1.0
var passive_notice_cd := 0.0
var _echo_hint_shown := false

func passive_notice(text: String) -> void:
	if passive_notice_cd > 0: return
	passive_notice_cd = 1.5
	game.fx.floating(position + Vector2(-45, -35), I18n.t(text), Color("8bd7ca"))
var skin_id := "astronaut"
var facing_left := false
var last_move_dir := Vector2.DOWN
var echo_flip_h := false
var game: Node2D
var health := 5
@export_group("Balanceamento")
@export var max_health := 5
@export var speed := 210.0
@export var damage := 1.0
@export var interval := 0.18
@export_group("Visual")
@export var use_placeholder_graphics := false
@onready var ground_shadow: Sprite2D = $GroundShadow
@onready var visual: AnimatedSprite2D = $Visual
@onready var echo_visual: Sprite2D = $EchoVisual
@onready var weapon: Node2D = $Weapon
@onready var weapon_sprite: Sprite2D = $Weapon/Sprite
var muzzle: Node2D
var echo_muzzle: Node2D
@onready var echo_weapon: Node2D = $EchoWeapon
@onready var echo_weapon_sprite: Sprite2D = $EchoWeapon/Sprite
const WEAPON_EFFECT_TIME := 0.5
const MINIGUN_WINDUP := 0.28
const MINIGUN_FULL_SPEED := 1.45
const MINIGUN_SPINDOWN := 0.32
var minigun_spin_time := 0.0
var minigun_frame_position := 0.0
var evolution := preload("res://scripts/combat/echo_evolutions.gd").new()
var weapon_id := "original"
var shotgun_owned := false
var echo_weapon_id := "original"
var weapon_animation := 0.0
var echo_weapon_frame := 0
var echo_weapon_flash := false
var echo_aim := Vector2.RIGHT
var echo_frame := 0
var echo_animation: StringName = &"walk"
var spread := 0
var cooldown := 0.0
var immunity := 0.0
var dash_cd := 0.0
var dash_time := 0.0
@export var dash_recharge := 1.6
var dash_dir := Vector2.RIGHT
var aim := Vector2.RIGHT
var velocity := Vector2.ZERO
@export var dash_duration := .24
@export var dash_speed := 850.0
var history: Array[Dictionary] = []
var echo_frames: Array[Dictionary] = []
var echo_pos := Vector2.ZERO
var damage_direction := Vector2.ZERO
var damage_marker_left := 0.0
var last_damage := ""
var echo_clock := 0.0
var clock := 0.0
var rewind_ready := true
var overdrive_time := 0.0
var trail_cd := 0.0
var pickup_bonus := 0.0
var berserk_time := 0.0
var visual_squash := Vector2.ONE
var step_dust_cd := 0.0
var dash_ghosts: Array[Dictionary] = []

func _ready() -> void:
	if is_instance_valid(ground_shadow):
		ground_shadow.material = null
	health = max_health
	muzzle = preload("res://scripts/combat/weapon_muzzle.gd").new()
	weapon.add_child(muzzle)
	echo_muzzle = preload("res://scripts/combat/weapon_muzzle.gd").new()
	echo_weapon.add_child(echo_muzzle)
	update_animation()

func set_skin(key: String) -> void:
	skin_id = key if Skins.DATA.has(key) else "astronaut"
	visual.sprite_frames = Skins.DATA[skin_id].frames
	last_move_dir = Vector2.DOWN
	facing_left = false
	visual.play(&"idle")
	visual.flip_h = false
	update_animation()

func teleport_to(destination: Vector2) -> void:
	position = destination
	reset_physics_interpolation()


func clear_visual_trails() -> void:
	damage_marker_left = 0.0
	last_damage = ""
	minigun_spin_time = 0.0
	minigun_frame_position = 0.0
	dash_ghosts.clear()
	echo_frames.clear()
	history.clear()
	visual_squash = Vector2.ONE
	last_move_dir = Vector2.DOWN
	dash_time = 0.0
	swing_time = 0.0
	velocity = Vector2.ZERO
	if is_instance_valid(visual):
		visual.rotation = 0.0
	queue_redraw()

func _process(_delta: float) -> void:
	if is_instance_valid(game) and game.firing_allowed():
		weapon_animation = maxf(0, weapon_animation - _delta)
	if is_instance_valid(game) and game.state in ["playing", "cleared", "exit", "station"]:
		visual_squash = visual_squash.lerp(Vector2.ONE, 1.0 - exp(-14.0 * _delta))
		if visual_squash.distance_to(Vector2.ONE) < 0.01:
			visual_squash = Vector2.ONE
		var had_ghosts := not dash_ghosts.is_empty()
		for i in range(dash_ghosts.size() - 1, -1, -1):
			dash_ghosts[i].life -= _delta
			if dash_ghosts[i].life <= 0:
				dash_ghosts.remove_at(i)
		if had_ghosts:
			queue_redraw()
	update_animation(_delta)

func update_animation(delta: float = 0.0) -> void:
	if not is_instance_valid(visual) or not is_instance_valid(game):
		return
	var move_input: Vector2 = game.controls.movement()
	var moving: bool = move_input.length_squared() > 0.01 or dash_time > 0
	var direction: Vector2 = dash_dir if dash_time > 0 else move_input
	if direction.length_squared() < 0.01:
		direction = last_move_dir if game.state == "station" else (aim if aim.length_squared() >= 0.01 else last_move_dir)
	if absf(direction.x) >= 0.1:
		facing_left = direction.x < 0
	var has_back := visual.sprite_frames.has_animation(&"walk_back")
	var has_side := visual.sprite_frames.has_animation(&"walk_side")
	var side_faces_left := bool(Skins.DATA[skin_id].get("side_faces_left", false))
	var active: bool = game.state in ["playing", "cleared", "exit", "station"]
	var blink: bool = not game.preferences.access.reduce_flashes and game.state == "playing" and immunity > 0 and immunity <= 1.2 and int(clock * 16) % 2 == 0
	visual.visible = not use_placeholder_graphics and not blink
	if is_instance_valid(ground_shadow):
		ground_shadow.visible = not use_placeholder_graphics and not blink
		ground_shadow.rotation = 0.0
	weapon.visible = not use_placeholder_graphics and not blink and game.state != "station"
	weapon.rotation = aim.angle()
	weapon.position = orbit_offset(aim)-aim*(2 if weapon_animation > .4 else 0)
	weapon.z_index = -1 if aim.y < -absf(aim.x) else 2
	_update_weapon_art(weapon_sprite, muzzle, weapon_id, weapon_frame(), aim, weapon_animation > 0.4)
	if active and not game.smoke_mode and not game.mobile_optimized():
		if player_flash_mat == null:
			player_flash_mat = ShaderMaterial.new()
			player_flash_mat.shader = HIT_FLASH_SHADER
			visual.material = player_flash_mat
		var fl := 0.85 if immunity > 1.05 else (0.28 if dash_time > 0 else 0.0)
		player_flash_mat.set_shader_parameter("flash_amount", 0.0 if game.preferences.access.reduce_flashes else fl)
		player_flash_mat.set_shader_parameter("flash_color", Color(0.49, 0.95, 1.0, 1.0) if dash_time > 0 else Color(1.0, 0.96, 0.9, 1.0))
	elif is_instance_valid(player_flash_mat):
		player_flash_mat.set_shader_parameter("flash_amount", 0.0)
	if active:
		var animation: StringName = &"walk" if moving else &"idle"
		if has_side:
			if has_back and direction.y < -absf(direction.x):
				animation = &"walk_back" if moving else &"idle_back"
				visual.flip_h = false
			elif direction.y > absf(direction.x):
				animation = &"walk" if moving else &"idle"
				visual.flip_h = false
			else:
				animation = &"walk_side" if moving else &"idle_side"
				visual.flip_h = (not facing_left) if side_faces_left else facing_left
		else:
			visual.flip_h = bool(Skins.DATA[skin_id].get("mirror_walk", skin_id == "guanapo")) and facing_left
			if has_back and direction.y < -absf(direction.x):
				animation = &"walk_back" if moving else &"idle_back"
				visual.flip_h = false
		visual.speed_scale = 1.8 if dash_time > 0 else 1.0
		var base_scale: float = 1.5 if skin_id == "steampunk" else 2.0
		visual.scale = Vector2(base_scale * visual_squash.x, base_scale * visual_squash.y)
		visual.rotation = lerpf(visual.rotation, clampf(velocity.x / 280.0, -0.09, 0.09) if moving else 0.0, 1.0 - exp(-17.0 * delta))
		if visual.animation != animation:
			visual.play(animation)
		elif moving and not visual.is_playing():
			visual.play()
		if is_instance_valid(ground_shadow):
			var sh := {"offset": Vector2.ZERO, "alpha": 0.90, "scale_x": 1.0}
			var lighting: Variant = game.get_meta("active_lighting") if game.has_meta("active_lighting") else null
			if is_instance_valid(lighting) and lighting.visible and lighting.has_method("shadow_for"):
				sh = lighting.shadow_for(position)
			var target_pos: Vector2 = Vector2(0.0, 19.0) + sh.offset
			ground_shadow.position = target_pos if game.smoke_mode else ground_shadow.position.lerp(target_pos, 0.25)
			var sx := float(sh.scale_x)
			var sa := float(sh.alpha)
			if dash_time > 0:
				ground_shadow.scale = Vector2(2.1 * sx, 1.6)
				ground_shadow.modulate = Color(1, 1, 1, clampf(0.58 * sa, 0.0, 1.0))
			elif moving and visual.frame in [0, 2]:
				ground_shadow.scale = Vector2(1.9 * sx, 1.85)
				ground_shadow.modulate = Color(1, 1, 1, clampf(0.88 * sa, 0.0, 1.0))
			else:
				ground_shadow.scale = Vector2(2.0 * sx, 2.0)
				ground_shadow.modulate = Color(1, 1, 1, clampf(sa, 0.0, 1.0))
	else:
		visual.pause()
		if is_instance_valid(ground_shadow):
			ground_shadow.position = Vector2(0.0, 19.0)
			ground_shadow.scale = Vector2(2.0, 2.0)
			ground_shadow.modulate = Color(1, 1, 1, 0.90)
	echo_visual.visible = not use_placeholder_graphics and not echo_frames.is_empty()
	echo_visual.position = echo_pos - position + Vector2(0, -8)
	var echo_state: StringName = echo_animation if visual.sprite_frames.has_animation(echo_animation) else &"walk"
	echo_visual.texture = visual.sprite_frames.get_frame_texture(echo_state, clampi(echo_frame, 0, visual.sprite_frames.get_frame_count(echo_state)-1))
	echo_visual.flip_h = echo_flip_h
	echo_weapon.visible = echo_visual.visible
	echo_weapon.position = echo_pos-position+orbit_offset(echo_aim)
	echo_weapon.rotation = echo_aim.angle()
	echo_weapon.z_index = -1 if echo_aim.y < -absf(echo_aim.x) else 2
	_update_weapon_art(echo_weapon_sprite, echo_muzzle, echo_weapon_id, echo_weapon_frame, echo_aim, echo_weapon_flash)

func _update_weapon_art(sprite: Sprite2D, flash_sprite: Node2D, key: String, frame: int, direction: Vector2, flash: bool) -> void:
	var art: Dictionary = Weapons.ART.get(key, Weapons.ART.original)
	var mirror := -1.0 if direction.x < 0.0 else 1.0
	sprite.texture = Weapons.art_frame(key, frame)
	sprite.flip_v = mirror < 0.0
	sprite.rotation = art.rotation * mirror
	sprite.scale = Vector2.ONE * float(art.scale)
	if is_instance_valid(flash_sprite):
		flash_sprite.position = Vector2(art.muzzle.x, art.muzzle.y * mirror)
		flash_sprite.lit = flash and not game.preferences.access.reduce_flashes and Weapons.archetype(key) != "melee"

static func orbit_offset(direction: Vector2) -> Vector2:
	return Vector2(direction.x*34,direction.y*18+4)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(game) or game.state not in ["playing", "cleared", "exit", "station"]:
		return
	var combat_active: bool = game.state == "playing"
	var can_fire: bool = game.firing_allowed()
	if can_fire and game.combat_input_allowed("switch_weapon") and Input.is_action_just_pressed("switch_weapon"): switch_weapon()
	clock += delta
	if can_fire: cooldown -= delta
	if combat_active:
		immunity -= delta
		damage_marker_left = maxf(0.0, damage_marker_left - delta)
		swing_time = maxf(0,swing_time-delta)
		idle_fire += delta
		passive_notice_cd = maxf(0, passive_notice_cd - delta)
		if idle_fire > 0.5: spin = 0
	var dash_was_cooling := dash_cd > 0
	dash_cd -= delta
	if dash_was_cooling and dash_cd <= 0:
		game.play_sfx("dash_ready")
	dash_time -= delta
	if combat_active:
		overdrive_time = maxf(0, overdrive_time - delta)
		berserk_time = maxf(0, berserk_time - delta)
	if combat_active and game.combat_input_allowed("berserk") and Input.is_action_just_pressed("berserk"):
		game.activate_berserk()
	trail_cd -= delta
	var move: Vector2 = game.controls.movement()
	if dash_time > 0 and dash_dir.length_squared() > 0.01:
		last_move_dir = dash_dir.normalized()
	elif move.length_squared() > 0.01:
		last_move_dir = move.normalized()
	var keyboard_aim: Vector2 = game.controls.aiming()
	if keyboard_aim != Vector2.ZERO:
		aim = game.controls.assisted_aim(global_position, keyboard_aim)
	elif game.controls.last_device == "keyboard" and not game.controls.touch_enabled() and get_global_mouse_position().distance_to(position) > 4:
		aim = position.direction_to(get_global_mouse_position())
	if game.combat_input_allowed("dash") and Input.is_action_just_pressed("dash") and dash_cd <= 0:
		game.play_sfx("dash", position)
		if combat_active: game.contracts.record("dash")
		dash_dir = move if move != Vector2.ZERO else aim
		dash_time = dash_duration
		dash_cd = dash_recharge
		immunity = maxf(immunity, dash_duration + .08)
		precision_ready = true
		visual_squash = Vector2(1.24, 0.78)
		game.fx.sparks(position, Color("7ef2ff"), 6, 95, 2)
	var motion: Vector2 = move * speed
	if combat_active and Weapons.archetype(weapon_id) == "machinegun" and idle_fire < 0.18: motion *= 0.88
	if combat_active: motion *= game.frost_slowdown(position) * game.encounters.movement_multiplier(position)
	step_dust_cd = maxf(0, step_dust_cd - delta)
	if dash_time > 0:
		motion = dash_dir * dash_speed
		if trail_cd <= 0:
			game.fx.sparks(position - dash_dir * 12, Color("7ef2ff"), 4, 65, 0)
			if not use_placeholder_graphics and visual.sprite_frames != null:
				var tex: Texture2D = visual.sprite_frames.get_frame_texture(visual.animation, visual.frame)
				if tex != null and dash_ghosts.size() < 6:
					dash_ghosts.append({"pos": position + Vector2(0, -8), "tex": tex, "flip": visual.flip_h, "scale": visual.scale, "life": 0.22})
			trail_cd = 0.035
	elif move.length_squared() > 0.1 and step_dust_cd <= 0 and not game.mobile_optimized():
		game.fx.sparks(position + Vector2(0, 14), Color("9fd0f5"), 1, 30, 1)
		step_dust_cd = 0.22
	elif combat_active and game.planet().kind == game.Planets.NEPTUNE.kind:
		motion += game.neptune_wind()
	elif combat_active and game.planet().kind == game.Planets.JUPITER.kind:
		motion += Vector2(sin(clock * 0.7), cos(clock * 0.5)) * 36
	if combat_active and dash_time <= 0:
		motion += (game.encounters.player_force(position) + game.weather.player_force(position)).limit_length(170)
	velocity = motion
	game.move_actor(self, motion * delta, 13)
	if not can_fire:
		queue_redraw()
		return
	var shots: Array[Vector2] = []
	var attack_allowed: bool = game.combat_input_allowed("fire")
	var attack_held: bool = attack_allowed and (game.controls.wants_fire() or keyboard_aim != Vector2.ZERO)
	var berserk_firing := combat_active and berserk_time > 0 and attack_allowed
	if combat_active and attack_allowed and not attack_held and not berserk_firing and game.controls.auto_attack_enabled() and not (is_instance_valid(game.training) and game.training.waiting_for_approach()):
		var reach := minf(Weapons.reach(weapon_id), game.controls.AIM_ASSIST_RANGE)
		var target: Node2D = game.controls.auto_target(position, reach, delta)
		if is_instance_valid(target):
			aim = position.direction_to(target.position)
			if aim == Vector2.ZERO: aim = last_move_dir
			attack_held = true
	if weapon_id == "chainsaw" and not attack_held:
		weapon_animation = 0.0
	if weapon_id == "minigun":
		_update_minigun_spin(delta, attack_held and not berserk_firing)
	if berserk_firing and cooldown <= 0:
		cooldown = .1
		shots = fire_berserk()
	elif attack_held and cooldown <= 0 and (weapon_id != "minigun" or minigun_spin_time >= MINIGUN_WINDUP):
		cooldown = fire_interval() * (0.45 if combat_active and overdrive_time > 0 else 1.0)
		shots = fire(position, aim, false)
	if not combat_active:
		queue_redraw()
		return
	# Store every physics frame: exact fire events must survive into the echo.
	evolution.tick(self)
	history.append({"spin":minigun_spin_time, "t": clock, "pos": position, "health": health, "shots": shots, "damage": last_shot_damage, "shot_number":shot_number, "berserk":berserk_time > 0, "visual_frame": visual.frame, "visual_animation":visual.animation, "weapon_frame": weapon_frame(), "weapon_flash": weapon_animation > 0.4, "weapon_id": weapon_id, "flip_h": visual.flip_h, "aim": aim})
	while not history.is_empty() and clock - float(history[0].t) > 5.0:
		history.pop_front()
	if game.combat_input_allowed("rewind") and Input.is_action_just_pressed("rewind"):
		rewind()
	if not echo_frames.is_empty():
		echo_clock += delta
		while not echo_frames.is_empty() and float(echo_frames[0].t) <= echo_clock:
			var frame: Dictionary = echo_frames.pop_front()
			echo_pos = frame.pos
			echo_frame = int(frame.get("visual_frame", 0))
			echo_animation = StringName(frame.get("visual_animation","walk"))
			echo_weapon_frame = int(frame.get("weapon_frame", 0))
			echo_weapon_flash = bool(frame.get("weapon_flash", false))
			echo_weapon_id = str(frame.get("weapon_id", "original"))
			echo_flip_h = bool(frame.get("flip_h",false))
			echo_aim = frame.get("aim", aim)
			if echo_weapon_id == "minigun" and weapon_id == "minigun" and "rate" in game.chosen_upgrades:
				minigun_spin_time = maxf(minigun_spin_time, float(frame.get("spin",0)))
			for direction in frame.shots:
				if bool(frame.get("berserk",false)): game.shoot(echo_pos,direction,float(frame.damage),false,true)
				elif echo_weapon_id in ["laser", "chainsaw"]:
					WeaponAttacks.cast(game, echo_pos, direction, echo_weapon_id, float(frame.damage), int(frame.get("shot_number", 0)), true)
				elif Weapons.archetype(echo_weapon_id) == "melee": melee_attack(echo_pos,direction,true,float(frame.damage))
				else: spawn_weapon_shot(echo_pos,direction,float(frame.damage),true,echo_weapon_id,int(frame.get("shot_number",0)))
	queue_redraw()

func equip_weapon(key: String) -> bool:
	if not Weapons.DATA.has(key) or (key not in available_weapons and not (key == "shotgun" and shotgun_owned)): return false
	weapon_id = key
	minigun_spin_time = 0.0
	minigun_frame_position = 0.0
	weapon_animation = 0
	shot_number = 0
	spin = 0
	cooldown = maxf(cooldown, fire_interval())
	update_animation()
	return true

func _update_minigun_spin(delta: float, held: bool) -> void:
	var previous := minigun_spin_time
	if held:
		minigun_spin_time = minf(MINIGUN_FULL_SPEED, minigun_spin_time + delta)
	else:
		minigun_spin_time = move_toward(minigun_spin_time, 0.0, MINIGUN_FULL_SPEED * delta / MINIGUN_SPINDOWN)
	if minigun_spin_time <= 0.0:
		minigun_frame_position = 0.0
		return
	var frame_count: int = Weapons.ART.minigun.frames
	var frames_per_second := lerpf(7.0, 30.0, minigun_spin_time / MINIGUN_FULL_SPEED)
	minigun_frame_position = fposmod(minigun_frame_position + frames_per_second * delta, frame_count)
	if held and previous < MINIGUN_FULL_SPEED and minigun_spin_time >= MINIGUN_FULL_SPEED:
		passive_notice("VOLANTE MÁXIMO")


func _minigun_cadence_progress() -> float:
	return clampf(inverse_lerp(MINIGUN_WINDUP, MINIGUN_FULL_SPEED, minigun_spin_time), 0.0, 1.0)


func upgraded_interval() -> float:
	return maxf(0.07, interval * 0.8)

func fire_interval(with_upgrade := false) -> float:
	# Keep upgrades on the shared base rate, so changing weapons cannot erase them.
	var base: float = Weapons.DATA[weapon_id].interval
	var bonus := 0.0
	if weapon_id == "minigun":
		bonus = _minigun_cadence_progress() * 0.5
	elif weapon_id == "machinegun":
		bonus = minf(spin / 15.0, 1.0) * 0.5
	return (upgraded_interval() if with_upgrade else interval) * (base / 0.18) / (1.0 + bonus)

func switch_weapon() -> void:
	var target := primary if weapon_id == sidearm else sidearm
	if not target.is_empty(): equip_weapon(target)

func weapon_frame() -> int:
	if weapon_id == "minigun" and minigun_spin_time > 0.0:
		return int(minigun_frame_position)
	var frame_count: int = Weapons.ART[weapon_id].frames
	if frame_count == 1 or weapon_animation <= 0.0:
		return 0
	var duration := minf(0.36, fire_interval() * 0.9)
	var progress := (WEAPON_EFFECT_TIME - weapon_animation) / duration
	return clampi(int(progress * frame_count), 0, frame_count - 1) if progress < 1.0 else 0

func fire(origin: Vector2, direction: Vector2, is_echo: bool) -> Array[Vector2]:
	var behavior := Weapons.archetype(weapon_id)
	shot_number += 1
	spin = mini(15,spin+1)
	idle_fire = 0
	last_shot_damage = shot_damage()
	if not is_echo:
		if behavior == "original" and precision_ready: passive_notice("SANGUE-FRIO")
		elif behavior == "rifle" and shot_number % 4 == 0: passive_notice("PERFURAÇÃO")
		elif behavior == "smg" and shot_number % 8 == 0: passive_notice("SOBRESSALTO")
		elif weapon_id == "machinegun" and spin == 15: passive_notice("VOLANTE MÁXIMO")
	if not is_echo:
		var spin_ratio := minigun_spin_time / MINIGUN_FULL_SPEED if weapon_id == "minigun" else float(spin) / 15.0
		game.get_node("GameAudio").play_weapon_shot(behavior, origin, spin_ratio)
		weapon_animation = WEAPON_EFFECT_TIME
	if weapon_id == "chainsaw":
		WeaponAttacks.cast(game, origin, direction, weapon_id, last_shot_damage, shot_number)
		return [direction]
	if behavior == "melee":
		melee_attack(origin,direction,is_echo,shot_damage())
		return [direction]
	if behavior == "smg": direction = direction.rotated(0.07 if shot_number % 2 == 0 else -0.07)
	var directions: Array[Vector2] = [direction]
	var pellet_pairs: int = spread + (2 if behavior == "shotgun" else 0) + (1 if behavior == "smg" and shot_number % 8 == 0 else 0)
	for i in range(1, pellet_pairs + 1):
		directions.append(direction.rotated(i * 0.16))
		directions.append(direction.rotated(-i * 0.16))
	var fired: Array[Vector2] = []
	for vector in directions:
		if weapon_id == "laser":
			WeaponAttacks.cast(game, origin, vector, weapon_id, last_shot_damage, shot_number)
			fired.append(vector)
		elif spawn_weapon_shot(origin, vector, last_shot_damage, is_echo, weapon_id, shot_number) != null:
			fired.append(vector)
	if not is_echo and not fired.is_empty():
		if behavior == "shotgun":
			passive_notice("ABRE-ALAS")
			game.fx.kick(2.4)
		elif behavior == "rifle" and shot_number % 4 == 0:
			game.fx.kick(2.2)
	precision_ready = false
	return fired

func spawn_weapon_shot(origin: Vector2, direction: Vector2, amount: float, is_echo: bool, key: String, sequence: int) -> Node2D:
	var behavior := Weapons.archetype(key)
	var bullet: Node2D = game.shoot(origin,direction,amount,false,is_echo)
	if bullet == null: return null
	if behavior == "shotgun":
		bullet.life = 0.45
		bullet.knockback = 22.0
		if key == "shotgun" and is_echo and "spread" in game.chosen_upgrades:
			bullet.pull_origin = origin
	if key == "original" and "speed" in game.chosen_upgrades:
		bullet.return_shot = is_echo
		bullet.mark_shot = not is_echo and precision_ready
	if behavior == "rifle" and sequence % 4 == 0: bullet.pierces = 1
	return bullet

func melee_attack(origin: Vector2, direction: Vector2, is_echo: bool, amount: float) -> void:
	var hit := false
	for enemy in game.damage_targets():
		if not is_instance_valid(enemy) or enemy.is_queued_for_deletion(): continue
		var offset: Vector2 = enemy.position-origin
		if offset.length() <= 100+enemy.radius and (offset.length() < 20 or direction.dot(offset.normalized()) > 0.3):
			enemy.hurt(amount)
			hit = true
	var arena_node := game.get_node_or_null("Arena")
	if is_instance_valid(arena_node) and arena_node.has_method("damage_props_in_arc"):
		arena_node.damage_props_in_arc(origin, direction, 108.0, amount)
	if not is_echo:
		swing_time = 0.18
		if hit:
			dash_cd = maxf(0,dash_cd-0.25)
			passive_notice("CONTRAPESO")
			game.fx.kick(2.8)
			game.fx.trigger_hitstop(0.025)
	game.fx.sparks(origin+direction*65,Color("ebbd83"),6,80)

func shot_damage() -> float:
	var multiplier := 1.5 if overdrive_time > 0 else 1.0
	multiplier *= float(Weapons.DATA[weapon_id].damage) * (1.0+int(weapon_levels.get(weapon_id,0))*0.06)
	if Weapons.archetype(weapon_id) != "melee": multiplier *= spread_damage_factor
	if Weapons.archetype(weapon_id) == "original" and precision_ready: multiplier *= 1.6
	if Weapons.archetype(weapon_id) == "rifle" and shot_number > 0 and shot_number % 4 == 0: multiplier *= 1.6
	multiplier *= 1.25 if berserk_time > 0 else 1.0
	if game.practice_mode and not is_instance_valid(game.training):
		multiplier *= 1000.0
	return damage * multiplier

func fire_berserk() -> Array[Vector2]:
	# Berserk keeps its own damage independent of pellet/melee class multipliers.
	last_shot_damage = damage * 1.25 * (1.5 if overdrive_time > 0 else 1.0) * (1.0+int(weapon_levels.get(weapon_id,0))*0.06)
	if game.practice_mode and not is_instance_valid(game.training): last_shot_damage *= 1000
	var directions: Array[Vector2] = []
	for index in 18:
		var direction := Vector2.RIGHT.rotated(index * TAU / 18 + clock * .8)
		if game.shoot(position, direction, last_shot_damage, false) != null:
			directions.append(direction)
	game.get_node("GameAudio").play_weapon_shot("berserk", position)
	game.fx.sparks(position, Color("ffad70"), 5, 100)
	return directions

func rewind() -> void:
	if game.state != "playing" or not rewind_ready or history.size() < 60 or (game.run_mode == "endless" and game.echo_cd > 0):
		return
	evolution.used = true
	game.play_sfx("echo", position)
	var first: Dictionary = history[0]
	teleport_to(first.pos)
	game.configure_camera()
	health = maxi(health, int(first.health))
	echo_frames = history
	history = []
	echo_clock = float(first.t)
	echo_pos = first.pos
	echo_frame = int(first.get("visual_frame", 0))
	echo_animation = StringName(first.get("visual_animation","walk"))
	echo_weapon_frame = int(first.get("weapon_frame", 0))
	echo_weapon_flash = bool(first.get("weapon_flash", false))
	echo_weapon_id = str(first.get("weapon_id", "original"))
	echo_flip_h = bool(first.get("flip_h",false))
	echo_aim = first.get("aim", aim)
	game.time_left += clock - float(first.t)
	history.clear()
	rewind_ready = false
	if game.run_mode == "endless": game.echo_cd = game.ENDLESS_ECHO_COOLDOWN
	immunity = 1.2
	game.flash = 0.65
	game.message = "ECO ATIVO • seu passado luta com você"
	game.message_time = 3.0

func hurt(amount: int, cause: String = "", origin := Vector2.INF) -> void:
	if immunity > 0 or game.state != "playing" or (game.practice_mode and game.practice_invincible):
		return
	last_damage = I18n.tf("Último golpe • %s", [I18n.t(cause)]) if not cause.is_empty() else ""
	damage_direction = position.direction_to(origin) if origin.is_finite() else Vector2.ZERO
	damage_marker_left = 0.5
	game.contracts.record("hurt")
	health -= amount
	game.play_sfx("player_hurt")
	immunity = 0.85
	visual_squash = Vector2(1.22, 0.80)
	game.fx.trigger_hurt_flash(0.65)
	game.fx.explosion(position, Color("ff707d"), 28)
	if health > 0 and not _echo_hint_shown and (health <= 2 or (game.room == 0 and health < max_health)) and rewind_ready and history.size() >= 60 and (game.run_mode != "endless" or game.echo_cd <= 0) and not game.smoke_mode:
		_echo_hint_shown = true
		var hint_msg: String = "VIDA CRÍTICA • TOQUE EM ECO PARA VOLTAR 5s" if game.controls.touch_enabled() else "VIDA CRÍTICA • PRESSIONE [%s] PARA ATIVAR O ECO (-5s)" % game.controls.hint("rewind")
		if game.message_time <= 0.5:
			game.message = hint_msg
			game.message_time = 3.5
		game.fx.floating(position + Vector2(-46, -34), I18n.t("USE O ECO!"), Color("78fae6"))
	if health <= 0:
		game.handle_player_death()

func _draw() -> void:
	if not is_instance_valid(game) or not visible:
		return
	if game.state in ["playing", "cleared", "exit", "station"]:
		for ghost: Dictionary in dash_ghosts:
			var gtex: Texture2D = ghost.tex
			var gsize: Vector2 = gtex.get_size() * ghost.scale
			var rect := Rect2((ghost.pos - position) - gsize * 0.5, gsize)
			if ghost.flip:
				rect.size.x = -rect.size.x
				rect.position.x += gsize.x
			draw_texture_rect(gtex, rect, false, Color(0.45, 0.92, 1.0, clampf(ghost.life / 0.22, 0.0, 1.0) * 0.45))
	if swing_time > 0 and game.state == "playing":
		draw_arc(Vector2.ZERO,78,aim.angle()-1.1,aim.angle()+1.1,12,Color("ebbd83"),5)
	if game.state == "playing" and damage_marker_left > 0 and damage_direction != Vector2.ZERO:
		var tip := damage_direction * 52
		var base := damage_direction * 38
		var side := damage_direction.orthogonal() * 9
		var points := PackedVector2Array([base - side, tip, base + side, base - side])
		draw_colored_polygon(PackedVector2Array([base - side, tip, base + side]), Color("ff796b"))
		draw_polyline(points, Color("180f20"), 2.0)
	if game.state == "playing": evolution.draw(self)
	if not echo_frames.is_empty() and game.state == "playing":
		var center := echo_pos - position
		for index in 4:
			var start := index * PI * 0.5
			draw_arc(center, 25, start, start + 1.1, 8, Color("79ebff"), 3)
	if use_placeholder_graphics and not echo_frames.is_empty():
		draw_astro(echo_pos - position, Color("63dbd3"), true)
	if game.preferences.access.contrast:
		draw_arc(Vector2.ZERO, 25, 0, TAU, 32, Color("080b18"), 8)
		draw_arc(Vector2.ZERO, 25, 0, TAU, 32, Color("84fff2"), 4)
	if game.preferences.access.reduce_flashes and immunity > 0:
		draw_arc(Vector2.ZERO, 31, 0, TAU, 32, Color.WHITE, 2)
	if immunity > 1.5:
		draw_arc(Vector2.ZERO, 26, 0, TAU, 24, Color("78d6ff"), 3)
	if overdrive_time > 0:
		draw_arc(Vector2.ZERO, 22, clock * 5, clock * 5 + PI * 1.5, 16, Color("dda2ff"), 3)
	if berserk_time > 0:
		draw_arc(Vector2.ZERO, 32, -clock * 6, -clock * 6 + TAU * .85, 28, Color("ffad70"), 4)
	if not game.preferences.access.reduce_flashes and game.state == "playing" and immunity > 0 and immunity <= 1.2 and int(clock * 16) % 2 == 0:
		return
	if use_placeholder_graphics:
		draw_astro(Vector2.ZERO, Color("edf5f7"), false)
	if use_placeholder_graphics:
		draw_line(aim * 12, aim * 27, Color("ffe5a0"), 6)
	if dash_time > 0:
		draw_line(-dash_dir * 18, -dash_dir * 40, Color("69e5ff"), 7)
	if game.state == "playing" and not use_placeholder_graphics:
		_draw_weapon_passive_cue()

func _draw_weapon_passive_cue() -> void:
	match Weapons.archetype(weapon_id):
		"original":
			if precision_ready:
				draw_arc(Vector2.ZERO, 20.0, aim.angle() - 0.55, aim.angle() + 0.55, 8, Color("78fae6"), 2.5)
		"rifle":
			var prog := shot_number % 4
			var ready_all := prog == 3
			for i in 4:
				var col := Color("ffe577") if ready_all else (Color("a8bce2") if i < prog else Color(0.18, 0.22, 0.34, 0.75))
				draw_rect(Rect2(-12.5 + i * 7.0, 24.0, 4.0, 4.0), col)
		"smg":
			var ratio := float(shot_number % 8) / 7.0
			draw_rect(Rect2(-12.0, 24.0, 24.0, 3.0), Color(0.12, 0.14, 0.22, 0.8))
			if ratio > 0.0:
				var col := Color("ffe577") if shot_number % 8 == 7 else Color("dec08b")
				draw_rect(Rect2(-12.0, 24.0, 24.0 * ratio, 3.0), col)
		"machinegun":
			var ratio := minigun_spin_time / MINIGUN_FULL_SPEED if weapon_id == "minigun" else float(spin) / 15.0
			if ratio > 0.0:
				draw_rect(Rect2(-13.0, 24.0, 26.0, 3.0), Color(0.12, 0.14, 0.22, 0.8))
				var col := Color("ff88e8") if is_equal_approx(ratio, 1.0) else Color("bca5d4")
				draw_rect(Rect2(-13.0, 24.0, 26.0 * ratio, 3.0), col)

func draw_astro(at: Vector2, color: Color, ghost: bool) -> void:
	if ghost:
		color.a = 0.5
	draw_circle(at + Vector2(0, 10), 15, Color(0, 0, 0, 0.24))
	draw_rect(Rect2(at + Vector2(-14, -4), Vector2(7, 18)), Color("7c8ca6"))
	draw_rect(Rect2(at + Vector2(-9, 0), Vector2(18, 18)), color)
	draw_circle(at + Vector2(0, -6), 13, color)
	draw_style_box(game.visor_style, Rect2(at + Vector2(-9, -12), Vector2(19, 11)))
	draw_line(at + Vector2(-5, 16), at + Vector2(-5, 22), color, 6)
	draw_line(at + Vector2(5, 16), at + Vector2(5, 22), color, 6)
