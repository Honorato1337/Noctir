extends Control

const I18n = preload("res://scripts/core/i18n.gd")
const Vfx = preload("res://scripts/combat/pixel_effects.gd")
const TITLE_FONT := preload("res://fonts/interface_title.tres")
const ROVER_TEX := preload("res://assets/optimized/travel_rover.png")
const ROCKET_TEX := preload("res://assets/optimized/travel_rocket.png")
const MESA_BUILDINGS_TEX := preload("res://assets/environment/expedition/mesa_buildings_96x96.png")
const DECOR_PROPS_TEX := preload("res://assets/environment/planet_tiles/decor_props_32x32.png")

const SECTOR_THEMES := {
	0: {
		"sky_top": Color("130c1c"),
		"sky_mid": Color("2a1426"),
		"horizon": Color("6b292c"),
		"ridge": Color("3d1b22"),
		"ground": Color("542423"),
		"road": Color("35171b"),
		"road_edge": Color("7d3b32"),
		"dust": Color("e29370"),
		"accent": Color("ff9e6e"),
	},
	1: {
		"sky_top": Color("090f24"),
		"sky_mid": Color("152142"),
		"horizon": Color("283e68"),
		"ridge": Color("1c294a"),
		"ground": Color("233052"),
		"road": Color("171f38"),
		"road_edge": Color("475d8c"),
		"dust": Color("8ac6ff"),
		"accent": Color("7ef2ff"),
	},
	2: {
		"sky_top": Color("071022"),
		"sky_mid": Color("0e213d"),
		"horizon": Color("1c4261"),
		"ridge": Color("132d45"),
		"ground": Color("15324b"),
		"road": Color("0e2236"),
		"road_edge": Color("356c8f"),
		"dust": Color("93ecff"),
		"accent": Color("7ef2ff"),
	},
	3: {
		"sky_top": Color("090717"),
		"sky_mid": Color("181036"),
		"horizon": Color("361e5e"),
		"ridge": Color("241545"),
		"ground": Color("1d1338"),
		"road": Color("130d29"),
		"road_edge": Color("583d8f"),
		"dust": Color("d59cff"),
		"accent": Color("c19bff"),
	},
}

var game: Node2D


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(_delta: float) -> void:
	queue_redraw()


func centered_text(font: Font, text: String, y: float, font_size: int, color: Color) -> void:
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, Vector2((size.x - width) * 0.5, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _theme_for(sector: int) -> Dictionary:
	return SECTOR_THEMES.get(clampi(sector, 0, 3), SECTOR_THEMES[0])


func _draw_planet_globe(center: Vector2, radius: float, base_color: Color, has_rings: bool, seed_val: int) -> void:
	draw_circle(center, radius + 12.0, Color(base_color.lightened(0.35), 0.14))
	draw_circle(center, radius + 5.0, Color(base_color.lightened(0.25), 0.24))
	draw_circle(center, radius, base_color.darkened(0.32))
	draw_circle(center + Vector2(-radius * 0.14, -radius * 0.14), radius * 0.88, base_color)
	draw_circle(center + Vector2(-radius * 0.26, -radius * 0.26), radius * 0.56, base_color.lightened(0.18))
	# Faixas sutis horizontais no planeta (em coordenadas proporcionais ao disco)
	for i in 3:
		var band_y := (float(i) - 1.0) * radius * 0.34
		var half_w := sqrt(maxf(0.0, radius * radius - band_y * band_y)) * 0.85
		if half_w > 8.0:
			draw_rect(Rect2(center.x - half_w, center.y + band_y - 3.0, half_w * 2.0, 5.0), base_color.darkened(0.18 if i % 2 == 0 else -0.10))
	# Pequenas crateras/detalhes
	for c_i in 3:
		var cx := center.x + float(((seed_val + c_i * 37) % 40) - 22) * (radius / 64.0)
		var cy := center.y + float(((seed_val + c_i * 53) % 40) - 20) * (radius / 64.0)
		draw_circle(Vector2(cx, cy), maxf(3.0, radius * 0.09), Color(base_color.darkened(0.4), 0.55))
	draw_arc(center, radius, 0.0, TAU, 48, Color("0d0e1a"), 2.0)
	if has_rings:
		draw_arc(center, radius * 1.45, -0.22, PI + 0.22, 36, Color("e8b86d", 0.55), 3.0)
		draw_arc(center, radius * 1.62, -0.18, PI + 0.18, 36, Color("7ef2ff", 0.32), 2.0)


func draw_rover_trip(progress: float) -> void:
	var sector: int = game.get_node("Arena").sector_index
	var th := _theme_for(sector)
	var horizon_y := size.y * 0.45

	# Céu estrelado com gradiente em bandas
	draw_rect(Rect2(0.0, 0.0, size.x, size.y), th.sky_top)
	draw_rect(Rect2(0.0, horizon_y * 0.38, size.x, horizon_y * 0.36), th.sky_mid)
	draw_rect(Rect2(0.0, horizon_y * 0.72, size.x, horizon_y * 0.32), th.horizon)

	for i in 48:
		var sx := fposmod(float(i) * 167.0 - progress * 24.0, size.x)
		var sy := fposmod(float(i) * 59.0, horizon_y * 0.72)
		var twinkle := 0.45 + 0.45 * sin(game.travel_clock * 4.5 + float(i))
		draw_rect(Rect2(Vector2(sx, sy).snapped(Vector2(2, 2)), Vector2(2, 2)), Color(0.82, 0.91, 1.0, twinkle))

	# Lua/planeta distante no horizonte
	_draw_planet_globe(Vector2(size.x * 0.78 - progress * 35.0, horizon_y * 0.44), 38.0, game.planet().accent, sector == 1, sector * 19 + 3)

	# Silhueta de montanhas/mesas em parallax lento
	var ridge_poly := PackedVector2Array([Vector2(0.0, horizon_y + 12.0)])
	var segs := 28
	for s in range(segs + 1):
		var rx := float(s) * (size.x / float(segs))
		var world_x := rx + progress * 90.0
		var rh := 22.0 + 28.0 * absf(sin(world_x * 0.0085 + float(sector))) + 12.0 * cos(world_x * 0.023)
		ridge_poly.append(Vector2(rx, horizon_y - rh))
	ridge_poly.append(Vector2(size.x, horizon_y + 12.0))
	draw_colored_polygon(ridge_poly, th.ridge)

	# Solo planetário + construções transparentes (zero quadros opacos)
	draw_rect(Rect2(0.0, horizon_y, size.x, size.y - horizon_y), th.ground)
	draw_rect(Rect2(0.0, horizon_y, size.x, 4.0), th.road_edge)

	for b in 4:
		var bx := fposmod(float(b) * 340.0 - progress * 170.0 + 120.0, size.x + 220.0) - 110.0
		var by := horizon_y - 54.0
		var col := posmod(sector + b, 4)
		draw_texture_rect_region(MESA_BUILDINGS_TEX, Rect2(bx, by, 96.0, 96.0), Rect2(col * 96, 0, 96, 96), Color(0.78, 0.78, 0.88, 0.78))

	# Pista de rolagem texturizada + marcadores luminosos
	var road_top := size.y * 0.56
	var road_h := 76.0
	draw_rect(Rect2(0.0, road_top, size.x, road_h), th.road)
	draw_rect(Rect2(0.0, road_top, size.x, 3.0), th.road_edge)
	draw_rect(Rect2(0.0, road_top + road_h - 3.0, size.x, 3.0), th.road_edge)

	for i in 18:
		var px := fposmod(float(i) * 96.0 - progress * 360.0, size.x + 96.0) - 48.0
		draw_rect(Rect2(px, road_top + road_h * 0.5 - 2.0, 28.0, 4.0), Color(th.accent, 0.35))
		if i % 3 == 0:
			var prop_x := posmod(i + sector, 5)
			var prop_y := 1 if (i % 2 == 0) else 2
			draw_texture_rect_region(DECOR_PROPS_TEX, Rect2(px, horizon_y + 10.0, 32.0, 32.0), Rect2(prop_x * 32, prop_y * 32, 32, 32), Color(0.9, 0.92, 1.0, 0.9))

	# Rastros + sombra + farol + novo Rover em proporção nítida
	var vehicle := Vector2(lerpf(-100.0, size.x + 100.0, smoothstep(0.0, 1.0, progress)), road_top + 22.0)
	for x in range(0, int(clampf(vehicle.x - 42.0, 0.0, size.x)), 16):
		draw_rect(Rect2(float(x), road_top + 48.0, 9.0, 2.0), Color(0.03, 0.04, 0.08, 0.48))
		draw_rect(Rect2(float(x), road_top + 56.0, 9.0, 2.0), Color(0.03, 0.04, 0.08, 0.48))

	draw_rect(Rect2(vehicle + Vector2(-58.0, 32.0), Vector2(116.0, 14.0)), Color(0.02, 0.03, 0.06, 0.55))
	var beam := PackedVector2Array([
		vehicle + Vector2(64.0, -4.0),
		vehicle + Vector2(210.0, -28.0),
		vehicle + Vector2(210.0, 34.0),
		vehicle + Vector2(64.0, 14.0),
	])
	draw_colored_polygon(beam, Color(0.50, 0.95, 1.0, 0.14))

	for i in 7:
		var off := Vector2(-72.0 - float(i) * 14.0, 22.0 + sin(float(i) * 1.7 + progress * 14.0) * 6.0)
		Vfx.draw_particle(self, vehicle + off, Vector2.ONE * 26.0, 1, (i + int(game.travel_clock * 10.0)) % 4, Color(th.dust, (1.0 - float(i) / 7.0) * 0.72))

	var r_frame := int(game.travel_clock * 12.0) % 2
	draw_texture_rect_region(ROVER_TEX, Rect2(vehicle - Vector2(80.0, 60.0), Vector2(160.0, 120.0)), Rect2(r_frame * 64, 0, 64, 48), Color.WHITE)


func draw_rocket_trip(progress: float) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("060917"))
	# Faixa de nebulosa suave no espaço
	draw_rect(Rect2(0.0, size.y * 0.22, size.x, size.y * 0.48), Color(0.14, 0.10, 0.30, 0.24))
	draw_rect(Rect2(0.0, size.y * 0.32, size.x, size.y * 0.24), Color(0.08, 0.25, 0.42, 0.22))

	# Estrelas + riscos de velocidade em parallax
	for i in 80:
		var px := fposmod(float(i) * 173.0, size.x)
		var py := fposmod(float(i) * 97.0 + progress * (220.0 + float(i % 3) * 140.0), size.y)
		var col := Color("7ef2ff") if i % 7 == 0 else (Color("c1d9f2") if i % 3 == 0 else Color("6b74b2"))
		var h_streak := 10.0 if i % 4 == 0 else 4.0
		draw_rect(Rect2(Vector2(px, py).snapped(Vector2(2, 2)), Vector2(2.0, h_streak)), col)

	var from_sector: int = clampi(game.room / game.ARENAS_PER_PLANET, 0, 3)
	var destination: int = mini(game.room + 1, game.total_rooms() - 1)
	var to_sector: int = clampi(destination / game.ARENAS_PER_PLANET, 0, 3)

	var origin_center := Vector2(168.0, size.y - 84.0 + progress * 170.0)
	_draw_planet_globe(origin_center, 86.0, game.planet().floor.lightened(0.24), from_sector == 1 or from_sector == 3, from_sector * 29 + 5)

	var target_color: Color = game.Planets.DATA[destination / game.ARENAS_PER_PLANET].floor.lightened(0.28)
	var dest_center := Vector2(size.x - 168.0, 92.0 + progress * 54.0)
	_draw_planet_globe(dest_center, 62.0, target_color, to_sector == 1 or to_sector == 3, to_sector * 31 + 11)

	var rocket := rocket_position(progress)
	draw_circle(rocket + Vector2(0.0, 56.0), 34.0, Color(0.49, 0.95, 1.0, 0.20))
	for i in 10:
		var spread_x := sin(float(i) * 2.3 + game.travel_clock * 12.0) * 7.0
		Vfx.draw_particle(self, rocket + Vector2(spread_x, 66.0 + float(i) * 11.0), Vector2.ONE * 28.0, 3, (int(game.travel_clock * 12.0) + i) % 4, Color(1.0, 1.0, 1.0, (1.0 - float(i) / 10.0) * 0.78))

	var k_frame := int(game.travel_clock * 12.0) % 2
	draw_texture_rect_region(ROCKET_TEX, Rect2(rocket - Vector2(64.0, 64.0), Vector2(128.0, 128.0)), Rect2(k_frame * 64, 0, 64, 64), Color.WHITE)


func _draw() -> void:
	if not is_instance_valid(game):
		return
	var progress: float = clampf(game.travel_clock / game.TRAVEL_DURATION, 0.0, 1.0)
	if game.travel_kind == "rover":
		draw_rover_trip(progress)
	else:
		draw_rocket_trip(progress)

	# Cabeçalho emoldurado
	var header_rect := Rect2(size.x * 0.5 - 320.0, 38.0, 640.0, 112.0)
	draw_rect(header_rect, Color(0.025, 0.035, 0.075, 0.90))
	draw_rect(header_rect, Color("4b648f"), false, 2.0)
	var planet_title := I18n.t(game.planet().name)
	var title_text: String = I18n.t("TRAVESSIA DE ") + planet_title if game.travel_kind == "rover" else I18n.t("EM ÓRBITA")
	centered_text(TITLE_FONT, title_text, 90.0, 32, Color("8bd7ca"))

	var destination: int = mini(game.room + 1, game.total_rooms() - 1)
	var route: String = I18n.tf("ROVER / ARENA %02d > %02d", [game.room + 1, destination + 1])
	if game.travel_kind == "rocket":
		route = I18n.tf("%s > %s / FOGUETE", [planet_title, I18n.t(game.Planets.DATA[destination / game.ARENAS_PER_PLANET].name)])
	if game.room == game.total_rooms() - 1:
		route = I18n.t("EXPEDIÇÃO CONCLUÍDA / RETORNO À ÓRBITA")
	centered_text(game.font, route, 130.0, 22, Color("909edd"))

	# Rodapé e barra de progresso
	var bar := Rect2(Vector2(size.x * 0.5 - 200.0, size.y - 102.0), Vector2(400.0, 10.0))
	var footer_rect := Rect2(bar.position - Vector2(20.0, 16.0), Vector2(440.0, 80.0))
	draw_rect(footer_rect, Color(0.025, 0.035, 0.075, 0.92))
	draw_rect(footer_rect, Color("4b648f"), false, 2.0)
	draw_rect(bar, Color("12173d"))
	draw_rect(Rect2(bar.position, Vector2(floorf(bar.size.x * progress / 4.0) * 4.0, bar.size.y)), Color("8bd7ca"))
	centered_text(game.font, I18n.t("PERCURSO TERRESTRE" if game.travel_kind == "rover" else "TRANSFERÊNCIA ORBITAL"), size.y - 54.0, 22, Color("c1d9f2"))


func rocket_position(progress: float) -> Vector2:
	# Ignite in view, then accelerate upward without jumping at the first frame.
	var ascent := clampf((progress - 0.18) / 0.82, 0.0, 1.0)
	return Vector2(size.x * 0.5, lerpf(size.y * 0.64, -180.0, ascent * ascent))
