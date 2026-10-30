extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var arena = load("res://scenes/world/arena.tscn").instantiate()
	root.size = Vector2i(1664, 1064)
	root.add_child(arena)
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/mars-terrain-preview.png")
	quit()
