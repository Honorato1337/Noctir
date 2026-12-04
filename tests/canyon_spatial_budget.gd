extends SceneTree
func _initialize() -> void:
	var canyon = load("res://scripts/expedition/canyon_routes.gd").new()
	var points: Array[Vector2] = []
	for i in 10000: points.append(Vector2((i*173)%9000-500,(i*347)%10000-500))
	var expected: Array[bool] = []
	var start := Time.get_ticks_usec()
	for point in points:
		var found := false
		for index in canyon.areas.size():
			if canyon.area_bounds[index].has_point(point) and Geometry2D.is_point_in_polygon(point,canyon.areas[index]): found = true; break
		expected.append(found)
	var brute_us := Time.get_ticks_usec()-start
	start = Time.get_ticks_usec()
	var failures := 0
	for i in points.size():
		if canyon.contains(points[i]) != expected[i]: failures += 1
	print("CANYON SPATIAL failures=",failures," brute_us=",brute_us," indexed_us=",Time.get_ticks_usec()-start," points=",points.size())
	canyon.free()
	quit(1 if failures else 0)
