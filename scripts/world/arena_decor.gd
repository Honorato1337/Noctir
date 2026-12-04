@tool
extends Node2D

const Terrain = preload("res://scripts/world/planet_terrain.gd")
const MESA_BUILDINGS_TEX := preload("res://assets/environment/expedition/mesa_buildings_96x96.png")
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
		draw_rect(bounds.grow(256.0), abyss)
		var pebble := abyss.lightened(0.08)
		var step := 64.0
		var cols := int(bounds.size.x / step) + 6
		var rows := int(bounds.size.y / step) + 6
		var scene_seed := hash(str(get_parent().layout_name))
		for gx in cols:
			for gy in rows:
				if ((gx * 73856093) ^ (gy * 19349663) ^ (sector * 83492791) ^ scene_seed) & 7 == 0:
					var px := bounds.position.x - 128.0 + gx * step + float((gx * 13 + gy * 7) % 24)
					var py := bounds.position.y - 128.0 + gy * step + float((gx * 5 + gy * 19) % 24)
					draw_rect(Rect2(px, py, 16, 8), pebble)
		_draw_planet_abyss_theme(bounds, sector, scene_seed)
		return
	Terrain.draw_floor(self, bounds, sector)
	Terrain.draw_walls(self, bounds, sector)


func _draw_planet_abyss_theme(bounds: Rect2, sector: int, scene_seed: int) -> void:
	var center := bounds.get_center()
	var outer_spots := [
		Vector2(bounds.position.x - 58.0, bounds.position.y + bounds.size.y * 0.22),
		Vector2(bounds.position.x - 58.0, bounds.position.y + bounds.size.y * 0.78),
		Vector2(bounds.end.x + 58.0, bounds.position.y + bounds.size.y * 0.22),
		Vector2(bounds.end.x + 58.0, bounds.position.y + bounds.size.y * 0.78),
	]
	if sector == 0:
		# Marte: silos industriais externos e fendas ferrugem no abismo
		for band in 5:
			var y := bounds.position.y - 40.0 + float(band) * (bounds.size.y / 4.0)
			draw_rect(Rect2(bounds.position.x - 160.0, y, bounds.size.x + 320.0, 12.0), Color(0.28, 0.10, 0.08, 0.22))
		for i in outer_spots.size():
			var b_pos: Vector2 = outer_spots[i]
			var b_col := posmod(scene_seed + i, 4)
			draw_texture_rect_region(MESA_BUILDINGS_TEX, Rect2(b_pos - Vector2(68, 68), Vector2(136, 136)), Rect2(b_col * 96, 0, 96, 96), Color(0.58, 0.48, 0.58, 0.85))
	elif sector == 1:
		# Júpiter: nuvens de tempestade em faixas + condutores elétricos externos
		for band in 7:
			var y := bounds.position.y - 80.0 + float(band) * (bounds.size.y / 5.5)
			draw_rect(Rect2(bounds.position.x - 200.0, y, bounds.size.x + 400.0, 26.0), Color(0.18, 0.24, 0.42, 0.20 if band % 2 == 0 else 0.12))
		for i in outer_spots.size():
			var p: Vector2 = outer_spots[i]
			draw_rect(Rect2(p - Vector2(44, 22), Vector2(88, 44)), Color("19233d"))
			draw_rect(Rect2(p - Vector2(40, 18), Vector2(80, 36)), Color("28385c"))
			draw_rect(Rect2(p - Vector2(10, 10), Vector2(20, 20)), Color("7ef2ff" if i % 2 == 0 else "e8b86d"))
	elif sector == 2 or sector == 4:
		# Netuno / Plutão: plataformas glaciais submersas e aglomerados de gelo no vazio
		for i in 8:
			var angle := float(i) * TAU / 8.0 + float(posmod(scene_seed, 10)) * 0.05
			var dist_x := bounds.size.x * 0.54
			var dist_y := bounds.size.y * 0.56
			var pt := center + Vector2(cos(angle) * dist_x, sin(angle) * dist_y)
			draw_rect(Rect2(pt - Vector2(42, 24), Vector2(84, 48)), Color(0.11, 0.24, 0.38, 0.45))
			draw_rect(Rect2(pt - Vector2(34, 18), Vector2(68, 36)), Color(0.24, 0.48, 0.66, 0.35))
	else:
		# Nexo: anéis cósmicos concêntricos, estrelas e monolitos alienígenas
		for ring_i in 3:
			var r := maxf(bounds.size.x, bounds.size.y) * (0.48 + float(ring_i) * 0.07)
			draw_arc(center, r, 0.0, TAU, 72, Color(0.45, 0.32, 0.78, 0.20 - float(ring_i) * 0.04), 3.0)
		for i in outer_spots.size():
			var m: Vector2 = outer_spots[i]
			draw_rect(Rect2(m - Vector2(22, 46), Vector2(44, 92)), Color("1a1430"))
			draw_rect(Rect2(m - Vector2(14, 38), Vector2(28, 76)), Color("36275e"))
			draw_rect(Rect2(m - Vector2(4, 24), Vector2(8, 34)), Color("7ef2ff" if i % 2 == 0 else "f284c4"))
