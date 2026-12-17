extends Area2D

@export_enum("shop", "bar", "launch", "archive") var service_id: String = "shop"
@export var hint := ""

@onready var interaction_shape: CollisionShape2D = $InteractionShape

func distance_to_player(player_position: Vector2) -> float:
	var circle := interaction_shape.shape as CircleShape2D
	if interaction_shape.disabled:
		return INF
	if interaction_shape.to_local(player_position).length_squared() >= circle.radius * circle.radius:
		return INF
	return interaction_shape.global_position.distance_squared_to(player_position)
