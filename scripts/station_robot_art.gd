extends RefCounted

static func idle_pose(kind: int, clock: float) -> Dictionary:
	# Slow, staggered mechanical gestures. Feet and body anchors never move.
	return {"blink":fposmod(clock+kind*1.6,5.8) > 5.55,"gesture":int(round(sin(clock*(1.1+kind*.15))))}

static func draw(canvas: CanvasItem, at: Vector2, kind: int, accent: Color, clock: float = 0) -> void:
	canvas.draw_set_transform(at,0,Vector2(2,2))
	var dark := Color("151c2c")
	var metal := Color("aeb7d0")
	var pose := idle_pose(kind,clock)
	var gesture: int = pose.gesture
	if kind == 0:
		# Broad shoulders, braided copper beard, apron, hammer: a robot smith.
		canvas.draw_rect(Rect2(-19,5,38,23),dark)
		canvas.draw_rect(Rect2(-17,7,34,18),metal)
		canvas.draw_rect(Rect2(-10,-13,20,19),dark)
		canvas.draw_rect(Rect2(-8,-11,16,13),metal)
		canvas.draw_rect(Rect2(-7,-8,14,4),accent)
		if pose.blink: canvas.draw_rect(Rect2(-7,-7,14,2),metal)
		for i in 5: canvas.draw_rect(Rect2(-8+i*3,0,3,10-abs(i-2)*2),Color("b08b6e"))
		canvas.draw_rect(Rect2(-10,10,20,22),Color("665951"))
		canvas.draw_rect(Rect2(-12,30,9,6),dark)
		canvas.draw_rect(Rect2(3,30,9,6),dark)
		canvas.draw_line(Vector2(17,12),Vector2(25,2+gesture),metal,5)
		canvas.draw_rect(Rect2(19,-4+gesture,16,7),Color("616c80"))
	elif kind == 1:
		canvas.draw_rect(Rect2(-12,-12,24,20),dark)
		canvas.draw_rect(Rect2(-10,-10,20,16),metal)
		canvas.draw_rect(Rect2(-8,-7,16,6),accent)
		if pose.blink: canvas.draw_rect(Rect2(-8,-5,16,2),metal)
		canvas.draw_rect(Rect2(-8,8,16,22),metal)
		canvas.draw_rect(Rect2(-5,12,10,10),Color("51506e"))
		canvas.draw_rect(Rect2(-3,30,6,7),dark)
		canvas.draw_rect(Rect2(12,12,13,16),Color("797088"))
		canvas.draw_line(Vector2(0,-12),Vector2(gesture,-22),metal,2)
		canvas.draw_rect(Rect2(-3+gesture,-24,6,4),accent)
	else:
		# Straw-colored hat, vest, serving cup and pandeiro; visibly mechanical.
		canvas.draw_rect(Rect2(-13,-13,26,6),dark)
		canvas.draw_rect(Rect2(-9,-21,18,10),Color("c7ab78"))
		canvas.draw_rect(Rect2(-17,-13,34,4),Color("e2c999"))
		canvas.draw_rect(Rect2(-10,-7,20,15),metal)
		canvas.draw_rect(Rect2(-7,-4,5,4),accent)
		canvas.draw_rect(Rect2(2,-4,5,4),accent)
		if pose.blink:
			canvas.draw_rect(Rect2(-7,-3,5,2),metal)
			canvas.draw_rect(Rect2(2,-3,5,2),metal)
		canvas.draw_rect(Rect2(-3,3,6,2),dark)
		canvas.draw_rect(Rect2(-15,9,30,23),dark)
		canvas.draw_rect(Rect2(-12,11,24,18),Color("c7ba9d"))
		canvas.draw_rect(Rect2(-12,11,5,19),Color("7d806e"))
		canvas.draw_rect(Rect2(7,11,5,19),Color("7d806e"))
		canvas.draw_line(Vector2(-13,14),Vector2(-22,7+gesture),metal,4)
		canvas.draw_rect(Rect2(-27,gesture,9,9),accent)
		canvas.draw_arc(Vector2(23,17),9,0,TAU,8,Color("d6b47a"),3)
		canvas.draw_rect(Rect2(-10,31,7,5),dark)
		canvas.draw_rect(Rect2(3,31,7,5),dark)
	canvas.draw_set_transform(Vector2.ZERO)
