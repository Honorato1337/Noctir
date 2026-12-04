extends Node2D
var game: Node2D
func _ready() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 17731+game.room*233+game.planet_index*193
	for index in 12:
		for attempt in 40:
			var point: Vector2 = game.arena.position+Vector2(random.randf_range(70,game.arena.size.x-70),random.randf_range(70,game.arena.size.y-70))
			if game.blocked(point,30) or point.distance_to(game.player.position) < 110 or point.distance_to(game.portal) < 100: continue
			var crowded := false
			for other in get_children():
				if other.position.distance_to(point) < 100: crowded = true; break
			if crowded: continue
			var prop := preload("res://scripts/expedition/expedition_prop.gd").new()
			prop.game = game
			prop.kind = "ore"
			prop.resource_key = preload("res://scripts/expedition/resource_catalog.gd").ore_for(4 if game.run_mode == "endless" else game.planet_index,index)
			prop.position = point.snapped(Vector2(4,4))
			add_child(prop)
			break
