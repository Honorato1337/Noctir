extends Node2D

## Iluminação atmosférica leve compatível com GL Compatibility:
## - CanvasModulate sutil por planeta (mantém leitura de projéteis e inimigos alta)
## - Halos aditivos em 2D (zero luzes dinâmicas ou shaders pesados) para jogador, portal
##   e automaticamente para lanternas/cristais/cogumelos brilhantes pintados em TilesDecoracao.
const PLANET_TINTS := [
	Color(0.88, 0.85, 0.94, 1.0), # Marte (crepúsculo azulado/ferrugem)
	Color(0.84, 0.88, 0.98, 1.0), # Júpiter (tempestade índigo/latão)
	Color(0.82, 0.92, 0.98, 1.0), # Netuno (gelo bioluminescente)
	Color(0.85, 0.82, 0.96, 1.0), # Nexo (convergência violeta/ciano)
]

# Coordenadas em decor_props_32x32.png (source 1) que emitem luz automática
const LIT_DECOR_CELLS := {
	Vector2i(0, 0): {"color": Color("44cee3"), "scale": 2.4}, # cogumelo azul
	Vector2i(2, 0): {"color": Color("7ef2ff"), "scale": 2.2}, # trio brilhante
	Vector2i(3, 0): {"color": Color("7ef2ff"), "scale": 3.0}, # cogumelo gigante
	Vector2i(4, 0): {"color": Color("f284c4"), "scale": 2.6}, # cogumelo cristalino
	Vector2i(4, 1): {"color": Color("7ef2ff"), "scale": 3.8}, # poste lanterna steampunk
	Vector2i(2, 1): {"color": Color("44cee3"), "scale": 2.6}, # obelisco com glifo
	Vector2i(3, 2): {"color": Color("7ef2ff"), "scale": 2.8}, # cristal brilhante
	Vector2i(1, 3): {"color": Color("7ef2ff"), "scale": 3.2}, # baliza de rota
	Vector2i(4, 3): {"color": Color("ffe28a"), "scale": 3.4}, # lanterna de solo
}

static var glow_texture: Texture2D
static var additive_mat: CanvasItemMaterial

var game: Node2D
var player_halo: Sprite2D
var portal_halo: Sprite2D
var pulse_clock := 0.0


static func _shared_glow() -> Texture2D:
	if glow_texture != null:
		return glow_texture
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	var center := Vector2(31.5, 31.5)
	for y in 64:
		for x in 64:
			var dist := Vector2(x, y).distance_to(center) / 31.5
			var alpha := pow(maxf(0.0, 1.0 - dist), 2.2) * 0.42
			img.set_pixel(x, y, Color(1, 1, 1, alpha))
	glow_texture = ImageTexture.create_from_image(img)
	return glow_texture


static func _shared_mat() -> CanvasItemMaterial:
	if additive_mat == null:
		additive_mat = CanvasItemMaterial.new()
		additive_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return additive_mat


func _make_halo(at: Vector2, color: Color, halo_scale: float) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _shared_glow()
	s.material = _shared_mat()
	s.position = at
	s.modulate = color
	s.scale = Vector2.ONE * halo_scale
	s.z_index = 3
	add_child(s)
	return s


func setup(target_game: Node2D, arena_node: Node2D, sector_index: int) -> void:
	game = target_game
	if not is_instance_valid(game) or game.smoke_mode or game.mobile_optimized():
		return
	var mod := CanvasModulate.new()
	mod.color = PLANET_TINTS[clampi(sector_index, 0, PLANET_TINTS.size() - 1)]
	add_child(mod)

	if is_instance_valid(game.player):
		player_halo = _make_halo(game.player.position, Color(0.45, 0.92, 1.0, 0.55), 3.6)
	portal_halo = _make_halo(game.portal, Color(1.0, 0.85, 0.50, 0.50), 4.0)

	var decor := arena_node.get_node_or_null("TilesDecoracao") as TileMapLayer
	if is_instance_valid(decor):
		var count := 0
		for cell: Vector2i in decor.get_used_cells():
			if decor.get_cell_source_id(cell) != 1:
				continue
			var atlas := decor.get_cell_atlas_coords(cell)
			if LIT_DECOR_CELLS.has(atlas):
				var spec: Dictionary = LIT_DECOR_CELLS[atlas]
				var world_pos := decor.to_global(decor.map_to_local(cell))
				_make_halo(world_pos, Color(spec.color, 0.65), float(spec.scale))
				count += 1
				if count >= 48:
					break


func _process(delta: float) -> void:
	if not is_instance_valid(game):
		return
	pulse_clock += delta
	if is_instance_valid(player_halo) and is_instance_valid(game.player):
		player_halo.position = game.player.position
		var boost := 1.15 if game.player.dash_time > 0 else 1.0 + sin(pulse_clock * 3.0) * 0.05
		player_halo.scale = Vector2.ONE * 3.6 * boost
	if is_instance_valid(portal_halo):
		portal_halo.position = game.portal
		portal_halo.scale = Vector2.ONE * (4.0 + sin(pulse_clock * 2.4) * 0.25)
