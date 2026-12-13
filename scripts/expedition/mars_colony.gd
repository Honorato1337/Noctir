@tool
extends Node2D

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

# Centers relative to the landmark. The final component selects the atlas frame.
const DEBRIS := {
	"pouso": [Vector3i(-164, -140, 0), Vector3i(44, -112, 2)],
	"lavra": [Vector3i(60, 4, 3), Vector3i(-80, -94, 4)],
	"patio": [Vector3i(0, -38, 6)],
	"agua": [Vector3i(-112, -38, 1), Vector3i(70, 26, 3)],
	"colonia": [Vector3i(-48, -62, 4), Vector3i(122, -12, 6)],
	"evacuacao": [Vector3i(-450, 196, 7), Vector3i(392, 268, 1)],
	"abrigo": [Vector3i(-146, 32, 2), Vector3i(-88, -20, 3)],
	"mina": [Vector3i(76, 336, 5)],
	"antena": [Vector3i(164, 84, 0)],
}

func debris_specs_for_site(site: Dictionary, _s_idx: int) -> Array[Dictionary]:
	var specs: Array[Dictionary] = []
	for entry: Vector3i in DEBRIS[site.id]:
		var center := Vector2(entry.x, entry.y)
		specs.append({
			"local_draw": Rect2(center - Vector2(32, 32), Vector2(64, 64)),
			"world_rect": Rect2(site.pos + center - Vector2(22, 20), Vector2(44, 40)),
			"d_idx": entry.z,
		})
	return specs


func solid_rects() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for s_idx in SITES.size():
		var site: Dictionary = SITES[s_idx]
		for spec: Dictionary in debris_specs_for_site(site, s_idx):
			result.append(spec.world_rect)
	return result

func _draw() -> void:
	if site_index < 0:
		return
	for spec: Dictionary in debris_specs_for_site(SITES[site_index], site_index):
		var d_idx: int = spec.d_idx
		draw_texture_rect_region(DEBRIS_TEX, spec.local_draw, Rect2((d_idx % 4) * 48, (d_idx / 4) * 48, 48, 48))
