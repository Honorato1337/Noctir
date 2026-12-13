@tool
extends Node2D

const ExpeditionScript = preload("res://scripts/expedition/open_expedition.gd")
const DungeonsScript = preload("res://scripts/expedition/optional_dungeons.gd")
const DEBRIS_TEX := preload("res://assets/environment/expedition/debris_props_48x48.png")
const SITES = [
	{"id":"pouso","name":"01 / CARGUEIRA ABANDONADA","pos":Vector2(1300,5920),"center":Vector2(1600,5880)},
	{"id":"lavra","name":"02 / FRENTE DE LAVRA","pos":Vector2(1940,5150),"center":Vector2(1740,5150)},
	{"id":"patio","name":"03 / PATIO DE TRANSFERENCIA","pos":Vector2(1240,4050),"center":Vector2(1460,4050)},
	{"id":"agua","name":"04 / RESERVATORIO E ESTUFAS","pos":Vector2(1940,3650),"center":Vector2(1740,3650)},
	{"id":"colonia","name":"05 / COLONIA RESIDENCIAL","pos":Vector2(1880,2350),"center":Vector2(1660,2350)},
	{"id":"evacuacao","name":"06 / PLATAFORMA DE EVACUACAO","pos":Vector2(1600,520),"center":Vector2(1600,520)},
	{"id":"abrigo","name":"07 / HAB-03 / SUPRIMENTOS","pos":Vector2(620,4440),"center":Vector2(780,4600)},
	{"id":"mina","name":"08 / MINA SECUNDARIA","pos":Vector2(2580,3040),"center":Vector2(2420,3200)},
	{"id":"antena","name":"09 / ESTACAO DE COMUNICACAO","pos":Vector2(620,1690),"center":Vector2(780,1850)}]
var site_index := -1

func _ready() -> void:
	if site_index >= 0: return
	for index in SITES.size():
		var site := Node2D.new()
		site.set_script(get_script())
		site.site_index = index
		site.position = SITES[index].pos
		add_child(site)

func debris_specs_for_site(site: Dictionary, s_idx: int) -> Array[Dictionary]:
	var specs: Array[Dictionary] = []
	var gate_guard: Rect2 = ExpeditionScript.GATE.grow(90.0)
	var reserved_points: Array = []
	for entry_pt: Vector2 in DungeonsScript.ENTRIES:
		reserved_points.append(entry_pt)
	for st: Dictionary in SITES:
		reserved_points.append(st.center)
	reserved_points.append(Vector2(1600, 5920))
	reserved_points.append(ExpeditionScript.EXIT)
	for index in 3:
		# These slots were occupied by structures. Keep the existing debris arrangement.
		if index == 1 and site.id in ["pouso", "patio", "agua", "colonia"]:
			continue
		var ox := -135 + index * 125
		var oy := 135 if index != 1 else -108
		var d_idx := posmod(s_idx * 3 + index, 8)
		var local_draw := Rect2(Vector2(ox, oy), Vector2(64, 64))
		var world_rect := Rect2(site.pos + Vector2(ox + 10, oy + 12), Vector2(44, 40))
		var world_center := world_rect.get_center()
		var blocked_spot := gate_guard.has_point(world_center)
		if not blocked_spot:
			for pt: Vector2 in reserved_points:
				if world_center.distance_to(pt) < 110.0:
					blocked_spot = true
					break
		if not blocked_spot:
			for nest_pt in ExpeditionScript.REQUIRED + ExpeditionScript.OPTIONAL:
				if world_center.distance_to(nest_pt) < 96.0:
					blocked_spot = true
					break
		if blocked_spot:
			continue
		specs.append({"local_draw": local_draw, "world_rect": world_rect, "d_idx": d_idx})
	return specs


func solid_rects() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for s_idx in SITES.size():
		var site: Dictionary = SITES[s_idx]
		for spec: Dictionary in debris_specs_for_site(site, s_idx):
			result.append(spec.world_rect)
	return result

func ore_clear(point: Vector2) -> bool:
	# Keep the original mineral placement clearances around colony sites.
	for site: Dictionary in SITES:
		var local: Vector2 = point-site.pos
		if Rect2(-244,-252,624,448).has_point(local): return false
		var line_y := 312 if site.id == "evacuacao" else 228
		if Rect2(-184,line_y-28,580,68).has_point(local): return false
		if site.id == "evacuacao" and Rect2(-388,-308,776,644).has_point(local): return false
	return true

func _draw() -> void:
	if site_index < 0:
		return
	for spec: Dictionary in debris_specs_for_site(SITES[site_index], site_index):
		var d_idx: int = spec.d_idx
		draw_texture_rect_region(DEBRIS_TEX, spec.local_draw, Rect2((d_idx % 4) * 48, (d_idx / 4) * 48, 48, 48))
