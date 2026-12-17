@tool
extends RefCounted

const Pluto = preload("res://scripts/world/pluto_terrain.gd")
const PixelArt = preload("res://scripts/world/pixel_art_import.gd")
const ATLAS_PATH := "res://assets/environment/planet_terrain_atlas-v2.png"
const WALL_LENGTH := 64.0
const WALL_DEPTH := 48.0
const FLOOR_PATH := "res://assets/environment/floor_tiles-v3.png"
# Authored 32 px grid. Keep campaign textures separate from Pluto's palette.
const TILESETS := [
	preload("res://assets/environment/planet_tiles/mars_tiles.png"),
	preload("res://assets/environment/planet_tiles/jupiter_tiles.png"),
	preload("res://assets/environment/planet_tiles/neptune_tiles.png"),
	preload("res://assets/environment/planet_tiles/nexo_tiles.png"),
]
const BASE_TILE := Rect2(128, 128, 32, 32)
const CRATER := Rect2(0, 0, 64, 64)
const ROCK := Rect2(0, 64, 64, 64)
const VERTICAL_WALL := Rect2(64, 0, 64, 32)
const HORIZONTAL_WALL := Rect2(64, 64, 32, 64)

static var floor_atlas: Texture2D
static var atlas: Texture2D

static func texture() -> Texture2D:
	if atlas == null and ResourceLoader.exists(ATLAS_PATH):
		atlas = PixelArt.texture(ATLAS_PATH, Vector2i(128,128), PixelArt.PLANET_PALETTES, 4)
	return atlas

static func cell(sector: int, column: int) -> Rect2:
	var source := texture()
	var size: float = source.get_width() / 4.0 if source != null else 256.0
	return Rect2(column * size, (2 if sector == 4 else clampi(sector, 0, 3)) * size, size, size)

static func floor_texture() -> Texture2D:
	if floor_atlas == null:
		var source := PixelArt.texture(FLOOR_PATH,Vector2i(64,64),PixelArt.FLOOR_PALETTES,2,2)
		var image := source.get_image()
		# Keep authored shapes/palettes, compress decorative noise into three tones.
		# Actors, hazards, rocks and drops keep their original contrast.
		for y in image.get_height():
			for x in image.get_width():
				var sector := (y/32)*2+x/32
				var palette: Array = PixelArt.FLOOR_PALETTES[sector]
				var color := image.get_pixel(x,y)
				var nearest := 0
				var best := INF
				for index in palette.size():
					var distance := Vector3(color.r-palette[index].r,color.g-palette[index].g,color.b-palette[index].b).length_squared()
					if distance < best: best = distance; nearest = index
				image.set_pixel(x,y,palette[0 if nearest in [0,5] else (2 if nearest in [6,7] else 1)])
		floor_atlas = ImageTexture.create_from_image(image)
	return floor_atlas

static func draw_floor(canvas: CanvasItem, bounds: Rect2, sector: int) -> void:
	if sector == 4:
		Pluto.draw_floor(canvas,bounds,floor_texture())
		return
	# The base tile is a single color in each source sheet.
	canvas.draw_texture_rect_region(TILESETS[sector], bounds, BASE_TILE)

static var crops: Dictionary = {}
static func art_region(sector: int, column: int) -> Rect2:
	var key := sector*4+column
	if not crops.has(key):
		var area := cell(sector,column)
		if column == 2: area.size.x -= 4 # Exclude the neighbouring wall segment.
		var used := texture().get_image().get_region(Rect2i(area)).get_used_rect()
		crops[key] = Rect2(area.position+Vector2(used.position),Vector2(used.size)) if used.has_area() else area
	return crops[key]

static func sector_texture(sector: int) -> Texture2D:
	return Pluto.rock_texture(texture()) if sector == 4 else TILESETS[sector]

const BOULDERS := [
	preload("res://assets/assets-human/pedragay1.png"),
	preload("res://assets/assets-human/pedragay2.png"),
	preload("res://assets/assets-human/pedragay3.png"),
	preload("res://assets/assets-human/pedragay4.png"),
	preload("res://assets/assets-human/pedragay5.png"),
	preload("res://assets/assets-human/pedragay6.png"),
	preload("res://assets/assets-human/pedragay7.png"),
	preload("res://assets/assets-human/pedragay8.png"),
	preload("res://assets/assets-human/pedragay10.png"),
]
const BOULDER_REGIONS := [
	Rect2(16, 112, 208, 128),
	Rect2(16, 144, 432, 288),
	Rect2(0, 16, 256, 240),
	Rect2(0, 16, 512, 480),
	Rect2(16, 16, 480, 448),
	Rect2(16, 80, 448, 368),
	Rect2(0, 16, 256, 208),
	Rect2(16, 128, 496, 352),
	Rect2(16, 64, 464, 384),
]

static func draw_rock(canvas: CanvasItem, bounds: Rect2, sector: int, variant: int = 0) -> void:
	# Ground contact stays inside the collision rectangle.
	# The footprint stays inside the authored rectangle used for collision.
	canvas.draw_rect(Rect2(bounds.position+Vector2(0,bounds.size.y-8),Vector2(bounds.size.x,8)),Color(PixelArt.OUTLINE,.7))
	# Long cover rectangles become interlocking stones instead of stretching
	# a square boulder into an obelisk. Each piece keeps a near-square ratio.
	var columns := maxi(1, ceili(bounds.size.x / maxf(64, bounds.size.y * 1.25)))
	var rows := maxi(1, ceili(bounds.size.y / maxf(64, bounds.size.x * 1.25)))
	var piece_size := bounds.size / Vector2(columns, rows)
	for y in rows:
		for x in columns:
			var piece := Rect2(bounds.position + Vector2(x, y) * piece_size, piece_size)
			var index := posmod(sector * 2 + variant + x + y, BOULDERS.size())
			canvas.draw_texture_rect_region(BOULDERS[index], piece, BOULDER_REGIONS[index])

static func draw_rubble(canvas: CanvasItem, at: Vector2, sector: int, variant: int = 0) -> void:
	# Decorative fragments are shallow, muted shapes without a raised side face.
	# They deliberately do not reuse the collidable boulder's silhouette.
	var colors: Array = PixelArt.FLOOR_PALETTES[clampi(sector,0,3)]
	var width := 16+posmod(variant,3)*4
	var outline := PackedVector2Array([at,at+Vector2(4,-4),at+Vector2(width-4,-4),at+Vector2(width,0),at+Vector2(width-4,4),at+Vector2(4,4)])
	canvas.draw_colored_polygon(outline,colors[2])
	canvas.draw_line(at+Vector2(5,-3),at+Vector2(width-5,-3),colors[4],2)
	canvas.draw_rect(Rect2(at+Vector2(width+4,2),Vector2(4,2)),colors[2])

static func draw_walls(canvas: CanvasItem, bounds: Rect2, sector: int) -> void:
	var source := sector_texture(sector)
	if source == null: return
	var region := art_region(sector, 3) if sector == 4 else HORIZONTAL_WALL
	# Walls stay outside the playable rectangle.
	for x in range(ceili(bounds.size.x / WALL_LENGTH)):
		var length := minf(WALL_LENGTH, bounds.size.x - x * WALL_LENGTH)
		var piece := Rect2(region.position, Vector2(region.size.x * length / WALL_LENGTH, region.size.y))
		for y: float in [bounds.position.y - WALL_DEPTH, bounds.end.y]:
			canvas.draw_texture_rect_region(source, Rect2(bounds.position.x + x * WALL_LENGTH, y, length, WALL_DEPTH), piece)
	if sector != 4:
		for y in range(ceili(bounds.size.y / WALL_LENGTH)):
			var length := minf(WALL_LENGTH, bounds.size.y - y * WALL_LENGTH)
			var region_piece := Rect2(VERTICAL_WALL.position, Vector2(VERTICAL_WALL.size.x, VERTICAL_WALL.size.y * length / WALL_LENGTH))
			for x: float in [bounds.position.x - WALL_DEPTH, bounds.end.x]:
				canvas.draw_texture_rect_region(source, Rect2(x, bounds.position.y + y * WALL_LENGTH, WALL_DEPTH, length), region_piece)
	else:
		draw_pluto_side_walls(canvas, bounds, source, region)
	for corner: Vector2 in [bounds.position - Vector2.ONE * WALL_DEPTH, Vector2(bounds.end.x, bounds.position.y - WALL_DEPTH), Vector2(bounds.position.x - WALL_DEPTH, bounds.end.y), bounds.end]:
		draw_rock(canvas, Rect2(corner, Vector2.ONE * WALL_DEPTH), sector)

static func draw_pluto_side_walls(canvas: CanvasItem, bounds: Rect2, source: Texture2D, region: Rect2) -> void:
	for y in range(ceili(bounds.size.y / WALL_LENGTH)):
		var length := minf(WALL_LENGTH, bounds.size.y - y * WALL_LENGTH)
		var piece := Rect2(region.position, Vector2(region.size.x * length / WALL_LENGTH, region.size.y))
		for x: float in [bounds.position.x, bounds.end.x + WALL_DEPTH]:
			canvas.draw_set_transform(Vector2(x, bounds.position.y + y * WALL_LENGTH), PI / 2)
			canvas.draw_texture_rect_region(source, Rect2(0, 0, length, WALL_DEPTH), piece)
	canvas.draw_set_transform(Vector2.ZERO)
