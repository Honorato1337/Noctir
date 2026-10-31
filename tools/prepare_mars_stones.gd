extends SceneTree

# Mechanical game-asset preparation: nearest resize and original authored palette.
func _initialize() -> void:
	var source := Image.load_from_file("res://assets/cenarios/complementos/pedregulhos-gerado-fonte.png")
	source.resize(128, 128, Image.INTERPOLATE_NEAREST)
	var reference := Image.load_from_file("res://assets/cenarios/PedraMarte0.png")
	var palette: Array[Color] = []
	for y in reference.get_height():
		for x in reference.get_width():
			var color := reference.get_pixel(x, y)
			if color not in palette: palette.append(color)
	var moss := source.duplicate() as Image
	var noise := FastNoiseLite.new()
	noise.seed = 7919
	noise.frequency = 0.065
	for y in source.get_height():
		for x in source.get_width():
			var color := source.get_pixel(x, y)
			var best := palette[0]
			var error := INF
			for candidate in palette:
				var difference := Vector3(color.r - candidate.r, color.g - candidate.g, color.b - candidate.b).length_squared()
				if difference < error:
					error = difference
					best = candidate
			source.set_pixel(x, y, best)
			var green := best
			if best.r < 0.26 and noise.get_noise_2d(x, y) > -0.08:
				green = best.lerp(Color("44412d"), 0.65)
			moss.set_pixel(x, y, green)
	source.save_png("res://assets/cenarios/complementos/pedregulhos-continuos.png")
	moss.save_png("res://assets/cenarios/complementos/pedregulhos-continuos-musgo.png")
	quit()
