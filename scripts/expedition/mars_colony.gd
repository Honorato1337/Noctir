@tool
extends Node2D

# Temporary, code-native art on the existing four-unit pixel grid.
# Each visible solid body is also returned to Arena/Obstacles for navigation.
const Art = preload("res://scripts/world/pixel_art_import.gd")
const ExpeditionScript = preload("res://scripts/expedition/open_expedition.gd")
const DungeonsScript = preload("res://scripts/expedition/optional_dungeons.gd")
const DEBRIS_TEX := preload("res://assets/environment/expedition/debris_props_48x48.png")
const DARK = Color("140f1c")
const METAL = Color("4a3d4e")
const LIGHT = Color("766275")
const EDGE = Color("e6c8a2")
const TEAL = Color("44cee3")
const RUST = Color("a84434")
const SAND = Color("e8a65c")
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
@export var show_labels := false
var site_index := -1
var font: Font:
	set(value):
		font = value
		for child in get_children():
			child.font = value
			child.queue_redraw()

func _ready() -> void:
	if site_index >= 0: return
	for index in SITES.size():
		var site := Node2D.new()
		site.set_script(get_script())
		site.site_index = index
		site.position = SITES[index].pos
		site.font = font
		add_child(site)

func bodies(kind: String) -> Array[Rect2]:
	match kind:
		"pouso": return [Rect2(-148,-52,296,104)]
		"lavra": return [Rect2(-80,-48,160,96)]
		"patio": return [Rect2(-80,-56,160,72),Rect2(-44,44,120,64)]
		"agua": return [Rect2(-80,-56,160,112)]
		"colonia": return [Rect2(-120,-56,120,88),Rect2(20,-56,120,88)]
		"abrigo": return [Rect2(-88,-56,176,112)]
		"mina": return [Rect2(-60,-48,120,96)]
		"antena": return [Rect2(-32,-32,64,64)]
	return []

func debris_specs_for_site(site: Dictionary, s_idx: int) -> Array[Dictionary]:
	var specs: Array[Dictionary] = []
	var site_bodies: Array[Rect2] = bodies(site.id)
	var gate_guard: Rect2 = ExpeditionScript.GATE.grow(90.0)
	var reserved_points: Array = []
	for entry_pt: Vector2 in DungeonsScript.ENTRIES:
		reserved_points.append(entry_pt)
	for st: Dictionary in SITES:
		reserved_points.append(st.center)
	reserved_points.append(Vector2(1600, 5920))
	reserved_points.append(ExpeditionScript.EXIT)
	for index in 3:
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
		if not blocked_spot:
			for b: Rect2 in site_bodies:
				var world_body := Rect2(site.pos + b.position, b.size)
				if world_body.grow(6.0).intersects(world_rect):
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
		for body in bodies(site.id): result.append(Rect2(site.pos+body.position,body.size))
		for spec: Dictionary in debris_specs_for_site(site, s_idx):
			result.append(spec.world_rect)
	return result

func ore_clear(point: Vector2) -> bool:
	# Reserve the small environmental clues and their ground lettering.
	for site: Dictionary in SITES:
		var local: Vector2 = point-site.pos
		if Rect2(-244,-252,624,448).has_point(local): return false
		var line_y := 312 if site.id == "evacuacao" else 228
		if Rect2(-184,line_y-28,580,68).has_point(local): return false
		if site.id == "evacuacao" and Rect2(-388,-308,776,644).has_point(local): return false
	return true

func weathered(rect: Rect2) -> void:
	for index in 3:
		var x := rect.position.x+16+posmod(index*47+int(rect.position.x),maxi(12, int(rect.size.x)-36))
		var y := rect.end.y-12-index%2*8
		draw_rect(Rect2(x,y,16,4),RUST)
		draw_rect(Rect2(x+4,y-4,8,4),SAND.darkened(0.2))
		draw_rect(Rect2(x+12,y+4,4,4),DARK)
	draw_line(rect.position+Vector2(12,20),rect.position+Vector2(32,28),DARK,4)

func plate(rect: Rect2, color: Color = METAL) -> void:
	draw_rect(Rect2(rect.position + Vector2(0, 6), rect.size), Color(0.05, 0.03, 0.08, 0.45))
	draw_rect(rect, DARK)
	draw_rect(Rect2(rect.position + Vector2(4, 4), rect.size - Vector2(8, 8)), color)
	draw_rect(Rect2(rect.position + Vector2(4, 4), Vector2(rect.size.x - 8, 4)), LIGHT)
	draw_rect(Rect2(rect.position + Vector2(4, rect.size.y - 8), Vector2(rect.size.x - 8, 4)), color.darkened(0.32))
	if rect.size.x >= 72 and rect.size.y >= 48:
		draw_rect(Rect2(rect.position + Vector2(10, 10), rect.size - Vector2(20, 20)), Color(1, 1, 1, 0.04), false, 2.0)
		for hx in range(int(rect.position.x) + 12, int(rect.end.x) - 18, 12):
			draw_rect(Rect2(hx, rect.end.y - 12, 6, 4), SAND if (hx / 12) % 2 == 0 else DARK)
	for offset in [Vector2(8, 8), Vector2(rect.size.x - 12, 8), Vector2(8, rect.size.y - 12), rect.size - Vector2(12, 12)]:
		draw_rect(Rect2(rect.position + offset, Vector2(4, 4)), EDGE)

func lettering(at: Vector2, value: String, size: int = 16) -> void:
	if show_labels and font != null: draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,EDGE)

func crate(at: Vector2, color: Color = RUST) -> void:
	plate(Rect2(at,Vector2(32,28)),color)
	draw_rect(Rect2(at+Vector2(6,10),Vector2(20,4)),SAND)
	draw_rect(Rect2(at+Vector2(12,4),Vector2(8,20)),DARK)

func cables(points: PackedVector2Array) -> void:
	draw_polyline(points,DARK,8)
	draw_polyline(points,TEAL,4)

func _draw() -> void:
	if site_index < 0: return
	for site: Dictionary in [SITES[site_index]]:
		draw_set_transform(Vector2.ZERO)
		# Footprints/labels are ground markings; only bodies() block movement.
		for body in bodies(site.id):
			plate(body)
			weathered(body)
		match site.id:
			"pouso":
				draw_rect(Rect2(-128,-36,84,40),TEAL)
				draw_rect(Rect2(-120,-32,60,8),EDGE)
				draw_rect(Rect2(-32,-44,12,88),DARK)
				plate(Rect2(80,-32,52,64),RUST)
				for x in [-144,112]:
					draw_rect(Rect2(x,56,32,28),DARK)
					draw_rect(Rect2(x+4,60,24,12),RUST)
				for x in range(-140,140,24): draw_line(Vector2(x,112),Vector2(x+8,140),Color("723d42"),4)
				crate(Vector2(-104,164)); crate(Vector2(-60,176),TEAL)
				lettering(Vector2(-20,12),"CARGA 17")
			"lavra":
				for y in [-64,48]:
					draw_rect(Rect2(-92,y,184,16),DARK)
					for x in range(-88,88,16): draw_rect(Rect2(x,y+4,8,8),LIGHT)
				draw_rect(Rect2(-56,-36,52,32),TEAL)
				draw_line(Vector2(24,-16),Vector2(100,-120),DARK,20)
				draw_line(Vector2(24,-16),Vector2(100,-120),SAND,12)
				draw_line(Vector2(100,-120),Vector2(160,-64),DARK,16)
				draw_line(Vector2(100,-120),Vector2(160,-64),RUST,8)
				draw_rect(Rect2(144,-68,52,28),DARK)
				for y in range(104,360,28):
					for x in [-48,48]: draw_rect(Rect2(x,y,12,16),Color("723d42"))
				lettering(Vector2(-68,12),"LAVRA 02")
			"patio":
				for x in [-260,-224]: draw_line(Vector2(x,-220),Vector2(x,240),METAL,4)
				for y in range(-216,240,28): draw_line(Vector2(-268,y),Vector2(-216,y),DARK,8)
				for x in range(-64,72,24): draw_rect(Rect2(x,-44,8,48),DARK)
				lettering(Vector2(-64,0),"TRANSBORDO")
				crate(Vector2(-160,100)); crate(Vector2(100,-92),TEAL)
				cables(PackedVector2Array([Vector2(72,76),Vector2(152,96),Vector2(188,56)]))
			"agua":
				draw_rect(Rect2(-60,-44,120,24),TEAL)
				draw_rect(Rect2(-64,20,128,16),DARK)
				lettering(Vector2(-64,12),"AGUA / 00")
				cables(PackedVector2Array([Vector2(80,24),Vector2(136,24),Vector2(136,120),Vector2(176,120)]))
				for index in 3:
					var at := Vector2(168+index*56,-116)
					draw_rect(Rect2(at,Vector2(40,160)),DARK,false,4)
					for y in range(8,152,24):
						draw_line(at+Vector2(8,y),at+Vector2(24,y+8),RUST,4)
						draw_line(at+Vector2(16,y),at+Vector2(16,y+16),SAND,4)
			"colonia":
				for body in bodies(site.id):
					draw_rect(Rect2(body.position+Vector2(24,20),Vector2(40,20)),TEAL)
					draw_line(body.position+Vector2(32,20),body.position+Vector2(48,36),DARK,4)
					draw_rect(Rect2(body.end-Vector2(40,56),Vector2(24,52)),DARK)
				lettering(Vector2(-208,12),"HAB-01")
				lettering(Vector2(8,0),"HAB-02")
				lettering(Vector2(212,12),"REFEITORIO")
				plate(Rect2(-132,112,120,56),TEAL)
				lettering(Vector2(-120,144),"TURNO B / 12",14)
				# Fallen helmet and an overturned chair beside the living quarters.
				draw_rect(Rect2(72,132,24,20),EDGE)
				draw_rect(Rect2(76,136,16,8),TEAL)
				draw_rect(Rect2(116,100,32,12),METAL)
				draw_line(Vector2(120,112),Vector2(112,136),METAL,4)
			"evacuacao":
				draw_rect(Rect2(-360,-268,720,536),METAL,false,8)
				for x in range(-336,340,96): draw_rect(Rect2(x,244,48,8),SAND)
				for at in [Vector2(-336,-244),Vector2(312,-244),Vector2(-336,216),Vector2(312,216)]:
					draw_rect(Rect2(at,Vector2(24,24)),DARK)
					draw_rect(Rect2(at+Vector2(8,4),Vector2(8,8)),RUST)
				for x in [200,244,280]: crate(Vector2(x,144),TEAL)
				lettering(Vector2(-192,-292),"EMBARQUE / SETOR 06",20)
				lettering(Vector2(-200,220),"FILA DE EVACUACAO",16)
			"abrigo":
				draw_rect(Rect2(-72,-40,48,24),TEAL)
				draw_rect(Rect2(40,-36,32,88),DARK)
				lettering(Vector2(-72,8),"HAB-03")
				for x in [-72,-36,0]: plate(Rect2(x,100,28,48),TEAL)
				# Personal photograph: three small figures, no living human NPCs.
				plate(Rect2(48,112,36,28),SAND)
				for x in [56,64,72]:
					draw_rect(Rect2(x,120,4,4),EDGE)
					draw_rect(Rect2(x,124,4,8),DARK)
				crate(Vector2(140,56),TEAL)
				lettering(Vector2(112,120),"SUPRIMENTOS",14)
			"mina":
				draw_rect(Rect2(-44,-32,36,28),TEAL)
				draw_rect(Rect2(8,-112,16,128),DARK)
				draw_rect(Rect2(12,-108,8,120),SAND)
				for y in range(-96,8,16): draw_line(Vector2(8,y),Vector2(28,y+8),RUST,4)
				cables(PackedVector2Array([Vector2(-60,32),Vector2(-136,52),Vector2(-156,108),Vector2(-216,112)]))
				crate(Vector2(-172,-72)); crate(Vector2(-216,-32))
				lettering(Vector2(-48,32),"MINA 08",14)
			"antena":
				draw_line(Vector2.ZERO,Vector2(-24,-184),DARK,20)
				draw_line(Vector2.ZERO,Vector2(-24,-184),METAL,12)
				draw_line(Vector2(-24,-172),Vector2(56,-220),DARK,16)
				draw_line(Vector2(-24,-172),Vector2(56,-220),EDGE,8)
				draw_line(Vector2(-24,-172),Vector2(-100,-204),METAL,8)
				cables(PackedVector2Array([Vector2(-12,32),Vector2(-76,92),Vector2(-136,72)]))
				plate(Rect2(-160,48,56,48),TEAL)
				lettering(Vector2(-176,132),"REDE COLONIAL / OFF",16)
		for spec: Dictionary in debris_specs_for_site(site, site_index):
			var d_idx: int = int(spec.d_idx)
			draw_texture_rect_region(DEBRIS_TEX, spec.local_draw, Rect2((d_idx % 4) * 48, (d_idx / 4) * 48, 48, 48))
		human_traces(site.id)
		lettering(Vector2(-156,312 if site.id == "evacuacao" else 228),site.name)
	draw_set_transform(Vector2.ZERO)

func human_traces(kind: String) -> void:
	# Flat environmental evidence matching the pixel-art palette: no collision.
	if kind in ["pouso","colonia","abrigo"]:
		var at := Vector2(-128,140)
		draw_rect(Rect2(at+Vector2(0,4),Vector2(28,22)),Color(0.05, 0.03, 0.08, 0.45))
		draw_rect(Rect2(at,Vector2(28,22)),DARK)
		draw_rect(Rect2(at+Vector2(3,3),Vector2(22,12)),EDGE)
		draw_rect(Rect2(at+Vector2(7,5),Vector2(14,8)),TEAL)
		for step in 5:
			var fp := at + Vector2(40 + step * 20, 10 + (step % 2) * 8)
			draw_rect(Rect2(fp, Vector2(8, 5)), DARK)
			draw_rect(Rect2(fp + Vector2(1, 1), Vector2(6, 3)), RUST)
	if kind in ["lavra","mina","patio"]:
		for index in 3:
			var at := Vector2(104+index*16,-76+index%2*8)
			plate(Rect2(at,Vector2(12,36)),LIGHT)
			draw_rect(Rect2(at+Vector2(4,0),Vector2(4,8)),TEAL)
		cables(PackedVector2Array([Vector2(92,-28),Vector2(128,-8),Vector2(164,-16),Vector2(180,12)]))
	if kind in ["agua","antena","evacuacao"]:
		for index in 5: draw_line(Vector2(108+index*8,68),Vector2(112+index*8,92),EDGE,2)
		draw_line(Vector2(104,88),Vector2(152,72),EDGE,2)
