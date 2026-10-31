extends SceneTree

func _initialize() -> void:
	var image := Image.load_from_file("res://assets/cenarios/complementos/transicao-organica-fonte.png")
	image.convert(Image.FORMAT_RGBA8)
	image.resize(256, 256, Image.INTERPOLATE_NEAREST)
	assert(image.get_pixel(0, 0).a == 0, "The decal must retain genuine transparency")
	image.save_png("res://assets/cenarios/complementos/transicao-organica.png")
	quit()
