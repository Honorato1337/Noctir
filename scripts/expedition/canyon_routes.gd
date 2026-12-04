@tool
extends "res://scripts/world/arena_layout.gd"

const Terrain = preload("res://scripts/world/planet_terrain.gd")
const Colony = preload("res://scripts/expedition/mars_colony.gd")
const DrawChunk = preload("res://scripts/expedition/canyon_draw_chunk.gd")
# Sample smooth routes once; all collision, navigation and rendering share them.
var PATHS: Array = []
const ROOMS = [Rect2(2700,6990,1200,920),Rect2(1490,5030,1520,1240),Rect2(2450,3740,1800,1220),Rect2(930,2570,1040,1260),Rect2(2660,1770,1380,1060),Rect2(2460,100,1280,940),Rect2(260,4660,780,780),Rect2(5720,4060,1060,1120),Rect2(4980,630,940,840),Rect2(4090,5240,1260,1260)]
var areas: Array[PackedVector2Array] = []
var area_bounds: Array[Rect2] = []
const AREA_CELL_SIZE := 512.0
var area_cells: Dictionary = {}
const COLLISION_CELL_SIZE := 32.0
var boundary_cells: Dictionary = {}
var interior_cells: Dictionary = {}
var edges: Array[Vector2] = []
var rubble: Array[Vector2] = []
var mesa_relics: Array[Dictionary] = []
var tile: Texture2D
var colony: Node2D
var ore_positions: Array[Vector2] = []

func curved(points: Array) -> Array:
	var result: Array = []
	for segment in range(0,points.size()-1,3):
		var a: Vector2 = points[segment]
		var b: Vector2 = points[segment+1]
		var c: Vector2 = points[segment+2]
		var d: Vector2 = points[segment+3]
		var samples := maxi(12,ceili((a.distance_to(b)+b.distance_to(c)+c.distance_to(d))/48))
		for step in samples:
			var t := float(step)/samples
			result.append(a.bezier_interpolate(b,c,d,t).snapped(Vector2(4,4)))
	result.append(points.back())
	return result

func add_area(polygon: PackedVector2Array) -> void:
	interior_cells.clear()
	areas.append(polygon)
	var bounds := Rect2(polygon[0],Vector2.ZERO)
	for point in polygon: bounds = bounds.expand(point)
	area_bounds.append(bounds)
	# Broad phase only: retain the authored polygons for the exact final test.
	var first := Vector2i((bounds.position/AREA_CELL_SIZE).floor())
	var last := Vector2i((bounds.end/AREA_CELL_SIZE).floor())
	for x in range(first.x,last.x+1):
		for y in range(first.y,last.y+1):
			var key := Vector2i(x,y)
			if not area_cells.has(key): area_cells[key] = []
			area_cells[key].append(areas.size()-1)
	# A cell with no polygon edge crossing has constant membership. Mark the
	# complete bounding box of every original edge, conservatively including
	# adjacent cells on boundaries; uncertain cells always use exact geometry.
	for index in polygon.size():
		var edge_bounds := Rect2(polygon[index],Vector2.ZERO).expand(polygon[(index+1)%polygon.size()]).grow(.01)
		var edge_first := Vector2i((edge_bounds.position/COLLISION_CELL_SIZE).floor())
		var edge_last := Vector2i((edge_bounds.end/COLLISION_CELL_SIZE).floor())
		for x in range(edge_first.x,edge_last.x+1):
			for y in range(edge_first.y,edge_last.y+1): boundary_cells[Vector2i(x,y)] = true

func _init() -> void:
	PATHS = [
		curved([Vector2(3300,7450),Vector2(2900,7100),Vector2(2350,6650),Vector2(2250,6050),Vector2(2100,5350),Vector2(2100,5350),Vector2(2680,4880),Vector2(3600,4460),Vector2(3600,4460),Vector2(3600,3820),Vector2(3930,3130),Vector2(3930,3130),Vector2(3500,2710),Vector2(3220,2070),Vector2(3220,2070),Vector2(3220,1660),Vector2(3160,1370),Vector2(3100,1150),Vector2(3100,570)]),
		curved([Vector2(3300,7450),Vector2(3950,7180),Vector2(4630,6500),Vector2(4720,5870),Vector2(4780,4880),Vector2(4780,4880),Vector2(4070,4530),Vector2(3850,4460),Vector2(3580,4390),Vector2(3350,4350)]),
		curved([Vector2(2680,4880),Vector2(2180,4540),Vector2(1530,4380),Vector2(1320,3790),Vector2(1180,3050),Vector2(1180,3050),Vector2(1740,2650),Vector2(2570,2520),Vector2(2570,2520),Vector2(3350,2300)]),
		curved([Vector2(2350,5500),Vector2(1840,5390),Vector2(1260,5650),Vector2(920,5380),Vector2(560,5090),Vector2(560,5090),Vector2(650,5050)]),
		curved([Vector2(3500,2710),Vector2(3810,2320),Vector2(4330,2100),Vector2(4650,1660),Vector2(5150,1280),Vector2(5150,1280),Vector2(5450,1050)]),
		curved([Vector2(4720,5870),Vector2(5350,5660),Vector2(5720,5390),Vector2(5940,5010),Vector2(6230,4710),Vector2(6230,4710),Vector2(6250,4620)])]
	for index in PATHS.size():
		for polygon in Geometry2D.offset_polyline(PackedVector2Array(PATHS[index]),[325,290,275,215,215,225][index],Geometry2D.JOIN_ROUND,Geometry2D.END_ROUND): add_area(polygon)
	for room: Rect2 in ROOMS:
		var polygon := PackedVector2Array()
		for index in 64:
			var angle := index*TAU/64
			var variation := 1+.025*sin(index*1.7+room.position.x)
			polygon.append((room.get_center()+Vector2(cos(angle),sin(angle))*room.size*.5*variation).snapped(Vector2(4,4)))
		add_area(polygon)
	# Cache only exposed edge segments: overlapping corridors remain seamless.
	for polygon in areas:
		for index in polygon.size():
			var a := polygon[index]
			var b := polygon[(index+1)%polygon.size()]
			var count := maxi(1,ceili(a.distance_to(b)/16))
			for step in count:
				var first := a.lerp(b,float(step)/count)
				var last := a.lerp(b,float(step+1)/count)
				var normal := (last-first).normalized().orthogonal()
				var midpoint := (first+last)*.5
				if contains(midpoint+normal*6) != contains(midpoint-normal*6):
					edges.append(first.snapped(Vector2(2,2)))
					edges.append(last.snapped(Vector2(2,2)))
	build_mesa_relics()
	for y in range(96,8000,96):
		for x in range(0,6900,96):
			var point := Vector2(x+posmod(x*7+y*3,91),y+posmod(x*3+y,77))
			var near_edge := terrain_blocked(point,100)
			if contains(point) and (near_edge or posmod(x+y,5) == 0): rubble.append(point.snapped(Vector2(4,4)))
	for index in range(0,edges.size(),30):
		var midpoint := (edges[index]+edges[index+1])*.5
		var normal := (edges[index+1]-edges[index]).normalized().orthogonal()
		for side in [-1,1]:
			var point: Vector2 = (midpoint+normal*92*side).snapped(Vector2(4,4))
			if not terrain_blocked(point,28):
				var crowded := false
				for existing in ore_positions:
					if existing.distance_to(point) < 100: crowded = true; break
				if not crowded: ore_positions.append(point)
	for center in [Vector2(6530,4700),Vector2(2680,5450),Vector2(5540,1260)]:
		for index in 10:
			var point: Vector2 = (center+Vector2.from_angle(index*TAU/10)*Vector2(120+posmod(index*71,100),100+posmod(index*43,100))).snapped(Vector2(4,4))
			if not terrain_blocked(point,28): ore_positions.append(point)

func contains(point: Vector2) -> bool:
	var key := Vector2i((point/COLLISION_CELL_SIZE).floor())
	if boundary_cells.has(key): return contains_exact(point)
	if not interior_cells.has(key):
		interior_cells[key] = contains_exact((Vector2(key)+Vector2.ONE*.5)*COLLISION_CELL_SIZE)
	return interior_cells[key]

func contains_exact(point: Vector2) -> bool:
	for index: int in area_cells.get(Vector2i((point/AREA_CELL_SIZE).floor()),[]):
		if area_bounds[index].has_point(point) and Geometry2D.is_point_in_polygon(point,areas[index]): return true
	return false

func build_mesa_relics() -> void:
	# Locate a few old survey and transport remains on the mesa above the canyon.
	# Their positions come from the actual smoothed cliff edge, so they stay outside
	# the playable route if the layout is adjusted later.
	var spacing := maxi(2,edges.size()/180)
	for edge_index in range(0,edges.size(),spacing):
		var first: Vector2 = edges[edge_index]
		var last: Vector2 = edges[edge_index+1]
		var tangent := (last-first).normalized()
		if tangent.is_zero_approx(): continue
		var normal := tangent.orthogonal()
		var midpoint := (first+last)*.5
		var outward := normal if not contains(midpoint+normal*12) else -normal
		var at := (midpoint+outward*190).snapped(Vector2(4,4))
		if Rect2(-300,-300,7600,8600).has_point(at) == false or contains(at): continue
		var crowded := false
		for relic in mesa_relics:
			if relic.position.distance_squared_to(at) < 1050.0*1050.0: crowded = true; break
		if crowded: continue
		mesa_relics.append({"position":at,"kind":posmod(mesa_relics.size(),4),"angle":tangent.angle()})
		if mesa_relics.size() >= 8: return

func terrain_blocked(point: Vector2, radius: float) -> bool:
	if not contains(point): return true
	if radius >= 0 and radius <= 24 and clear_interior_box(point,radius): return false
	for index in 8:
		if not contains(point+Vector2.from_angle(index*TAU/8)*radius): return true
	return false

func clear_interior_box(point: Vector2, radius: float) -> bool:
	var first := Vector2i(((point-Vector2.ONE*radius)/COLLISION_CELL_SIZE).floor())
	var last := Vector2i(((point+Vector2.ONE*radius)/COLLISION_CELL_SIZE).floor())
	for x in range(first.x,last.x+1):
		for y in range(first.y,last.y+1):
			var key := Vector2i(x,y)
			if boundary_cells.has(key): return false
			if not interior_cells.has(key): interior_cells[key] = contains_exact((Vector2(key)+Vector2.ONE*.5)*COLLISION_CELL_SIZE)
			if not interior_cells[key]: return false
	return true

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var source: Texture2D = Terrain.floor_texture()
	if source != null: tile = ImageTexture.create_from_image(source.get_image().get_region(Rect2i(0,0,32,32)))
	$Floor.hide()
	build_draw_chunks()
	colony = Colony.new()
	add_child(colony)
	for rect: Rect2 in colony.solid_rects():
		var core := ColorRect.new()
		core.position = rect.position
		core.size = rect.size
		core.mouse_filter = Control.MOUSE_FILTER_IGNORE
		core.color = Color.TRANSPARENT
		$Obstacles.add_child(core)
	queue_redraw()

func build_draw_chunks() -> void:
	var wall_parent := Node2D.new()
	wall_parent.name = "WallChunks"
	add_child(wall_parent)
	var walls := {}
	for index in range(0,edges.size(),2):
		var key := Vector2i((((edges[index]+edges[index+1])*.5)/512).floor())
		if not walls.has(key):
			var chunk := DrawChunk.new()
			chunk.position = Vector2(key)*512
			wall_parent.add_child(chunk)
			walls[key] = chunk
		walls[key].segments.append(edges[index]-walls[key].position)
		walls[key].segments.append(edges[index+1]-walls[key].position)
	var debris_parent := Node2D.new()
	debris_parent.name = "RubbleChunks"
	add_child(debris_parent)
	var batches := {}
	for index in rubble.size():
		var key := Vector2i((rubble[index]/512).floor())
		if not batches.has(key):
			var chunk := DrawChunk.new()
			chunk.position = Vector2(key)*512
			debris_parent.add_child(chunk)
			batches[key] = chunk
		batches[key].debris.append({"pos":rubble[index]-batches[key].position,"index":index})
	for chunk in walls.values()+batches.values(): chunk.finalize()
	var relic_parent := Node2D.new()
	relic_parent.name = "MesaRemains"
	add_child(relic_parent)
	for relic in mesa_relics:
		var prop = preload("res://scripts/expedition/canyon_remnant.gd").new()
		prop.position = relic.position
		prop.rotation = relic.angle
		prop.kind = relic.kind
		relic_parent.add_child(prop)

func apply_to(game: Node2D) -> void:
	super.apply_to(game)
	colony.font = game.font
	colony.queue_redraw()
	$Floor.hide()

func build_navigation(game: Node2D, grid: AStarGrid2D, clearance: float) -> void:
	grid.region = Rect2i(0,0,int(game.arena.size.x/64),int(game.arena.size.y/64))
	grid.cell_size = Vector2(64,64)
	grid.offset = game.arena.position+Vector2(32,32)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for x in grid.region.size.x:
		for y in grid.region.size.y:
			var cell := Vector2i(x,y)
			var point := grid.get_point_position(cell)
			var solid := terrain_blocked(point,clearance+12)
			for obstacle in game.obstacles:
				if obstacle.grow(clearance+12).has_point(point): solid = true
			grid.set_point_solid(cell,solid)

func nearest_open(point: Vector2, grid: AStarGrid2D) -> Vector2i:
	var cell := Vector2i(((point-grid.offset)/grid.cell_size).round()).clamp(grid.region.position,grid.region.end-Vector2i.ONE)
	for distance in 10:
		for x in range(-distance,distance+1):
			for y in range(-distance,distance+1):
				var candidate := cell+Vector2i(x,y)
				if grid.region.has_point(candidate) and not grid.is_point_solid(candidate): return candidate
	return super.nearest_open(point,grid)

func _draw() -> void:
	draw_rect(Rect2(-4096,-4096,16384,16384),Color("2b1829"))
	if tile != null:
		draw_texture_rect(tile,Rect2(-4096,-4096,16384,16384),true,Color(.72,.72,.72,1))
	# Exposed plateau around the ravine: nested, rounded strata make the area
	# outside the cliff read as a higher mesa instead of empty space.
	for layer in [{"distance":780.0,"color":Color("2b1829")},{"distance":480.0,"color":Color("3c1e2d")},{"distance":240.0,"color":Color("4b2535")}]:
		for polygon in areas:
			for shelf in Geometry2D.offset_polygon(polygon,layer.distance,Geometry2D.JOIN_ROUND):
				draw_colored_polygon(shelf,layer.color)
	for polygon in areas:
		draw_colored_polygon(polygon,Color("351c2a"))
		if tile != null:
			var uv := PackedVector2Array()
			for point in polygon: uv.append(point/64.0)
			draw_polygon(polygon,PackedColorArray([Color(.8,.8,.8)]),uv,tile)
