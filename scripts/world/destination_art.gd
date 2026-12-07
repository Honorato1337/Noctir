extends RefCounted

const COLORS := {"mars": Color("bc7656"), "neptune": Color("4f8faa"), "jupiter": Color("ba9c9b"), "nexo": Color("9e79b6")}
const PORTRAITS := {
	"mars": preload("res://assets/ui/planets/mars.png"),
	"jupiter": preload("res://assets/ui/planets/jupiter.png"),
	"neptune": preload("res://assets/ui/planets/neptune.png"),
	"nexo": preload("res://assets/ui/planets/nexo.png"),
}


static func portrait(planet: String) -> Texture2D:
	return PORTRAITS.get(planet, PORTRAITS.mars)
