extends "res://scripts/combat/enemy.gd"

const NESTS_TEX := preload("res://assets/environment/expedition/nests_64x64.png")
var expedition: Node2D

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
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
	draw_texture_rect_region(NESTS_TEX, Rect2(-44, -44, 88, 88), Rect2(0, 0, 64, 64))
	draw_rect(Rect2(-34,-44,68,5),Color("12173d"))
	draw_rect(Rect2(-34,-44,68*maxf(0,health/max_health),5),Color("ffaa6e"))
