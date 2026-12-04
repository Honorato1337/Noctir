@tool
extends RefCounted

## Geometria orgânica suave e silhueta exclusiva por arena clássica:
## Cada mapa tem proporção/contorno próprio mantendo alcovas seguras para marcadores e obstáculos.

const SAMPLES := 128

const ARENA_PROFILES := {
	"arena.tscn": {"p": 2.1, "scale": 0.91, "harm": [[3.0, 0.048, 0.2], [5.0, 0.030, 1.1]]},
	"mars_hangars.tscn": {"p": 3.4, "scale": 0.92, "harm": [[2.0, 0.025, 0.0], [4.0, 0.018, 0.4]]},
	"mars_quarry.tscn": {"p": 2.2, "scale": 0.89, "harm": [[3.0, 0.090, 0.6], [5.0, 0.050, 2.1]]},
	"mars_reactor.tscn": {"p": 2.6, "scale": 0.91, "harm": [[8.0, 0.065, 0.0], [4.0, 0.025, 0.5]]},
	"jupiter_docks.tscn": {"p": 2.8, "scale": 0.90, "harm": [[4.0, 0.080, 0.0], [2.0, 0.025, 0.0]]},
	"jupiter_eye.tscn": {"p": 1.9, "scale": 0.91, "harm": [[3.0, 0.036, 1.3], [7.0, 0.022, 0.4]]},
	"jupiter_heart.tscn": {"p": 1.65, "scale": 0.92, "harm": [[4.0, 0.050, 0.785], [2.0, 0.020, 0.0]]},
	"jupiter_relays.tscn": {"p": 2.3, "scale": 0.91, "harm": [[2.0, -0.085, 0.0], [4.0, 0.032, 0.2]]},
	"neptune_frostfields.tscn": {"p": 2.2, "scale": 0.90, "harm": [[3.0, 0.075, 0.8], [7.0, 0.045, 0.2]]},
	"neptune_outpost.tscn": {"p": 2.5, "scale": 0.91, "harm": [[6.0, 0.060, 0.0], [2.0, 0.024, 0.3]]},
	"neptune_windways.tscn": {"p": 2.2, "scale": 0.90, "harm": [[2.0, 0.085, -0.6], [4.0, 0.040, 0.8]]},
	"neptune_storm_core.tscn": {"p": 2.1, "scale": 0.90, "harm": [[6.0, 0.075, 0.52], [3.0, 0.025, 1.7]]},
	"alien_throne.tscn": {"p": 2.4, "scale": 0.915, "harm": [[8.0, 0.055, 0.0], [4.0, 0.028, 0.0]]},
}


static func _shape_seed(arena_root: Node) -> int:
	var tag := str(arena_root.name)
	if is_instance_valid(arena_root) and not arena_root.scene_file_path.is_empty():
		tag = arena_root.scene_file_path.get_file()
	elif "layout_name" in arena_root:
		tag = str(arena_root.layout_name)
	return hash(tag)


static func _scene_key(arena_root: Node) -> String:
	if is_instance_valid(arena_root) and not arena_root.scene_file_path.is_empty():
		return arena_root.scene_file_path.get_file()
	return ""


static func _collect_anchors(arena_root: Node2D) -> Array[Dictionary]:
	var anchors: Array[Dictionary] = []
	for marker_name: String in ["PlayerSpawn", "Portal", "BossSpawn"]:
		var node := arena_root.get_node_or_null(marker_name) as Node2D
		if is_instance_valid(node):
			anchors.append({"pos": node.global_position, "pad": 64.0})
	var hazards := arena_root.get_node_or_null("Hazards")
	if is_instance_valid(hazards):
		for child in hazards.get_children():
			if child is Node2D:
				anchors.append({"pos": child.global_position, "pad": 48.0})
	var obstacles := arena_root.get_node_or_null("Obstacles")
	if is_instance_valid(obstacles):
		for cover in obstacles.get_children():
			if cover is Control:
				var r: Rect2 = cover.get_global_rect()
				for corner: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
					anchors.append({"pos": corner, "pad": 96.0})
	return anchors


static func build_shape(arena_root: Node2D, bounds: Rect2) -> Dictionary:
	var center := bounds.get_center()
	var half := bounds.size * 0.5
	var key := _scene_key(arena_root)
	var profile: Dictionary = ARENA_PROFILES.get(key, {})
	var seed_val := _shape_seed(arena_root)
	var p1 := float(posmod(seed_val, 360)) * 0.0174533
	var p2 := float(posmod(seed_val >> 6, 360)) * 0.0174533
	var p3 := float(posmod(seed_val >> 12, 360)) * 0.0174533
	var exp_p := float(profile.get("p", 2.2))
	var base_scale := float(profile.get("scale", 0.905))
	var harmonics: Array = profile.get("harm", [])

	var radii := PackedFloat32Array()
	radii.resize(SAMPLES)

	for i in SAMPLES:
		var theta := TAU * float(i) / float(SAMPLES)
		var c := cos(theta)
		var s := sin(theta)
		var super_r := pow(pow(absf(c), exp_p) + pow(absf(s), exp_p), -1.0 / exp_p)
		var organic_mod := 1.0
		if harmonics.is_empty():
			organic_mod += 0.048 * sin(3.0 * theta + p1) + 0.032 * cos(5.0 * theta + p2) + 0.022 * sin(2.0 * theta + p3)
		else:
			for h: Array in harmonics:
				organic_mod += float(h[1]) * cos(float(h[0]) * theta + float(h[2]))
		var ellip := Vector2(c * half.x, s * half.y).length()
		var r := ellip * minf(0.955, base_scale * super_r * organic_mod)
		var max_box_x := (half.x - 24.0) / maxf(0.001, absf(c))
		var max_box_y := (half.y - 24.0) / maxf(0.001, absf(s))
		radii[i] = minf(r, minf(max_box_x, max_box_y))

	if is_instance_valid(arena_root):
		for anchor: Dictionary in _collect_anchors(arena_root):
			var pos: Vector2 = anchor.pos
			var pad: float = anchor.pad
			var rel := pos - center
			var dist := rel.length()
			if dist < 4.0:
				continue
			var req_r := dist + pad
			var angle := wrapf(rel.angle(), 0.0, TAU)
			for i in SAMPLES:
				var theta := TAU * float(i) / float(SAMPLES)
				var diff := absf(wrapf(theta - angle, -PI, PI))
				if diff < 0.42:
					var w := cos(diff / 0.42 * PI * 0.5)
					var target_r := req_r * (0.35 + 0.65 * w * w)
					var max_r := minf(
						(half.x - 16.0) / maxf(0.001, absf(cos(theta))),
						(half.y - 16.0) / maxf(0.001, absf(sin(theta)))
					)
					radii[i] = clampf(maxf(radii[i], target_r), 64.0, max_r)

	for _pass in 2:
		var smoothed := PackedFloat32Array()
		smoothed.resize(SAMPLES)
		for i in SAMPLES:
			var prev_r := radii[(i - 1 + SAMPLES) % SAMPLES]
			var next_r := radii[(i + 1) % SAMPLES]
			smoothed[i] = radii[i] * 0.5 + (prev_r + next_r) * 0.25
		radii = smoothed

	return {
		"bounds": bounds,
		"center": center,
		"radii": radii,
	}


static func radius_at(shape: Dictionary, angle: float) -> float:
	if shape.is_empty():
		return INF
	var radii: PackedFloat32Array = shape.radii
	var norm := wrapf(angle, 0.0, TAU) / TAU * float(SAMPLES)
	var i0 := int(floorf(norm)) % SAMPLES
	var i1 := (i0 + 1) % SAMPLES
	var t: float = norm - floorf(norm)
	return lerpf(radii[i0], radii[i1], t)


static func contains_point(shape: Dictionary, point: Vector2, margin: float = 0.0) -> bool:
	if shape.is_empty():
		return true
	var bounds: Rect2 = shape.bounds
	if not bounds.grow(-margin).has_point(point):
		return false
	var rel: Vector2 = point - shape.center
	var dist := rel.length()
	if dist < 2.0:
		return true
	return dist <= radius_at(shape, rel.angle()) - margin


static func contains_circle(shape: Dictionary, point: Vector2, radius: float) -> bool:
	if shape.is_empty():
		return true
	return contains_point(shape, point, radius)


static func clamp_inside(shape: Dictionary, point: Vector2, margin: float = 48.0) -> Vector2:
	if shape.is_empty():
		return point
	var rel: Vector2 = point - shape.center
	var dist := rel.length()
	if dist < 2.0:
		return point
	var max_r := maxf(16.0, radius_at(shape, rel.angle()) - margin)
	if dist <= max_r:
		return point
	var clamped: Vector2 = shape.center + rel.normalized() * max_r
	var bounds: Rect2 = shape.bounds
	return clamped.clamp(bounds.position + Vector2.ONE * margin, bounds.end - Vector2.ONE * margin)
