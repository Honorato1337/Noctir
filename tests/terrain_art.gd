extends SceneTree
const Terrain = preload("res://scripts/world/planet_terrain.gd")
var failures := 0
func _initialize() -> void:
 call_deferred("run")
func check(ok: bool, detail: String) -> void:
 print(("PASS: " if ok else "FAIL: ") + detail)
 if not ok: failures += 1
func run() -> void:
 var game = load("res://scenes/main.tscn").instantiate()
 game.smoke_mode = true
 root.add_child(game)
 game.set_physics_process(false)
 game.start_run()
 game.player.set_physics_process(false)
 game.weather.set_physics_process(false)
 var colors := ["ff9166", "ffe577", "cffe70", "ffb5b6"]
 var planets := ["mars", "jupiter", "neptune", "nexo"]
 for sector in colors.size():
  var tiles := Terrain.sector_texture(sector)
  var source := tiles.get_image()
  var png := Image.load_from_file("res://assets/environment/planet_tiles/%s_tiles.png" % planets[sector])
  check(source.get_data() == png.get_data(), "sector %d keeps all original PNG pixels" % sector)
  check(tiles.get_size() == Vector2(160, 160), "native 5×5 tileset for sector %d" % sector)
  check(source.get_pixelv(Vector2i(Terrain.BASE_TILE.position)) == Color(colors[sector]), "sector %d keeps the authored floor color" % sector)
  for region: Rect2 in [Terrain.CRATER, Terrain.ROCK, Terrain.VERTICAL_WALL, Terrain.HORIZONTAL_WALL]:
   var shape := source.get_region(Rect2i(region))
   var flat := Image.create(shape.get_width(), shape.get_height(), false, source.get_format())
   flat.fill(Color(colors[sector]))
   check(Rect2(Vector2.ZERO, tiles.get_size()).encloses(region) and shape.get_data() != flat.get_data(), "tileset art region %s loads" % region.position)
 for room_index in 13:
  game.room = room_index
  game.start_room()
  var layout = game.get_node("Arena")
  check(layout.sector_index == room_index / 4 and layout.get_node("FloorDetails").texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "arena %d uses the matching nearest-filtered tileset" % (room_index+1))
  check(not layout.get_node("Border").visible, "technical border replaced by rocky wall %d" % (room_index+1))
  var valid := true
  for cover in layout.get_node("Obstacles").get_children():
   valid = valid and cover.color.a == 0 and game.blocked(cover.get_global_rect().get_center(), 13)
  check(valid, "rock formations replace boxes and retain collision %d" % (room_index+1))
  var route: PackedVector2Array = layout.route(layout.get_node("PlayerSpawn").position, layout.get_node("Portal").position)
  check(route.size() > 0, "rock arena remains traversable %d" % (room_index+1))
 if "--preview" in OS.get_cmdline_user_args():
  for sector in 4:
   game.room = sector*4
   game.start_room()
   game.player.position = Vector2(620, 325)
   game.configure_camera()
   for i in 6:
    game.spawn_enemy()
    var enemy = game.enemies.get_child(-1)
    enemy.set_physics_process(false)
    enemy.position = Vector2(740+i%3*80, 340+i/3*100)
   game.message_time = 0
   for frame in 4: await process_frame
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("res://docs/media/previews/preview-terrain-%d.png" % sector)
 game.queue_free()
 await process_frame
 print("TERRAIN ART RESULT: %d failures" % failures)
 quit(1 if failures else 0)
