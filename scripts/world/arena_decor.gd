@tool
extends Node2D

const Terrain = preload("res://scripts/world/planet_terrain.gd")
const ABYSS_TINTS := [
	Color("130d18"), # Marte
	Color("0d1122"), # Júpiter
	Color("0a1424"), # Netuno
	Color("0e0b1c"), # Nexo
	Color("0a1424"), # Plutão
]

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var floor_node := get_parent().get_node_or_null("Floor") as ColorRect
	if is_instance_valid(floor_node):
		floor_node.item_rect_changed.connect(queue_redraw)
	var border := get_parent().get_node_or_null("Border")
	if border != null: border.visible = false

func _draw() -> void:
	var floor_node := get_parent().get_node_or_null("Floor") as ColorRect
	if not is_instance_valid(floor_node): return
	var bounds := floor_node.get_rect()
	var sector: int = get_parent().sector_index
	var dual := get_parent().get_node_or_null("TilesDualGrid") as TileMapLayer
	var organic := ("organic_perimeter" in get_parent()) and bool(get_parent().organic_perimeter)
	if organic and is_instance_valid(dual) and not dual.get_used_cells().is_empty():
		var abyss: Color = ABYSS_TINTS[clampi(sector, 0, ABYSS_TINTS.size() - 1)]
		draw_rect(bounds.grow(192.0), abyss)
		var pebble := abyss.lightened(0.08)
		var step := 64.0
		var cols := int(bounds.size.x / step) + 4
		var rows := int(bounds.size.y / step) + 4
		for gx in cols:
			for gy in rows:
				if ((gx * 73856093) ^ (gy * 19349663) ^ (sector * 83492791)) & 7 == 0:
					var px := bounds.position.x - 96.0 + gx * step + float((gx * 13 + gy * 7) % 24)
					var py := bounds.position.y - 96.0 + gy * step + float((gx * 5 + gy * 19) % 24)
					draw_rect(Rect2(px, py, 16, 8), pebble)
		return
	Terrain.draw_floor(self, bounds, sector)
	Terrain.draw_walls(self, bounds, sector)
