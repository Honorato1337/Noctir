extends "res://scripts/combat/enemy.gd"

var expedition: Node2D

func _ready() -> void:
	for child in get_children():
		if child is CanvasItem: child.hide()
	health = 45.0
	max_health = health
	radius = 30.0

func _process(_delta: float) -> void: pass
func _physics_process(_delta: float) -> void: pass

func hurt(amount: float) -> void:
	if is_queued_for_deletion() or game.state != "playing": return
	health -= amount
	game.fx.sparks(position,Color("ff695a"),5,70)
	if health <= 0:
		expedition.nest_destroyed = true
		game.loot.coins += 12
		game.fx.floating(position,"NINHO DESTRUÍDO / +12 MOEDAS",Color("ffaa6e"))
		queue_free()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-32,-24,64,48),Color("12173d"))
	draw_rect(Rect2(-26,-20,52,40),Color("721c2f"))
	for at in [Vector2(-18,-12),Vector2(8,-16),Vector2(-4,4)]:
		draw_rect(Rect2(at,Vector2(16,12)),Color("ff695a"))
	draw_rect(Rect2(-30,-34,60,5),Color("12173d"))
	draw_rect(Rect2(-30,-34,60*maxf(0,health/max_health),5),Color("ffaa6e"))
