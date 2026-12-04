extends SceneTree


func _initialize() -> void:
	call_deferred("run")


func _add_atlas_source(tileset: TileSet, tex_path: String, cols: int, rows: int, source_id: int) -> void:
	var tex := load(tex_path) as Texture2D
	if tex == null:
		push_error("Texture not found: " + tex_path)
		return
	var source := TileSetAtlasSource.new()
	source.texture = tex
	source.texture_region_size = Vector2i(32, 32)
	for y in rows:
		for x in cols:
			source.create_tile(Vector2i(x, y))
	tileset.add_source(source, source_id)


func _save_tileset(out_path: String, sources: Array) -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(32, 32)
	for entry: Array in sources:
		_add_atlas_source(ts, entry[0], entry[1], entry[2], entry[3])
	var err := ResourceSaver.save(ts, out_path)
	if err != OK:
		push_error("Failed saving %s: err=%d" % [out_path, err])
		quit(1)
		return
	print("SAVED: ", out_path)


func run() -> void:
	_save_tileset("res://assets/environment/planet_tiles/dual_grid_logic_tileset.tres", [
		["res://assets/environment/dual_grid/logic_marker_32x32.png", 2, 1, 0],
	])
	for planet: String in ["mars", "jupiter", "neptune", "nexo"]:
		_save_tileset("res://assets/environment/planet_tiles/%s_tileset.tres" % planet, [
			["res://assets/environment/dual_grid/%s_dualgrid_32x32.png" % planet, 4, 4, 0],
			["res://assets/environment/planet_tiles/decor_props_32x32.png", 5, 4, 1],
			["res://assets/environment/planet_tiles/%s_tiles.png" % planet, 5, 5, 2],
		])
	quit(0)
