@tool
extends ColorRect

const Terrain = preload("res://scripts/world/planet_terrain.gd")
const PILLARS_TEX := preload("res://assets/environment/planet_tiles/gungeon_pillars_32x32.png")

func _ready() -> void:
	color = Color.TRANSPARENT
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(queue_redraw)

func _draw() -> void:
	var arena := get_parent().get_parent()
	var sector: int = arena.sector_index
	var bounds := Rect2(Vector2.ZERO, size)
	if sector == 4 or PILLARS_TEX == null:
		Terrain.draw_rock(self, bounds, sector, get_index())
		return
	# Desenha cobertura modular 2.5D estilo Enter the Gungeon mantendo a footprint exata da colisao.
	draw_rect(Rect2(bounds.position + Vector2(0, bounds.size.y - 8), Vector2(bounds.size.x, 8)), Color(0.05, 0.055, 0.1, 0.65))
	var columns := maxi(1, ceili(bounds.size.x / maxf(48.0, bounds.size.y * 1.15)))
	var rows := maxi(1, ceili(bounds.size.y / maxf(48.0, bounds.size.x * 1.15)))
	var piece_size := bounds.size / Vector2(columns, rows)
	var s_col := clampi(sector, 0, 3)
	for y in rows:
		for x in columns:
			var piece := Rect2(bounds.position + Vector2(x, y) * piece_size, piece_size)
			var variant := posmod(get_index() + x + y, 2)
			var region := Rect2(s_col * 32, variant * 32, 32, 32)
			draw_texture_rect_region(PILLARS_TEX, piece, region)
