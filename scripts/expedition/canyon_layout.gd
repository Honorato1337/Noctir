@tool
extends "res://scripts/world/arena_layout.gd"
const Terrain = preload("res://scripts/world/planet_terrain.gd")
const OUTLINE = [Vector2(160,1050),Vector2(120,780),Vector2(230,490),Vector2(450,290),Vector2(760,170),Vector2(1080,120),Vector2(1380,180),Vector2(1640,310),Vector2(1880,230),Vector2(2230,160),Vector2(2510,260),Vector2(2760,450),Vector2(2940,740),Vector2(3020,1020),Vector2(2920,1280),Vector2(2700,1540),Vector2(2390,1710),Vector2(2040,1750),Vector2(1800,1660),Vector2(1530,1750),Vector2(1190,1820),Vector2(850,1730),Vector2(560,1620),Vector2(320,1360)]
const RIDGES = [
 [Vector2(820,810),Vector2(930,660),Vector2(1200,620),Vector2(1430,750),Vector2(1490,970),Vector2(1360,1170),Vector2(1110,1200),Vector2(900,1070)],
 [Vector2(1760,420),Vector2(1930,350),Vector2(2140,460),Vector2(2180,650),Vector2(2020,800),Vector2(1790,730),Vector2(1700,560)],
 [Vector2(1660,1350),Vector2(1850,1220),Vector2(2070,1280),Vector2(2180,1450),Vector2(2030,1570),Vector2(1780,1550)],
 [Vector2(2480,650),Vector2(2680,540),Vector2(2900,680),Vector2(2980,940),Vector2(2940,1260),Vector2(2720,1440),Vector2(2480,1320),Vector2(2480,1130),Vector2(2600,1240),Vector2(2780,1240),Vector2(2860,1140),Vector2(2880,920),Vector2(2780,780),Vector2(2600,780),Vector2(2480,880)]
]
var outer := smooth(OUTLINE)
var ridges: Array[PackedVector2Array] = []
var ridge_bounds: Array[Rect2] = []
var tile: Texture2D
static func smooth(points: Array) -> PackedVector2Array:
 var result := PackedVector2Array(points)
 for iteration in 2:
  var next := PackedVector2Array()
  for index in result.size():
   var a := result[index]
   var b := result[(index+1)%result.size()]
   next.append((a*.75+b*.25).snapped(Vector2(4,4)))
   next.append((a*.25+b*.75).snapped(Vector2(4,4)))
  result = next
 return result
func _init() -> void:
 for points: Array in RIDGES:
  var polygon := PackedVector2Array(points) if ridges.size() == 3 else smooth(points)
  ridges.append(polygon)
  var bounds := Rect2(polygon[0],Vector2.ZERO)
  for point in polygon: bounds = bounds.expand(point)
  ridge_bounds.append(bounds)
func _ready() -> void:
 texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
 texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
 var source: Texture2D = Terrain.floor_texture()
 if source != null: tile = ImageTexture.create_from_image(source.get_image().get_region(Rect2i(0,0,32,32)))
 $Floor.hide()
 queue_redraw()
func apply_to(game: Node2D) -> void:
 super.apply_to(game)
 $Floor.hide()
func near_edge(point: Vector2, polygon: PackedVector2Array, radius: float) -> bool:
 for index in polygon.size():
  var a := polygon[index]
  var b := polygon[(index+1)%polygon.size()]
  if not Rect2(a,Vector2.ZERO).expand(b).grow(radius).has_point(point): continue
  if Geometry2D.get_closest_point_to_segment(point,a,b).distance_squared_to(point) < radius*radius: return true
 return false
func terrain_blocked(point: Vector2, radius: float) -> bool:
 if not Geometry2D.is_point_in_polygon(point,outer): return true
 if not Rect2(500,450,1800,950).grow(-radius).has_point(point) and near_edge(point,outer,radius): return true
 for index in ridges.size():
  if not ridge_bounds[index].grow(radius).has_point(point): continue
  if Geometry2D.is_point_in_polygon(point,ridges[index]) or near_edge(point,ridges[index],radius): return true
 return false
func build_navigation(game: Node2D, grid: AStarGrid2D, clearance: float) -> void:
 super.build_navigation(game,grid,clearance)
 for x in grid.region.size.x:
  for y in grid.region.size.y:
   var cell := Vector2i(x,y)
   if not grid.is_point_solid(cell) and terrain_blocked(grid.get_point_position(cell),clearance+8): grid.set_point_solid(cell,true)
func cliff(polygon: PackedVector2Array) -> void:
 draw_colored_polygon(polygon,Color("12173d"))
 var raised := PackedVector2Array()
 for point in polygon: raised.append(point-Vector2(0,32))
 draw_colored_polygon(raised,Color("721c2f"))
 # Sedimentary bands keep temporary cliff tops readable as canyon rock.
 var low := raised[0].y
 var high := low
 for point in raised:
  low = minf(low,point.y)
  high = maxf(high,point.y)
 for y in range(int(low)+20,int(high),28):
  var crossings: Array[float] = []
  for index in raised.size():
   var a := raised[index]
   var b := raised[(index+1)%raised.size()]
   if (a.y <= y and b.y > y) or (b.y <= y and a.y > y): crossings.append(a.x+(y-a.y)*(b.x-a.x)/(b.y-a.y))
  crossings.sort()
  for index in range(0,crossings.size()-1,2):
   if crossings[index+1]-crossings[index] > 24:
    draw_line(Vector2(crossings[index]+8,y).snapped(Vector2(4,4)),Vector2(crossings[index+1]-8,y).snapped(Vector2(4,4)),Color("b23c40"),6)
 draw_polyline(raised+PackedVector2Array([raised[0]]),Color("b23c40"),8)
 for index in range(0,polygon.size(),4):
  var at := polygon[index]
  draw_line(at-Vector2(0,28),at-Vector2(0,8),Color("4b2535"),4)
func _draw() -> void:
 draw_rect(Rect2(-200,-200,3600,2400),Color("12173d"))
 for rim in Geometry2D.offset_polygon(outer,56): draw_colored_polygon(rim,Color("721c2f"))
 draw_colored_polygon(outer,Color("351c2a"))
 if tile != null:
  var uv := PackedVector2Array()
  for point in outer: uv.append(point/64.0)
  draw_polygon(outer,PackedColorArray([Color(.8,.8,.8)]),uv,tile)
 draw_polyline(outer+PackedVector2Array([outer[0]]),Color("b23c40"),12)
 for ridge in ridges: cliff(ridge)
 for index in range(0,outer.size(),8): Terrain.draw_rock(self,Rect2(outer[index]-Vector2(24,28),Vector2(48,48)),0,index%2)
