extends Node2D

const I18n = preload("res://scripts/core/i18n.gd")
const Weapons = preload("res://scripts/combat/weapon_catalog.gd")
const BEACON_TEX := preload("res://assets/items/beacon_32x32.png")
const GATE := Rect2(960,1020,1280,48)
const NEST_POSITION := Vector2(1600,5200)
const EXIT := Vector2(1600,520)
const CACHE := Vector2(620,4600)
const REQUIRED = [
	NEST_POSITION,
	Vector2(1480,4550),
	Vector2(1720,3950),
	Vector2(1480,3300),
	Vector2(1720,2650),
	Vector2(1480,2000),
	Vector2(1600,1420),
]
const OPTIONAL = [
	Vector2(1300,5050),
	Vector2(1900,4850),
	Vector2(980,4600),
	Vector2(1300,4250),
	Vector2(1920,3850),
	Vector2(2180,3200),
	Vector2(1280,3100),
	Vector2(1900,2850),
	Vector2(1300,2350),
	Vector2(980,1850),
	Vector2(1920,1850),
	Vector2(1320,1550),
	Vector2(1880,1550),
]
const FORKS = [Vector2(1200,4600),Vector2(2000,3200),Vector2(1200,1850)]
const EXPERIMENTAL_ENEMY_LIMIT := 42
var game: Node2D
var radio: CanvasLayer
var targets: Node2D
var nests: Array[Node2D] = []
var required_destroyed := 0
var destroyed_nests := 0
var minerals := 0
var gate_open := false
var cache_collected := false
var warnings: Array[Dictionary] = []
var wave_clock := 12.0
var wave_number := 0
var boss_started := false
var final_boss: Node2D
var gate_visual: Node2D
var dungeons: Node2D
var radar: CanvasLayer
var director: RefCounted
var xp := 0
var level := 1
var xp_next := 10
var last_kills := 0
var last_nests := 0
var level_layer: CanvasLayer
var level_choices: Array[Dictionary] = []

func _ready() -> void:
	radio = preload("res://scripts/expedition/field_radio.gd").new()
	radio.game = game
	radio.expedition = self
	add_child(radio)
	targets = Node2D.new()
	targets.name = "FixedTargets"
	add_child(targets)
	gate_visual = marker("gate",GATE.position)
	for index in FORKS.size():
		var fork := marker("fork",FORKS[index])
		fork.direction = [Vector2(-1,0),Vector2(1,0),Vector2(-1,0)][index].normalized()
	marker("exit",EXIT)
	dungeons = preload("res://scripts/expedition/optional_dungeons.gd").new(); dungeons.game = game; dungeons.expedition = self; add_child(dungeons)
	radar = preload("res://scripts/expedition/expedition_radar.gd").new(); radar.game = game; radar.expedition = self; add_child(radar)
	director = preload("res://scripts/expedition/canyon_director.gd").new(); director.expedition = self

func _exit_tree() -> void:
	if is_instance_valid(level_layer):
		level_layer.queue_free()

func in_dungeon() -> bool: return is_instance_valid(dungeons) and dungeons.inside

func enemy_limit() -> int:
	return mini(game.mob_limit(),EXPERIMENTAL_ENEMY_LIMIT)

func marker(kind: String, at: Vector2) -> Node2D:
	var visual := preload("res://scripts/expedition/expedition_marker_art.gd").new()
	visual.kind = kind
	visual.position = at
	visual.font = game.font
	visual.show_behind_parent = true
	add_child(visual)
	return visual

func setup() -> void:
	game.pending = 0
	game.loot.coins = 40
	game.loot.launch_credit = 40
	last_kills = game.kills
	last_nests = destroyed_nests
	game.obstacles.append(GATE)
	rebuild_navigation()
	for point: Vector2 in REQUIRED: create_prop(point,"nest",true)
	for point: Vector2 in OPTIONAL: create_prop(point,"nest",false)
	var layout = game.get_node("Arena")
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var placed_ores: Array[Vector2] = []
	var ore_target: int = maxi(18, layout.ore_positions.size())
	var bounds: Rect2 = game.arena
	for _i in ore_target:
		for _attempt in 40:
			var point := Vector2(rng.randf_range(bounds.position.x + 96.0, bounds.end.x - 96.0), rng.randf_range(bounds.position.y + 160.0, bounds.end.y - 140.0))
			if game.blocked(point, 32) or not layout.colony.ore_clear(point) or point.distance_to(game.player.position) < 140.0:
				continue
			var clear := true
			for nest in nests:
				if nest.position.distance_to(point) < 96.0: clear = false; break
			if not clear: continue
			for prev: Vector2 in placed_ores:
				if prev.distance_to(point) < 130.0: clear = false; break
			if clear:
				placed_ores.append(point)
				create_prop(point, "ore", false)
				break
	game.message = "ESTRADA DE MARTE / SOBREVIVA E SIGA AO NORTE / [%s] RÁDIO" % game.controls.hint("radio")
	game.message_time = 5

func create_prop(point: Vector2, kind: String, required: bool) -> Node2D:
	var prop := Node2D.new()
	prop.set_script(preload("res://scripts/expedition/expedition_prop.gd"))
	prop.game = game
	prop.expedition = self
	prop.kind = kind
	prop.required = required
	prop.resource_key = preload("res://scripts/expedition/resource_catalog.gd").ore_for(game.planet().kind, randi())
	if game.blocked(point,32):
		var layout = game.get_node("Arena")
		point = layout.navigation.get_point_position(layout.nearest_open(point,layout.navigation))
	prop.position = point.snapped(Vector2(4,4))
	targets.add_child(prop)
	if kind == "nest": nests.append(prop)
	return prop

func rebuild_navigation() -> void:
	var layout = game.get_node("Arena")
	layout.build_navigation(game,layout.navigation,16)
	layout.build_navigation(game,layout.boss_navigation,46)

func respawn_allowed(point: Vector2) -> bool:
	if in_dungeon(): return not game.blocked(point,18)
	return gate_open or point.y > GATE.end.y+24

func objective() -> String:
	if in_dungeon(): return I18n.t("DUNGEON / VOLTE AO ELEVADOR PARA RETORNAR" if dungeons.cleared else "DUNGEON / EXPLORE E ELIMINE O GUARDIÃO")
	if boss_started:
		if is_instance_valid(final_boss) and not final_boss.is_queued_for_deletion():
			return I18n.t("DERROTE O BOSS FINAL")
		if local_enemies(EXIT, 700) > 0:
			return I18n.t("ELIMINE OS INIMIGOS PRÓXIMOS")
		return I18n.tf("[%s] CONCLUIR / MARCADOR FINAL", [game.controls.hint("interact")])
	if gate_open: return I18n.t("SIGA AO NORTE / CONFRONTO FINAL")
	return I18n.tf("NV %d (%d/%d XP) · NINHOS %d/7 · MINÉRIOS %s · [%s] RÁDIO", [level,xp,xp_next,required_destroyed,"∞" if game.progression.developer_mode else str(minerals),game.controls.hint("radio")])

func local_enemies(at: Vector2, radius: float) -> int:
	var count := 0
	for enemy in game.enemies.get_children():
		if not enemy.is_queued_for_deletion() and enemy.position.distance_to(at) < radius: count += 1
	return count

func queue_spawn(at: Vector2, owner: Node2D = null, miniboss: bool = false) -> bool:
	# Reserve space for the guardian and final boss under the shared hard cap.
	var limit: int = enemy_limit()-(1 if miniboss else 2)
	if warnings.size() >= 16 or game.enemies.get_child_count()+warnings.size() >= limit: return false
	var phase: float = game.rng.randf()*TAU
	for index in 16:
		var point := at+Vector2.from_angle(phase+index*TAU/16)*(110 if owner != null else 440)
		var occupied := false
		for warning in warnings:
			if warning.pos.distance_squared_to(point) < 48*48: occupied = true; break
		if occupied: continue
		if point.distance_to(game.player.position) > (220 if miniboss else 120) and not game.blocked(point,38 if miniboss else 22):
			warnings.append({"pos":point.snapped(Vector2(4,4)),"left":1.5 if miniboss else .9,"owner":owner,"miniboss":miniboss})
			return true
	return false

func _input(event: InputEvent) -> void:
	if game.state != "expedition_levelup" or not is_instance_valid(level_layer):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key_idx := -1
		if event.keycode == KEY_1: key_idx = 0
		elif event.keycode == KEY_2: key_idx = 1
		elif event.keycode == KEY_3: key_idx = 2
		if key_idx >= 0 and key_idx < level_choices.size():
			choose_level_upgrade(level_choices[key_idx].key)
			get_viewport().set_input_as_handled()

const UPGRADE_META := {
	"spread": {"color": Color("ff9166")},
	"rate": {"color": Color("78fae6"), "icon": "res://assets/items/overdrive_32x32.png"},
	"health": {"color": Color("ff707d"), "icon": "res://assets/items/medkit_32x32.png"},
	"speed": {"color": Color("78cef5"), "icon": "res://assets/items/shield_32x32.png"},
	"damage": {"color": Color("ffe577"), "icon": "res://assets/items/bomb_32x32.png"},
	"time": {"color": Color("c8a0f5"), "icon": "res://assets/items/turret_32x32.png"},
}

func _upgrade_stat_hint(key: String) -> String:
	if not is_instance_valid(game.player):
		return ""
	match key:
		"health": return I18n.tf("Vida atual: %d / %d", [game.player.health, game.player.max_health])
		"damage": return I18n.tf("Dano base: %.2fx", [game.player.damage])
		"speed": return I18n.tf("Velocidade: %d px/s", [int(game.player.speed)])
		"spread": return I18n.tf("Projéteis extras: +%d", [game.player.spread])
		"rate": return I18n.tf("Cadência: %.2f/s", [1.0 / maxf(0.02, game.player.fire_interval())])
		"time": return I18n.t("Bônus de arena + cura (+1)")
	return ""

func open_level_choices() -> void:
	var pool: Array[Dictionary] = []
	for item: Dictionary in game.Planets.UPGRADES:
		if game.upgrade_compatible(item.key):
			pool.append(item)
	if pool.is_empty():
		return
	for i in range(pool.size() - 1, 0, -1):
		var j: int = game.rng.randi_range(0, i)
		var tmp := pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	level_choices = pool.slice(0, mini(3, pool.size()))
	game.state = "expedition_levelup"
	game.play_sfx("item_pickup")
	level_layer = CanvasLayer.new()
	level_layer.layer = 9
	add_child(level_layer)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.03, 0.06, 0.80)
	shade.theme = preload("res://ui_theme.tres")
	shade.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	level_layer.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(780, 0)
	box.add_theme_constant_override("separation", 16)
	center.add_child(box)
	var title := Label.new()
	title.text = I18n.tf("NÍVEL %d ALCANÇADO — ESCOLHA UMA EVOLUÇÃO [1-3]", [level])
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("8cff9b"))
	box.add_child(title)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	for index in level_choices.size():
		var item: Dictionary = level_choices[index]
		var meta: Dictionary = UPGRADE_META.get(item.key, {"color": Color("8bd7ca"), "icon": "res://assets/items/overdrive_32x32.png"})
		var accent: Color = meta.color
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(240, 210)
		var style := StyleBoxFlat.new()
		style.bg_color = Color("101829")
		style.border_color = accent
		style.set_border_width_all(2)
		style.set_content_margin_all(12)
		card.add_theme_stylebox_override("panel", style)
		row.add_child(card)
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 8)
		card.add_child(col)
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 10)
		col.add_child(top)
		var icon := TextureRect.new()
		icon.texture = Weapons.icon("shotgun") if item.key == "spread" else load(str(meta.icon))
		icon.custom_minimum_size = Vector2(36, 36)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		top.add_child(icon)
		var heading := Label.new()
		heading.text = "[%d] %s" % [index + 1, I18n.t(item.name)]
		heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		heading.add_theme_font_size_override("font_size", 19)
		heading.add_theme_color_override("font_color", accent)
		top.add_child(heading)
		var desc := Label.new()
		desc.text = I18n.t(item.desc)
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		desc.add_theme_font_size_override("font_size", 16)
		col.add_child(desc)
		var stat := Label.new()
		stat.text = _upgrade_stat_hint(item.key)
		stat.add_theme_font_size_override("font_size", 14)
		stat.add_theme_color_override("font_color", Color("9daebe"))
		col.add_child(stat)
		var btn := Button.new()
		btn.name = "LevelChoice%d" % index
		btn.custom_minimum_size = Vector2(0, 40)
		btn.text = I18n.tf("ESCOLHER [%d]", [index + 1])
		btn.pressed.connect(choose_level_upgrade.bind(item.key))
		col.add_child(btn)
		if index == 0:
			btn.grab_focus()

func choose_level_upgrade(key: String) -> void:
	game.apply_upgrade(key)
	game.play_sfx("purchase")
	if is_instance_valid(level_layer):
		level_layer.queue_free()
		level_layer = null
	level_choices.clear()
	game.state = "playing"

func tick(delta: float) -> void:
	if game.kills > last_kills:
		xp += game.kills - last_kills
		last_kills = game.kills
	if destroyed_nests > last_nests:
		xp += (destroyed_nests - last_nests) * 5
		last_nests = destroyed_nests
	if not game.smoke_mode and not in_dungeon() and game.state == "playing" and level_layer == null and xp >= xp_next:
		xp -= xp_next
		level += 1
		xp_next = int(xp_next * 1.45) + 4
		open_level_choices()
		return
	dungeons.tick(delta)
	if in_dungeon(): return
	director.tick(delta)
	for index in range(warnings.size()-1,-1,-1):
		var warning: Dictionary = warnings[index]
		if warning.owner != null and (not is_instance_valid(warning.owner) or warning.owner.is_queued_for_deletion()):
			warnings.remove_at(index)
			continue
		warning.left -= delta
		if warning.left <= 0 and game.enemies.get_child_count() < enemy_limit():
			game.spawn_enemy(bool(warning.get("miniboss",false)),warning.pos)
			warnings.remove_at(index)
	for prop in nests:
		if not is_instance_valid(prop) or prop.is_queued_for_deletion(): continue
		if prop.position.distance_to(game.player.position) > 760: continue
		prop.spawn_clock -= delta
		if prop.spawn_clock <= 0 and queue_spawn(prop.position,prop):
			prop.spawn_clock = maxf(2.0,3.8-director.pressure*.25)
	wave_clock -= delta
	if wave_clock <= 0 and required_destroyed < REQUIRED.size():
		wave_number += 1
		for index in 5+director.pressure: queue_spawn(game.player.position)
		wave_clock = maxf(10,18-director.pressure*1.2)
		game.play_sfx("boss_alert")
		game.message = "HORDA %d / CONTINUE AVANÇANDO" % wave_number
		game.message_time = 2
	if game.pending > 0:
		if queue_spawn(game.player.position): game.pending -= 1
	if not cache_collected and game.player.position.distance_to(CACHE) < 45:
		cache_collected = true
		game.loot.coins += 20
		game.fx.floating(CACHE,"+20",Color("ffaa6e"))
	if required_destroyed >= REQUIRED.size() and not gate_open:
		gate_open = true
		gate_visual.hide()
		game.obstacles.erase(GATE)
		rebuild_navigation()
		game.message = "PASSAGEM DO BOSS ABERTA / SIGA AO NORTE"
		game.message_time = 4
	if gate_open and not boss_started and game.player.position.y < GATE.position.y:
		boss_started = true
		game.spawn_enemy(true,EXIT,true)
		final_boss = game.boss_ref
		game.play_sfx("boss_alert")
	if boss_started and (not is_instance_valid(final_boss) or final_boss.is_queued_for_deletion()) and local_enemies(EXIT,700) == 0 and game.player.position.distance_to(EXIT) < 100 and Input.is_action_just_pressed("interact"):
		game.finish(true,"Expedição experimental concluída. Retorne à estação.")
	queue_redraw()

func _draw() -> void:
	if in_dungeon(): draw_radio(); return
	var nearest: Node2D = null
	var distance := INF
	for prop in nests:
		if not is_instance_valid(prop) or prop.is_queued_for_deletion() or not prop.required: continue
		var gap: float = prop.position.distance_to(game.player.position)
		if gap < distance:
			distance = gap
			nearest = prop
	var destination: Vector2 = nearest.position if nearest != null else EXIT
	var direction: Vector2 = game.player.position.direction_to(destination)
	var tip: Vector2 = game.player.position+direction*75
	draw_line(tip-direction*20,tip,Color("78fae6"),4)
	draw_line(tip,tip-direction.rotated(.6)*14,Color("78fae6"),4)
	draw_line(tip,tip-direction.rotated(-.6)*14,Color("78fae6"),4)
	for warning in warnings: draw_arc(warning.pos,30,0,TAU,24,Color("ffaa6e"),3)
	draw_radio()

func draw_radio() -> void:
	if is_instance_valid(radio) and (radio.menu_open or not radio.delivery.is_empty()):
		var at: Vector2 = radio.anchor + Vector2(0, radio.emerge * 60)
		draw_circle(at + Vector2(0, 6), 18.0, Color(0.03, 0.04, 0.08, 0.5))
		draw_texture_rect(BEACON_TEX, Rect2(at - Vector2(24, 34), Vector2(48, 48)), false)
		draw_arc(at + Vector2(0, -34), 11.0, -PI * 0.85, -PI * 0.15, 10, Color("78fae6"), 2.0)
		draw_arc(at + Vector2(0, -34), 18.0, -PI * 0.82, -PI * 0.18, 12, Color(0.47, 0.98, 0.90, 0.55), 2.0)
