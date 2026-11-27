extends RefCounted

# Small deterministic pixel illustrations, generated once when opening the map.
const COLORS := {"mars": Color("bc7656"), "neptune": Color("4f8faa"), "jupiter": Color("ba9c9b"), "nexo": Color("9e79b6")}

static func portrait(planet: String) -> Texture2D:
	var img := Image.create(128,88,false,Image.FORMAT_RGBA8)
	img.fill(Color("0d1525"))
	for i in 45:
		img.set_pixel(posmod(i*43+7,128),posmod(i*29+11,88),Color("657389"))
	var center := Vector2(64,43)
	for y in range(12,76):
		for x in range(32,96):
			var p := Vector2(x,y)-center
			if p.length() > 30: continue
			var band := sin(y*0.39+sin(x*0.12)*2) * 0.10
			var light := clampf(0.82-p.x*0.012-p.y*0.005+band,0.25,1.1)
			var c: Color = COLORS[planet]*light
			if planet == "mars" and (Vector2(x,y).distance_to(Vector2(53,33)) < 6 or Vector2(x,y).distance_to(Vector2(72,58)) < 9): c = c.darkened(0.23)
			if planet == "neptune" and y%13 < 3: c = c.lightened(0.13)
			if planet == "jupiter" and Vector2(x,y).distance_to(Vector2(75,52)) < 7: c = Color("9b6e70")*light
			if planet == "nexo" and (absi(x-64)+absi(y-43))%15 < 3: c = Color("d0b7df")*light
			c.a = 1
			img.set_pixel(x,y,c)
	if planet == "nexo":
		for x in range(14,114):
			var y := 58-int((x-14)*0.24)
			img.fill_rect(Rect2i(x,y,2,2),Color("d4acd8"))
	return ImageTexture.create_from_image(img)
