extends Node2D

const ORES_TEX := preload("res://assets/environment/expedition/ores_32x32.png")
const NESTS_TEX := preload("res://assets/environment/expedition/nests_64x64.png")
const ORE_VARIANT := {"ferrite": 0, "cryolite": 0, "frostcarbon": 0, "quartz": 1, "azurite": 1, "glacialite": 1, "hematite": 2, "olivine": 2, "fulgurite": 2, "magnetite": 2, "nexite": 3, "prism": 3}

var game: Node2D
var expedition: Node2D
var kind := "nest"
var required := false
var radius := 30.0
var shield := 0.0
var boss := false
var health := 45.0
var max_health := 45.0
var spawn_budget := 6
var spawn_clock := 1.0
var impact_time := 0.0
var resource_key := "ferrite"
var dungeon_ore := false
var clock := 0.0
var redraw_clock := 0.0

func _ready() -> void:
	add_to_group("expedition_static")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(kind == "nest")
	if kind == "ore":
		radius = 18
		health = 8
		max_health = health
	queue_redraw()

func hurt_from_projectile(amount: float) -> void:
	if kind == "ore":
		amount += game.progression.mining_bonus(game.progression.levels.mining)
	hurt(amount)

func hurt(amount: float) -> void:
	if is_queued_for_deletion() or not game.firing_allowed(): return
	if kind != "ore" and game.state != "playing": return
	health -= amount
	if kind == "ore":
		impact_time = .12
		set_process(true)
	game.fx.sparks(position,Color("ffaa6e"),5,70)
	if health <= 0:
		if kind == "nest":
			if expedition.director != null: expedition.director.last_nest_time = game.elapsed
			expedition.destroyed_nests += 1
			if required: expedition.required_destroyed += 1
			game.loot.coins += 12
			game.fx.floating(position,"NINHO DESTRUÍDO / +12 MOEDAS",Color("ffaa6e"))
			game.fx.explosion(position, Color("ffaa6e"), 36)
			game.fx.trigger_hitstop(0.035)
		else:
			var planet: int = 4 if game.run_mode == "endless" else game.planet_index
			var quantity := preload("res://scripts/expedition/resource_catalog.gd").yield_for(planet,game.run_difficulty,dungeon_ore)
			quantity += int(game.progression.crafted.get("map_scanner",0))
			game.loot.drops.append({"pos":position,"type":"material","key":resource_key,"value":quantity,"mineral":quantity,"age":0.0})
		queue_free()
	queue_redraw()

func _process(delta: float) -> void:
	clock += delta
	impact_time = maxf(0,impact_time-delta)
	redraw_clock += delta
	if redraw_clock >= .125:
		redraw_clock = 0
		if game.player.position.distance_squared_to(position) < 1000*1000: queue_redraw()
	if kind == "ore" and impact_time <= 0: set_process(false); queue_redraw()

func _draw() -> void:
	if kind == "ore":
		var col: int = int(ORE_VARIANT.get(resource_key, 0))
		var row: int = 1 if health < max_health * 0.7 else 0
		var tint := Color(1.65, 1.65, 1.65, 1.0) if impact_time > 0 else Color.WHITE
		draw_texture_rect_region(ORES_TEX, Rect2(-22, -26, 44, 44), Rect2(col * 32, row * 32, 32, 32), tint)
	else:
		var col := 0 if required else 1
		var frame := 1 if sin(clock * 4.0 + position.x) > 0.1 else 0
		draw_texture_rect_region(NESTS_TEX, Rect2(-44, -44, 88, 88), Rect2(col * 64, frame * 64, 64, 64))
		draw_rect(Rect2(-34, -44, 68, 5), Color("12173d"))
		draw_rect(Rect2(-34, -44, 68 * maxf(0, health / max_health), 5), Color("78fae6") if required else Color("ffaa6e"))
	if kind == "ore" and health < max_health: draw_rect(Rect2(-18, -32, 36 * maxf(0, health / max_health), 4), Color("78fae6"))
