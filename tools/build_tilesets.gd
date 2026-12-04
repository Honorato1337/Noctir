extends SceneTree


func _initialize() -> void:
	call_deferred("run")


const PLANET_TERRAIN_COLORS := {
	"mars": Color("c67860"),
	"jupiter": Color("ffe28a"),
	"neptune": Color("44cee3"),
	"nexo": Color("f284c4"),
}


func _add_atlas_source(tileset: TileSet, tex_path: String, cols: int, rows: int, source_id: int) -> TileSetAtlasSource:
	var tex := load(tex_path) as Texture2D
	if tex == null:
		push_error("Texture not found: " + tex_path)
		return null
	var source := TileSetAtlasSource.new()
	source.texture = tex
	source.texture_region_size = Vector2i(32, 32)
	for y in rows:
		for x in cols:
			source.create_tile(Vector2i(x, y))
	tileset.add_source(source, source_id)
	return source


func _configure_terrain_source(ts: TileSet, source: TileSetAtlasSource, planet: String) -> void:
	if source == null:
		return
	ts.add_terrain_set()
	ts.set_terrain_set_mode(0, TileSet.TERRAIN_MODE_MATCH_SIDES)
	ts.add_terrain(0)
	ts.set_terrain_name(0, 0, "Ruínas / Lajes Gungeon")
	ts.set_terrain_color(0, 0, PLANET_TERRAIN_COLORS.get(planet, Color("44cee3")))
	for mask in 16:
		var coords := Vector2i(mask % 4, mask / 4)
		var td := source.get_tile_data(coords, 0)
		if td == null:
			continue
		td.terrain_set = 0
		td.terrain = 0
		if mask & 1:
			td.set_terrain_peering_bit(TileSet.CELL_NEIGHBOR_TOP_SIDE, 0)
		if mask & 2:
			td.set_terrain_peering_bit(TileSet.CELL_NEIGHBOR_RIGHT_SIDE, 0)
		if mask & 4:
			td.set_terrain_peering_bit(TileSet.CELL_NEIGHBOR_BOTTOM_SIDE, 0)
		if mask & 8:
			td.set_terrain_peering_bit(TileSet.CELL_NEIGHBOR_LEFT_SIDE, 0)


func _save_tileset(out_path: String, sources: Array, terrain_planet: String = "") -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(32, 32)
	var source3: TileSetAtlasSource = null
	for entry: Array in sources:
		var src := _add_atlas_source(ts, entry[0], entry[1], entry[2], entry[3])
		if entry[3] == 3:
			source3 = src
	if not terrain_planet.is_empty():
		_configure_terrain_source(ts, source3, terrain_planet)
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
			["res://assets/environment/planet_tiles/%s_terrain_32x32.png" % planet, 4, 4, 3],
		], planet)
	quit(0)
