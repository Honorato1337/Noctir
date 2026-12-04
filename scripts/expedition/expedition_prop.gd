extends Node2D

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
		# Tall faceted crystal clusters read differently from rounded cover and
		# flat decorative rubble. Damage changes the cracks, never its hit radius.
		draw_rect(Rect2(-20,10,40,8),Color("12173d"))
		var contour := PackedVector2Array([Vector2(-20,10),Vector2(-20,-2),Vector2(-16,-2),Vector2(-16,-10),Vector2(-8,-6),Vector2(-8,-18),Vector2(-4,-18),Vector2(-4,-26),Vector2(4,-26),Vector2(4,-18),Vector2(8,-18),Vector2(8,-6),Vector2(16,-12),Vector2(20,-6),Vector2(20,10),Vector2(12,16),Vector2(-12,16)])
		draw_colored_polygon(contour,Color("12173d"))
		var face: Color = Color("c1d9f2") if impact_time > 0 else preload("res://scripts/expedition/resource_catalog.gd").COLORS.get(resource_key,Color("6b74b2"))
		draw_colored_polygon(PackedVector2Array([Vector2(-4,-22),Vector2(2,-22),Vector2(6,-14),Vector2(6,12),Vector2(-4,12)]),face)
		draw_colored_polygon(PackedVector2Array([Vector2(-16,-6),Vector2(-8,-2),Vector2(-8,12),Vector2(-16,8)]),face)
		draw_colored_polygon(PackedVector2Array([Vector2(10,-2),Vector2(16,-8),Vector2(16,8),Vector2(10,12)]),Color("909edd"))
		draw_rect(Rect2(-4,-18,4,24),Color("78fae6"))
		draw_rect(Rect2(-16,-2,4,8),Color("c1d9f2"))
		draw_rect(Rect2(12,-2,4,6),Color("c1d9f2"))
		if health < max_health*.7:
			draw_line(Vector2(-4,-4),Vector2(4,0),Color("12173d"),2)
			draw_line(Vector2(4,0),Vector2(0,6),Color("12173d"),2)
	else:
		var pulse := 2 if sin(clock*3+position.x) > .4 else 0
		for root in [Vector2(-46,18),Vector2(28,20),Vector2(-34,-24),Vector2(26,-22)]:
			draw_line(root,root*.35,Color("12173d"),12)
			draw_line(root,root*.35,Color("721c2f"),4)
		draw_colored_polygon(PackedVector2Array([Vector2(-38,16),Vector2(-34,-8),Vector2(-24,-8),Vector2(-24,-24),Vector2(-8,-30),Vector2(4,-26),Vector2(22,-30),Vector2(34,-14),Vector2(34,12),Vector2(24,28),Vector2(-18,30)]),Color("12173d"))
		draw_rect(Rect2(-28,-16,56,36),Color("721c2f"))
		for at in [Vector2(-26,-14),Vector2(-2,-22),Vector2(16,-8),Vector2(-12,4),Vector2(8,8)]:
			var origin: Vector2 = at-Vector2(0,pulse)
			draw_colored_polygon(PackedVector2Array([origin+Vector2(4,0),origin+Vector2(12,0),origin+Vector2(16,4),origin+Vector2(16,16+pulse),origin+Vector2(12,20+pulse),origin+Vector2(4,20+pulse),origin+Vector2(0,16+pulse),origin+Vector2(0,4)]),Color("b23c40"))
			draw_rect(Rect2(origin+Vector2(4,4),Vector2(8,12+pulse)),Color("ff695a"))
			draw_rect(Rect2(origin+Vector2(4,4),Vector2(4,6)),Color("ffaa6e"))
		# Reclaimed human container metal is visible under the egg mass.
		draw_rect(Rect2(-34,20,68,8),Color("6b74b2"))
		for x in [-28,18]: draw_rect(Rect2(x,22,8,2),Color("c1d9f2"))
		draw_rect(Rect2(-34,-38,68,5),Color("12173d"))
		draw_rect(Rect2(-34,-38,68*maxf(0,health/max_health),5),Color("78fae6") if required else Color("ffaa6e"))
	if kind == "ore" and health < max_health: draw_rect(Rect2(-18,-30,36*maxf(0,health/max_health),4),Color("78fae6"))
