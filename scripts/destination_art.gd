extends RefCounted

# Small deterministic pixel illustrations, generated once when opening the map.
static func portrait(index: int) -> Texture2D:
	var img := Image.create(128,88,false,Image.FORMAT_RGBA8)
	img.fill(Color("0d1525"))
	var colors := [Color("bc7656"),Color("4f8faa"),Color("ba9c9b"),Color("9e79b6")]
	for i in 45:
		img.set_pixel(posmod(i*43+7,128),posmod(i*29+11,88),Color("657389"))
	var center := Vector2(64,43)
	for y in range(12,76):
		for x in range(32,96):
			var p := Vector2(x,y)-center
			if p.length() > 30: continue
			var band := sin(y*0.39+sin(x*0.12)*2) * 0.10
			var light := clampf(0.82-p.x*0.012-p.y*0.005+band,0.25,1.1)
			var c: Color = colors[index]*light
			if index == 0 and (Vector2(x,y).distance_to(Vector2(53,33)) < 6 or Vector2(x,y).distance_to(Vector2(72,58)) < 9): c = c.darkened(0.23)
			if index == 1 and y%13 < 3: c = c.lightened(0.13)
			if index == 2 and Vector2(x,y).distance_to(Vector2(75,52)) < 7: c = Color("9b6e70")*light
			if index == 3 and (absi(x-64)+absi(y-43))%15 < 3: c = Color("d0b7df")*light
			c.a = 1
			img.set_pixel(x,y,c)
	if index == 3:
		for x in range(14,114):
			var y := 58-int((x-14)*0.24)
			img.fill_rect(Rect2i(x,y,2,2),Color("d4acd8"))
	return ImageTexture.create_from_image(img)
