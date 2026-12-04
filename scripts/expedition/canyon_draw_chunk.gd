@tool
extends Node2D
const Terrain = preload("res://scripts/world/planet_terrain.gd")
var segments := PackedVector2Array()
var debris: Array[Dictionary] = []
var wall_mesh: ArrayMesh
var edge_mesh: ArrayMesh
var debris_mesh: ArrayMesh
var vertices := PackedVector3Array()
var colors := PackedColorArray()
func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
func _draw() -> void:
	for mesh in [wall_mesh,edge_mesh,debris_mesh]:
		if mesh != null: draw_mesh(mesh,null)

func triangle(a: Vector2,b: Vector2,c: Vector2,color: Color) -> void:
	for point in [a,b,c]: vertices.append(Vector3(point.x,point.y,0)); colors.append(color)
func line(a: Vector2,b: Vector2,color: Color,width: float) -> void:
	var side := (b-a).normalized().orthogonal()*width*.5
	triangle(a-side,a+side,b+side,color)
	triangle(a-side,b+side,b-side,color)
func rectangle(rect: Rect2,color: Color) -> void:
	triangle(rect.position,Vector2(rect.end.x,rect.position.y),rect.end,color)
	triangle(rect.position,rect.end,Vector2(rect.position.x,rect.end.y),color)
func take_mesh() -> ArrayMesh:
	if vertices.is_empty(): return null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	vertices = PackedVector3Array()
	colors = PackedColorArray()
	return mesh
func finalize() -> void:
	# Borda incandescente estilo lava/brasa do print de referencia em 4 camadas.
	for index in range(0,segments.size(),2): line(segments[index],segments[index+1],Color("140a14"),40)
	for index in range(0,segments.size(),2): line(segments[index],segments[index+1],Color("4a1c28"),26)
	wall_mesh = take_mesh()
	for index in range(0,segments.size(),2): line(segments[index],segments[index+1],Color("d9451e"),12)
	for index in range(0,segments.size(),2): line(segments[index],segments[index+1],Color("ff9d2e"),4)
	edge_mesh = take_mesh()
	for item in debris:
		var point: Vector2 = item.pos
		var index: int = item.index
		if index%3 == 0:
			var palette: Array = Terrain.PixelArt.FLOOR_PALETTES[0]
			var width := 16+posmod(index,3)*4
			var polygon := PackedVector2Array([point,point+Vector2(4,-4),point+Vector2(width-4,-4),point+Vector2(width,0),point+Vector2(width-4,4),point+Vector2(4,4)])
			var indices := Geometry2D.triangulate_polygon(polygon)
			for vertex in range(0,indices.size(),3): triangle(polygon[indices[vertex]],polygon[indices[vertex+1]],polygon[indices[vertex+2]],palette[2])
			line(point+Vector2(5,-3),point+Vector2(width-5,-3),palette[4],2)
			rectangle(Rect2(point+Vector2(width+4,2),Vector2(4,2)),palette[2])
		else:
			line(point,point+Vector2(24,12),Color("4b2535"),4)
			rectangle(Rect2(point+Vector2(16,16),Vector2(8,4)),Color("b23c40"))
	debris_mesh = take_mesh()
	queue_redraw()
