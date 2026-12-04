extends SceneTree

const SCENE_TILESETS := {
	"res://scenes/world/arena.tscn": "mars",
	"res://scenes/world/mars_hangars.tscn": "mars",
	"res://scenes/world/mars_quarry.tscn": "mars",
	"res://scenes/world/mars_reactor.tscn": "mars",
	"res://scenes/world/mars_experimental.tscn": "mars",
	"res://scenes/world/jupiter_docks.tscn": "jupiter",
	"res://scenes/world/jupiter_eye.tscn": "jupiter",
	"res://scenes/world/jupiter_heart.tscn": "jupiter",
	"res://scenes/world/jupiter_relays.tscn": "jupiter",
	"res://scenes/world/neptune_frostfields.tscn": "neptune",
	"res://scenes/world/neptune_outpost.tscn": "neptune",
	"res://scenes/world/neptune_storm_core.tscn": "neptune",
	"res://scenes/world/neptune_windways.tscn": "neptune",
	"res://scenes/world/endless_arena.tscn": "neptune",
	"res://scenes/world/pluto_survival.tscn": "neptune",
	"res://scenes/world/alien_throne.tscn": "nexo",
}


func _initialize() -> void:
	call_deferred("run")


func _ensure_node(root: Node, after_node: Node, node_name: String, ctor: Callable) -> Node:
	var existing := root.get_node_or_null(node_name)
	if existing != null:
		return existing
	var created: Node = ctor.call()
	created.name = node_name
	root.add_child(created)
	created.owner = root
	if is_instance_valid(after_node):
		root.move_child(created, after_node.get_index() + 1)
	return created


func run() -> void:
	var logic_ts := load("res://assets/environment/planet_tiles/dual_grid_logic_tileset.tres") as TileSet
	var dg_script := load("res://scripts/world/dual_grid_layer.gd")

	for path: String in SCENE_TILESETS.keys():
		var planet: String = SCENE_TILESETS[path]
		var ts := load("res://assets/environment/planet_tiles/%s_tileset.tres" % planet) as TileSet
		var packed := load(path) as PackedScene
		var root := packed.instantiate()
		var anchor: Node = root.get_node_or_null("FloorDetails")
		if anchor == null:
			anchor = root.get_node_or_null("Floor")

		var props := _ensure_node(root, anchor, "PropsManuais", func(): return Node2D.new()) as Node2D
		props.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		var decor := _ensure_node(root, anchor, "TilesDecoracao", func(): return TileMapLayer.new()) as TileMapLayer
		decor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		decor.tile_set = ts

		var dual := _ensure_node(root, anchor, "TilesDualGrid", func(): return TileMapLayer.new()) as TileMapLayer
		dual.set_script(dg_script)
		dual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		dual.position = Vector2(-16, -16)
		dual.tile_set = ts

		var logic := _ensure_node(root, anchor, "MapaLogico", func(): return TileMapLayer.new()) as TileMapLayer
		logic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		logic.tile_set = logic_ts
		logic.modulate = Color(1, 1, 1, 0.35)

		# Amostra em Marte Experimental: ruínas, lanternas e cogumelos azuis na base e nas 3 bifurcações
		if path == "res://scenes/world/mars_experimental.tscn":
			decor.clear()
			var samples := [
				# Ao redor da plataforma de pouso Sul (1600, 5880 -> grid 50, 183)
				[Vector2i(43, 179), Vector2i(4, 1)], # lanterna acesa esquerda
				[Vector2i(56, 179), Vector2i(4, 1)], # lanterna acesa direita
				[Vector2i(42, 182), Vector2i(0, 1)], # engrenagem steampunk
				[Vector2i(57, 183), Vector2i(2, 1)], # obelisco com glifo azul
				[Vector2i(44, 186), Vector2i(0, 0)], # cogumelo azul bioluminescente
				[Vector2i(55, 187), Vector2i(2, 0)], # trio de cogumelos
				[Vector2i(45, 176), Vector2i(3, 2)], # cristal brilhante
				[Vector2i(54, 176), Vector2i(1, 1)], # tubo de vapor
				# Bifurcação 1 (1200, 4600 -> grid 37, 143)
				[Vector2i(36, 141), Vector2i(1, 3)], # baliza luminosa
				[Vector2i(35, 145), Vector2i(3, 0)], # cogumelo gigante de esporos
				[Vector2i(33, 142), Vector2i(4, 2)], # laje antiga com runa
				# Bifurcação 2 (2000, 3200 -> grid 62, 100)
				[Vector2i(63, 98), Vector2i(1, 3)],  # baliza luminosa
				[Vector2i(64, 102), Vector2i(0, 1)], # engrenagem antiga
				[Vector2i(65, 99), Vector2i(1, 0)],  # cogumelo cobre/ciano
				# Bifurcação 3 (1200, 1850 -> grid 37, 57)
				[Vector2i(36, 55), Vector2i(4, 1)],  # lanterna steampunk
				[Vector2i(35, 59), Vector2i(3, 2)],  # cristal brilhante
				[Vector2i(34, 57), Vector2i(3, 1)],  # pilar antigo caído
			]
			for entry: Array in samples:
				decor.set_cell(entry[0], 1, entry[1])

		var out_packed := PackedScene.new()
		out_packed.pack(root)
		var err := ResourceSaver.save(out_packed, path)
		if err != OK:
			push_error("Failed saving %s: %d" % [path, err])
			quit(1)
			return
		root.queue_free()
		print("WIRED: ", path)

	quit(0)
