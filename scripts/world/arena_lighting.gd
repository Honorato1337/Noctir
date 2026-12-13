extends Node2D

## Iluminação global leve compatível com GL Compatibility (Arenas + Estação Última Órbita):
## - CanvasModulate sutil por planeta / estação (alta legibilidade de projéteis e inimigos)
## - Shader atmosférico fullscreen (vinheta suave + poeira/esporos luminosos à deriva)
## - Halos aditivos com shader pulsante (glow_prop.gdshader) para jogador, portal, boss,
##   setores da estação e props brilhantes de TilesDecoracao.
const ATMO_SHADER := preload("res://scripts/world/arena_atmosphere.gdshader")
const GLOW_SHADER := preload("res://scripts/world/glow_prop.gdshader")

const PLANET_TINTS := [
	Color(0.87, 0.84, 0.93, 1.0), # Marte
	Color(0.83, 0.87, 0.98, 1.0), # Júpiter
	Color(0.81, 0.91, 0.98, 1.0), # Netuno
	Color(0.84, 0.81, 0.96, 1.0), # Nexo
	Color(0.80, 0.89, 0.97, 1.0), # Plutão
]

const ATMO_TINTS := [
	Color(0.08, 0.04, 0.11, 1.0), # Marte
	Color(0.04, 0.07, 0.16, 1.0), # Júpiter
	Color(0.03, 0.10, 0.17, 1.0), # Netuno
	Color(0.08, 0.04, 0.16, 1.0), # Nexo
	Color(0.04, 0.09, 0.16, 1.0), # Plutão
]

# Coordenadas em decor_props_32x32.png (source 1) que emitem luz automática
const LIT_DECOR_CELLS := {
	Vector2i(0, 0): {"color": Color("44cee3"), "scale": 2.6}, # cogumelo azul
	Vector2i(2, 0): {"color": Color("7ef2ff"), "scale": 2.4}, # trio brilhante
	Vector2i(3, 0): {"color": Color("7ef2ff"), "scale": 3.2}, # cogumelo gigante
	Vector2i(4, 0): {"color": Color("f284c4"), "scale": 2.7}, # cogumelo cristalino
	Vector2i(2, 1): {"color": Color("44cee3"), "scale": 2.8}, # obelisco com glifo
	Vector2i(4, 1): {"color": Color("7ef2ff"), "scale": 4.0}, # poste lanterna steampunk
	Vector2i(3, 2): {"color": Color("7ef2ff"), "scale": 2.9}, # cristal brilhante
	Vector2i(0, 3): {"color": Color("ff9e58"), "scale": 3.8}, # braseiro Gungeon aceso
	Vector2i(1, 3): {"color": Color("7ef2ff"), "scale": 3.4}, # baliza de rota
	Vector2i(4, 3): {"color": Color("ffe28a"), "scale": 3.6}, # lanterna de solo
}

static var glow_quad: Texture2D

var game: Node2D
var mode := "arena"
var canvas_mod: CanvasModulate
var atmo_layer: CanvasLayer
var player_halo: Sprite2D
var portal_halo: Sprite2D
var boss_halo: Sprite2D
var pulse_clock := 0.0
var light_sources: Array[Vector2] = []


func _exit_tree() -> void:
	if is_instance_valid(game) and game.has_meta("active_lighting") and game.get_meta("active_lighting") == self:
		game.remove_meta("active_lighting")


static func _shared_quad() -> Texture2D:
	if glow_quad != null:
		return glow_quad
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 1))
	glow_quad = ImageTexture.create_from_image(img)
	return glow_quad


func _make_halo(at: Vector2, color: Color, halo_scale: float, phase: float = 0.0, flicker: float = 0.12) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _shared_quad()
	var mat := ShaderMaterial.new()
	mat.shader = GLOW_SHADER
	mat.set_shader_parameter("glow_color", color)
	mat.set_shader_parameter("phase", phase)
	mat.set_shader_parameter("flicker_amp", flicker)
	s.material = mat
	s.position = at
	s.scale = Vector2.ONE * halo_scale
	s.z_index = 3
	add_child(s)
	return s


func _create_atmosphere(tint: Color, vignette: float, dust: float) -> void:
	atmo_layer = CanvasLayer.new()
	atmo_layer.layer = 1
	add_child(atmo_layer)
	var rect := ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = ATMO_SHADER
	mat.set_shader_parameter("tint_color", tint)
	mat.set_shader_parameter("vignette_strength", vignette)
	mat.set_shader_parameter("dust_intensity", dust)
	rect.material = mat
	atmo_layer.add_child(rect)


func setup(target_game: Node2D, arena_node: Node2D, sector_index: int) -> void:
	game = target_game
	mode = "arena"
	light_sources.clear()
	if not is_instance_valid(game) or game.smoke_mode or game.mobile_optimized():
		return
	game.set_meta("active_lighting", self)
	var idx := clampi(sector_index, 0, PLANET_TINTS.size() - 1)
	canvas_mod = CanvasModulate.new()
	canvas_mod.color = PLANET_TINTS[idx]
	add_child(canvas_mod)
	_create_atmosphere(ATMO_TINTS[idx], 0.40, 0.14)

	if is_instance_valid(game.player):
		player_halo = _make_halo(game.player.position, Color(0.45, 0.92, 1.0, 0.56), 3.6, 0.0, 0.07)
	portal_halo = _make_halo(game.portal, Color(1.0, 0.85, 0.50, 0.52), 4.2, 1.4, 0.10)

	var decor := arena_node.get_node_or_null("TilesDecoracao") as TileMapLayer
	if is_instance_valid(decor):
		var lit_entries: Array[Dictionary] = []
		for cell: Vector2i in decor.get_used_cells():
			if decor.get_cell_source_id(cell) != 1:
				continue
			var atlas := decor.get_cell_atlas_coords(cell)
			if LIT_DECOR_CELLS.has(atlas):
				var spec: Dictionary = LIT_DECOR_CELLS[atlas]
				var world_pos := decor.to_global(decor.map_to_local(cell))
				lit_entries.append({"pos": world_pos, "color": spec.color, "scale": float(spec.scale)})
		var max_halos := 24 if OS.has_feature("web") else 48
		if lit_entries.size() > max_halos:
			lit_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.pos.y < b.pos.y)
			var sampled: Array[Dictionary] = []
			for i in max_halos:
				var sample_idx := mini(lit_entries.size() - 1, int(float(i) * float(lit_entries.size()) / float(max_halos)))
				sampled.append(lit_entries[sample_idx])
			lit_entries = sampled
		for i in lit_entries.size():
			var item: Dictionary = lit_entries[i]
			light_sources.append(item.pos)
			_make_halo(item.pos, Color(item.color, 0.68), float(item.scale), float(i) * 0.85, 0.14)
	_sync_visibility()


func setup_dungeon(target_game: Node2D, dungeon_node: Node2D) -> void:
	game = target_game
	mode = "arena"
	light_sources.clear()
	if not is_instance_valid(game) or game.smoke_mode or game.mobile_optimized():
		return
	game.set_meta("active_lighting", self)
	canvas_mod = CanvasModulate.new()
	canvas_mod.color = Color(0.46, 0.52, 0.60, 1.0)
	add_child(canvas_mod)
	_create_atmosphere(Color(0.02, 0.07, 0.06, 1.0), 0.66, 0.16)

	if is_instance_valid(game.player):
		player_halo = _make_halo(game.player.position, Color(0.65, 0.94, 1.0, 0.80), 4.6, 0.0, 0.08)
	portal_halo = _make_halo(game.portal, Color(0.48, 0.92, 0.58, 0.65), 3.8, 1.2, 0.14)
	if dungeon_node.has_method("light_points"):
		var pts: Array = dungeon_node.light_points()
		for i in pts.size():
			var item: Dictionary = pts[i]
			light_sources.append(item.pos)
			_make_halo(item.pos, item.color, float(item.scale), float(i) * 0.9, 0.22)
	_sync_visibility()


func setup_station(target_game: Node2D, _station_node: Node2D) -> void:
	game = target_game
	mode = "station"
	light_sources.clear()
	if not is_instance_valid(game) or game.smoke_mode or game.mobile_optimized():
		return
	game.set_meta("active_lighting", self)
	canvas_mod = CanvasModulate.new()
	canvas_mod.color = Color(0.85, 0.89, 0.98, 1.0)
	add_child(canvas_mod)
	_create_atmosphere(Color(0.05, 0.08, 0.17, 1.0), 0.28, 0.08)

	if is_instance_valid(game.player):
		player_halo = _make_halo(game.player.position, Color(0.45, 0.92, 1.0, 0.45), 3.2, 0.2, 0.06)

	var station_lights := [
		{"at": Vector2(204, 340), "color": Color("44cee3"), "scale": 4.2}, # Bancada Andrezam (irmãos)
		{"at": Vector2(288, 340), "color": Color("9b8ce6"), "scale": 4.0}, # Armeiro M8 (irmãos)
		{"at": Vector2(920, 412), "color": Color("ffb566"), "scale": 5.0}, # Bar Último Turno Zeka
		{"at": Vector2(576, 200), "color": Color("7ef2ff"), "scale": 5.2}, # Doca / Foguete
		{"at": Vector2(176, 568), "color": Color("74b8d4"), "scale": 3.8}, # Acervo
	]
	for i in station_lights.size():
		var item: Dictionary = station_lights[i]
		light_sources.append(item.at)
		_make_halo(item.at, Color(item.color, 0.56), float(item.scale), float(i) * 1.1, 0.10)
	_sync_visibility()


func shadow_for(world_pos: Vector2) -> Dictionary:
	var best_pos := Vector2.ZERO
	var best_dist_sq := 320.0 * 320.0
	var found := false
	for pt: Vector2 in light_sources:
		var d_sq := world_pos.distance_squared_to(pt)
		if d_sq < best_dist_sq and d_sq > 1.0:
			best_dist_sq = d_sq
			best_pos = pt
			found = true
	if is_instance_valid(portal_halo) and portal_halo.visible:
		var pd_sq := world_pos.distance_squared_to(portal_halo.position)
		if pd_sq < best_dist_sq and pd_sq > 1.0:
			best_dist_sq = pd_sq
			best_pos = portal_halo.position
			found = true
	if not found:
		return {"offset": Vector2.ZERO, "alpha": 0.90, "scale_x": 1.0}
	var dist := sqrt(best_dist_sq)
	var weight := clampf(1.0 - dist / 320.0, 0.0, 1.0)
	var dir := (world_pos - best_pos) / dist
	return {
		"offset": Vector2(dir.x * 5.0, dir.y * 2.5) * weight,
		"alpha": lerpf(0.88, 1.12, weight),
		"scale_x": lerpf(1.0, 1.10, weight),
	}


func extinguish_at(world_pos: Vector2, radius: float = 30.0) -> void:
	var r_sq := radius * radius
	for i in range(light_sources.size() - 1, -1, -1):
		if (light_sources[i] - world_pos).length_squared() <= r_sq:
			light_sources.remove_at(i)
	for child in get_children():
		if not (child is Sprite2D):
			continue
		if child == player_halo or child == portal_halo or child == boss_halo:
			continue
		if (child.position - world_pos).length_squared() <= r_sq:
			child.queue_free()


func _sync_visibility() -> bool:
	if not is_instance_valid(game):
		return false
	var active: bool = (game.state == "station") if mode == "station" else (game.state in ["playing", "cleared", "exit", "shop", "training"])
	visible = active
	if is_instance_valid(canvas_mod):
		canvas_mod.visible = active
	if is_instance_valid(atmo_layer):
		atmo_layer.visible = active
	return active


func _process(delta: float) -> void:
	if not _sync_visibility():
		return
	pulse_clock += delta
	if is_instance_valid(player_halo) and is_instance_valid(game.player):
		player_halo.position = game.player.position
		var boost := 1.18 if game.player.dash_time > 0 else 1.0 + sin(pulse_clock * 3.0) * 0.04
		player_halo.scale = Vector2.ONE * (3.2 if mode == "station" else 3.6) * boost
	if mode == "arena":
		if is_instance_valid(portal_halo):
			portal_halo.position = game.portal
		if is_instance_valid(game.boss_ref) and not game.boss_ref.is_queued_for_deletion():
			if not is_instance_valid(boss_halo):
				boss_halo = _make_halo(game.boss_ref.position, Color(game.planet().accent, 0.62), 4.6, 0.6, 0.15)
			boss_halo.position = game.boss_ref.position
			boss_halo.visible = true
		elif is_instance_valid(boss_halo):
			boss_halo.visible = false
