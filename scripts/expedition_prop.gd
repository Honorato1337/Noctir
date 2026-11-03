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

func _ready() -> void:
	add_to_group("expedition_static")
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false)
	if kind == "ore":
		radius = 18
		health = 8
		max_health = health
	queue_redraw()

func hurt(amount: float) -> void:
	if is_queued_for_deletion() or game.state != "playing": return
	health -= amount
	if kind == "ore":
		impact_time = .12
		set_process(true)
	game.fx.sparks(position,Color("ffaa6e"),5,70)
	if health <= 0:
		if kind == "nest":
			expedition.destroyed_nests += 1
			if required: expedition.required_destroyed += 1
			game.loot.coins += 12
			game.fx.floating(position,"NINHO DESTRUÍDO / +12 MOEDAS",Color("ffaa6e"))
		else:
			game.loot.drops.append({"pos":position,"type":"coin","value":3,"age":0.0,"boss":false,"mineral":3})
		queue_free()
	queue_redraw()

func _process(delta: float) -> void:
	impact_time = maxf(0,impact_time-delta)
	queue_redraw()
	if impact_time <= 0: set_process(false)

func _draw() -> void:
	if kind == "ore":
		# Tall faceted crystal clusters read differently from rounded cover and
		# flat decorative rubble. Damage changes the cracks, never its hit radius.
		draw_rect(Rect2(-20,10,40,8),Color("12173d"))
		var contour := PackedVector2Array([Vector2(-20,10),Vector2(-20,-2),Vector2(-16,-2),Vector2(-16,-10),Vector2(-8,-6),Vector2(-8,-18),Vector2(-4,-18),Vector2(-4,-26),Vector2(4,-26),Vector2(4,-18),Vector2(8,-18),Vector2(8,-6),Vector2(16,-12),Vector2(20,-6),Vector2(20,10),Vector2(12,16),Vector2(-12,16)])
		draw_colored_polygon(contour,Color("12173d"))
		var face := Color("c1d9f2") if impact_time > 0 else Color("6b74b2")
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
		draw_rect(Rect2(-36,-28,72,56),Color("12173d"))
		draw_rect(Rect2(-30,-24,60,48),Color("721c2f"))
		for at in [Vector2(-22,-14),Vector2(10,-18),Vector2(-6,6)]: draw_rect(Rect2(at,Vector2(18,14)),Color("ff695a"))
		draw_rect(Rect2(-34,-38,68,5),Color("12173d"))
		draw_rect(Rect2(-34,-38,68*maxf(0,health/max_health),5),Color("78fae6") if required else Color("ffaa6e"))
	if kind == "ore" and health < max_health: draw_rect(Rect2(-18,-30,36*maxf(0,health/max_health),4),Color("78fae6"))
