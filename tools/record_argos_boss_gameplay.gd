extends SceneTree

const FPS := 30
const LENGTH := 30.0
const I18n = preload("res://scripts/core/i18n.gd")


class CaptureAudio:
	extends Node
	var music: AudioStreamPlayer

	func _process(_delta: float) -> void:
		if is_instance_valid(music):
			music.volume_db = -14.0


var game: Node2D
var cursor: TextureRect
var route := PackedVector2Array()
var max_phase := 1
var shield_broken := false
var boss_defeated := false
var saved_shots := 0


func _initialize() -> void:
	call_deferred("run")


func _save_check(tag: String) -> void:
	RenderingServer.force_draw(false)
	var img := root.get_texture().get_image()
	if img != null and not img.is_empty():
		img.save_png(ProjectSettings.globalize_path("res://tmp/%s.png" % tag))
		saved_shots += 1


func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tmp"))
	root.size = Vector2i(1152, 720)
	I18n.set_language("pt")
	game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	I18n.set_language("pt")
	game.preferences.save_path = "res://tmp/argos_video_settings.cfg"
	game.preferences.language = "pt"
	game.preferences.language_chosen = true
	game.preferences.tutorial_offer_seen = true
	game.preferences.tutorial_completed = true
	game.preferences.touch_mode = 2
	game.progression = load("res://scripts/core/progression.gd").new()
	game.progression.save_path = "res://tmp/argos_video_prog.cfg"
	for upgrade in game.Progression.UPGRADES:
		game.progression.levels[upgrade.key] = game.progression.max_level(upgrade.key)
	game.progression.abilities.pickup = 5
	game.progression.abilities.berserk = 1
	for wk: String in ["original", "shotgun", "laser", "minigun"]:
		if wk not in game.progression.owned_weapons:
			game.progression.owned_weapons.append(wk)
		game.progression.weapon_levels[wk] = 3
	game.progression.sidearm = "original"
	game.progression.primary = "laser"
	game.progression.selected_weapon = "laser"

	game.start_run(false, 12, "normal")
	game.smoke_mode = false
	for key: String in ["spread", "spread", "rate", "rate", "damage", "damage", "damage", "health", "health", "speed"]:
		game.apply_upgrade(key)

	game.player.position = game.arena.get_center() + Vector2(-180, 40)
	game.player.cooldown = 0.0
	game.player.immunity = 0.0
	game.loot.slots.assign(["overdrive", "bomb"])
	game.loot.coins = 250
	game.deployables.inventory = "turret"
	game.pending = 0
	game.time_left = 180.0

	game.begin_boss()
	game.boss_summon_budget = 2
	game.boss_ref.position = game.arena.get_center() + Vector2(220, -40)
	# Tune boss HP/shield so the real-time 36s fight visibly traverses Phase 1 -> Shield Break -> Phase 2 -> Phase 3 -> Kill.
	game.boss_ref.health = 1120.0
	game.boss_ref.max_health = 1120.0
	game.boss_ref.shield = 440.0
	game.boss_ref.max_shield = 440.0
	game.boss_ref.update_visual()
	game.configure_camera()
	game.controls.last_device = "keyboard"

	# Native OS cursors do not appear in movie frames; draw Mira.png on top cleanly.
	var layer := CanvasLayer.new()
	layer.layer = 30
	game.add_child(layer)
	cursor = TextureRect.new()
	cursor.texture = load("res://assets/ui/Mira.png")
	cursor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cursor.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cursor.size = Vector2(32, 32)
	cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var invert := ShaderMaterial.new()
	invert.shader = load("res://scripts/ui/cursor_invert.gdshader")
	cursor.material = invert
	layer.add_child(cursor)
	for child in game.get_children():
		if child.get_script() == load("res://scripts/core/game_cursor.gd"):
			child.set_process(false)
			if is_instance_valid(child.pointer):
				child.pointer.hide()

	var capture_audio := CaptureAudio.new()
	capture_audio.music = game.get_node("PlanetMusic")
	capture_audio.process_priority = 100
	game.add_child(capture_audio)
	game.get_node("GameAudio").enabled = true
	game.get_node("PlanetMusic").volume_db = -14.0
	game.preferences.muted = false
	game.preferences.volume = 85
	game.preferences.music_volume = 85
	game.preferences.sfx_volume = 80
	game.preferences.apply_audio()
	AudioServer.set_bus_mute(0, false)

	var used_echo := false
	var swapped_shotgun := false
	var swapped_minigun := false
	var used_overdrive := false
	var used_bomb := false
	var used_berserk := false
	var clear_timer := 0.0

	for frame in int(LENGTH * FPS):
		var t := float(frame) / FPS
		if game.state == "paused":
			game.state = game.paused_from if not game.paused_from.is_empty() else "playing"
			game.close_panel()
		game.get_node("Camera2D").position = game.player.position
		if game.state == "death":
			game.continue_after_death()
		elif game.state == "playing":
			if is_instance_valid(game.boss_ref) and not game.boss_ref.is_queued_for_deletion():
				max_phase = maxi(max_phase, int(game.boss_ref.super_phase))
				if game.boss_ref.shield <= 0.5:
					shield_broken = true
			elif game.boss_spawned:
				boss_defeated = true

			var pos: Vector2 = game.player.position
			var boss_valid: bool = is_instance_valid(game.boss_ref) and not game.boss_ref.is_queued_for_deletion()
			var orbit_center: Vector2 = game.boss_ref.position if boss_valid else game.arena.get_center()
			var desired_radius := 230.0 if game.player.weapon_id == "shotgun" else 310.0
			var raw_dest: Vector2 = orbit_center + Vector2(cos(t * 0.85) * desired_radius, sin(t * 0.85) * desired_radius * 0.72)
			var destination := raw_dest.clamp(game.arena.position + Vector2(72, 72), game.arena.end - Vector2(72, 72))
			if frame % 8 == 0:
				route = game.get_node("Arena").route(pos, destination, 14)
			while not route.is_empty() and pos.distance_to(route[0]) < 26:
				route.remove_at(0)
			var move: Vector2 = pos.direction_to(route[0]) if not route.is_empty() else pos.direction_to(destination)
			var danger := Vector2.ZERO
			for bullet in game.bullets.get_children():
				if bullet.hostile:
					var offset: Vector2 = pos - bullet.position
					if offset.length_squared() < 92 * 92:
						danger += offset.normalized() * 0.35
			game.controls.touch_move = (move + danger.limit_length(0.75)).normalized()

			# Keep aim focused on Argos unless a minion is dangerously close.
			var target: Node2D = game.boss_ref if boss_valid else null
			var nearest_close := 135.0 * 135.0
			for enemy in game.enemies.get_children():
				if enemy.is_queued_for_deletion() or enemy == game.boss_ref:
					continue
				var d2: float = pos.distance_squared_to(enemy.position)
				if d2 < nearest_close or target == null:
					nearest_close = d2
					target = enemy
			var aim: Vector2 = pos.direction_to(target.position) if is_instance_valid(target) else Vector2.RIGHT
			game.controls.touch_aim = aim
			var pointer: Vector2 = game.get_viewport().get_canvas_transform() * (pos + aim * 220.0)
			pointer = pointer.clamp(Vector2(24, 110), Vector2(1128, 675))
			cursor.position = pointer - Vector2(16, 16)
			Input.warp_mouse(pointer)

			Input.action_release("dash")
			if frame % 48 == 12 and game.player.dash_cd <= 0.0:
				Input.action_press("dash")

			if frame == int(2.5 * FPS):
				game.deployables.place()
			if not used_echo and t >= 12.0:
				used_echo = true
				game.player.rewind()
			if not swapped_shotgun and t >= 13.5:
				swapped_shotgun = true
				game.player.equip_weapon("shotgun")
			if not used_overdrive and t >= 17.5:
				used_overdrive = true
				game.loot.use_slot(0)
			if not swapped_minigun and t >= 19.0:
				swapped_minigun = true
				game.player.equip_weapon("minigun")
			if not used_bomb and t >= 22.0:
				used_bomb = true
				game.loot.use_slot(1)
			if not used_berserk and ((boss_valid and game.boss_ref.super_phase >= 3) or t >= 24.5):
				used_berserk = true
				game.activate_berserk()
				game.player.equip_weapon("laser")
		elif game.state == "cleared":
			boss_defeated = true
			clear_timer += 1.0 / FPS
			game.controls.touch_aim = Vector2.ZERO
			if clear_timer < 1.8:
				game.controls.touch_move = game.player.position.direction_to(game.portal)
			else:
				game.controls.touch_move = game.player.position.direction_to(game.portal)
				if game.player.position.distance_to(game.portal) < game.EXTRACTION_RANGE:
					game.board_after_clear()
					if game.state == "shop":
						game.leave_shop()
		else:
			game.controls.touch_move = Vector2.ZERO
			game.controls.touch_aim = Vector2.ZERO

		await process_frame

		if frame == 6 * FPS:
			_save_check("argos_vid_1")
		elif frame == 14 * FPS:
			_save_check("argos_vid_2")
		elif frame == 16 * FPS:
			_save_check("argos_vid_3")
		elif frame == int(LENGTH * FPS) - 5:
			_save_check("argos_vid_4")

		if frame % (3 * FPS) == 0:
			var bhp: float = float(game.boss_ref.health) if is_instance_valid(game.boss_ref) and not game.boss_ref.is_queued_for_deletion() else 0.0
			var bsh: float = float(game.boss_ref.shield) if is_instance_valid(game.boss_ref) and not game.boss_ref.is_queued_for_deletion() else 0.0
			print("VID t=%02ds state=%s hp=%.1f shield=%.1f phase=%d mobs=%d" % [int(t), game.state, bhp, bsh, max_phase, game.enemies.get_child_count()])

	Input.action_release("dash")
	if not is_instance_valid(game.boss_ref) or game.boss_ref.is_queued_for_deletion() or game.state in ["cleared", "shop", "exit", "travel", "victory"]:
		boss_defeated = true
	print("ARGOS VIDEO SUMMARY ", JSON.stringify({
		"seconds": LENGTH,
		"boss_defeated": boss_defeated,
		"shield_broken": shield_broken,
		"max_phase": max_phase,
		"final_state": game.state,
		"kills": game.kills,
		"saved_shots": saved_shots
	}))
	quit()
