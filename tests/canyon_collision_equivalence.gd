extends SceneTree
func _initialize() -> void:
	var canyon = load("res://scripts/expedition/canyon_routes.gd").new()
	var failures := 0
	var checks := 0
	var points: Array[Vector2] = []
	for index in 1500: points.append(Vector2((index*173)%9000-500+.01,(index*347)%10000-500-.01))
	for polygon in canyon.areas:
		for vertex in polygon:
			for offset in [Vector2.ZERO,Vector2(.001,.001),Vector2(-.001,-.001),Vector2(31.99,-31.99)]: points.append(vertex+offset)
	for point in points:
		for radius: float in [0,4,13,18,24,46,90]:
			var expected: bool = not canyon.contains_exact(point)
			if not expected:
				for index in 8:
					if not canyon.contains_exact(point+Vector2.from_angle(index*TAU/8)*radius): expected = true; break
			if canyon.terrain_blocked(point,radius) != expected: failures += 1
			checks += 1
	print("CANYON COLLISION EQUIVALENCE checks=",checks," failures=",failures)
	canyon.free()
	quit(1 if failures else 0)
