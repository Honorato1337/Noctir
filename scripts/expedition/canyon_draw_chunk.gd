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
	# Fallback de borda rochosa no tom de Marte Classico quando nao ha Dual-Grid.
	for index in range(0,segments.size(),2): line(segments[index],segments[index+1],Color("130d18"),36)
	for index in range(0,segments.size(),2): line(segments[index],segments[index+1],Color("2f1826"),22)
	wall_mesh = take_mesh()
	for index in range(0,segments.size(),2): line(segments[index],segments[index+1],Color("6b2b2c"),10)
	for index in range(0,segments.size(),2): line(segments[index],segments[index+1],Color("b3523e"),4)
	edge_mesh = take_mesh()
	for item in debris:
		var point: Vector2 = item.pos
		var index: int = item.index
		if index % 3 == 0:
			var width := 12 + posmod(index, 3) * 4
			rectangle(Rect2(point, Vector2(width, 4)), Color("42222c"))
			rectangle(Rect2(point + Vector2(2, 0), Vector2(width - 4, 2)), Color("753b37"))
			rectangle(Rect2(point + Vector2(width + 4, 2), Vector2(4, 2)), Color("572c32"))
		else:
			rectangle(Rect2(point, Vector2(8, 4)), Color("361c26"))
			rectangle(Rect2(point + Vector2(10, 6), Vector2(4, 4)), Color("87453a"))
	debris_mesh = take_mesh()
	queue_redraw()
