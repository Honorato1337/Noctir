extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	DirAccess.make_dir_recursive_absolute("res://docs/media/mars-expanded")
	var maps := ["arena", "mars_hangars", "mars_quarry", "mars_reactor"]
	for index in maps.size():
		var viewport := SubViewport.new()
		viewport.size = Vector2i(2432, 1512)
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(viewport)
		var arena = load("res://scenes/world/%s.tscn" % maps[index]).instantiate()
		viewport.add_child(arena)
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		viewport.get_texture().get_image().save_png("res://docs/media/mars-expanded/%02d-%s.png" % [index + 1, maps[index]])
		viewport.queue_free()
		await process_frame
	quit()
