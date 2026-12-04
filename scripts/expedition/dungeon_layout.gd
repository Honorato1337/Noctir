extends "res://scripts/world/arena_layout.gd"
const BOUNDS := Rect2(0,0,1024,1536)
const ROOMS := [Rect2(96,1072,832,400),Rect2(320,784,384,320),Rect2(96,432,832,400),Rect2(320,256,384,192),Rect2(96,64,832,256)]
const COVERS := [Rect2(240,1200,64,64),Rect2(720,1256,64,64),Rect2(224,560,64,64),Rect2(736,576,64,64)]
var variant := 0
var rooms: Array = []
func _ready() -> void:
	layout_name = "SUBSOLO / COMPLEXO HUMANO"
	rooms = ROOMS.duplicate()
	if variant == 1:
		rooms[1] = Rect2(224,784,384,320)
		rooms[3] = Rect2(576,256,320,192)
		rooms[4] = Rect2(320,64,608,256)
	elif variant == 2:
		rooms[1] = Rect2(448,784,320,320)
		rooms[3] = Rect2(128,256,320,192)
		rooms[4] = Rect2(96,64,704,256)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for name_and_point in [["PlayerSpawn",Vector2(512,1376)],["Portal",Vector2(512,1376)],["BossSpawn",Vector2(512,192)]]:
		var marker := Marker2D.new(); marker.name = name_and_point[0]; marker.position = name_and_point[1]; add_child(marker)
	var gates := Node2D.new(); gates.name = "SpawnGates"; add_child(gates)
	for point in [Vector2(160,1136),Vector2(864,1136),Vector2(160,704),Vector2(864,704)]:
		var marker := Marker2D.new(); marker.position = point; gates.add_child(marker)
func contains(point: Vector2) -> bool:
	for room in rooms:
		if room.has_point(point): return true
	return false
func terrain_blocked(point: Vector2,radius: float) -> bool:
	if not contains(point): return true
	for index in 8:
		if not contains(point+Vector2.from_angle(index*TAU/8)*radius): return true
	return false
func apply_to(game: Node2D) -> void:
	game.arena = BOUNDS
	game.obstacles.assign(COVERS)
	game.hazards.clear()
	game.portal = $Portal.position
	game.player.position = $PlayerSpawn.position
	build_navigation(game,navigation,16)
	build_navigation(game,boss_navigation,46)
func build_navigation(game: Node2D,grid: AStarGrid2D,clearance: float) -> void:
	grid.region = Rect2i(0,0,32,48); grid.cell_size = Vector2(32,32); grid.offset = Vector2(16,16); grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; grid.update()
	for x in 32:
		for y in 48:
			var point := grid.get_point_position(Vector2i(x,y))
			var solid := terrain_blocked(point,clearance)
			for cover in COVERS:
				if cover.grow(clearance).has_point(point): solid = true
			grid.set_point_solid(Vector2i(x,y),solid)
func _draw() -> void:
	for room in rooms:
		draw_rect(room.grow(12),Color("6b74b2")); draw_rect(room.grow(4),Color("12173d"))
	for room in rooms:
		draw_rect(room,[Color("242132"),Color("332634"),Color("232b3d")][variant])
		for x in range(int(room.position.x)+24,int(room.end.x),48):
			for y in range(int(room.position.y)+24,int(room.end.y),48): draw_rect(Rect2(x,y,24,2),Color("352c40"))
	for cover in COVERS:
		draw_rect(cover,Color("12173d")); draw_rect(cover.grow(-4),Color("6b74b2")); draw_rect(Rect2(cover.position+Vector2(8,8),Vector2(40,4)),Color("c1d9f2"))
	for at in [Vector2(160,136),Vector2(816,480),Vector2(128,1104)]:
		draw_rect(Rect2(at,Vector2(48,36)),Color("12173d")); draw_rect(Rect2(at+Vector2(4,4),Vector2(40,20)),Color("53a1ad")); draw_rect(Rect2(at+Vector2(8,28),Vector2(8,8)),Color("b23c40"))
	draw_rect(Rect2(456,1344,112,64),Color("53a1ad"),false,4)
