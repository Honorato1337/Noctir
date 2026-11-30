extends RefCounted
const GENERAL := ["ferrite","quartz"]
const PLANET := [["hematite","olivine"],["cryolite","azurite"],["fulgurite","magnetite"],["nexite","prism"],["frostcarbon","glacialite"]]
const NAMES := {"ferrite":"Ferrita","quartz":"Quartzo","hematite":"Hematita marciana","olivine":"Olivina vermelha","cryolite":"Criolita boreal","azurite":"Azurita de Netuno","fulgurite":"Fulgurita joviana","magnetite":"Magnetita de tormenta","nexite":"Nexita","prism":"Prisma do Nexo","frostcarbon":"Carbono gélido","glacialite":"Glacialita","scrap":"Sucata mecânica","biomass":"Fibra alienígena"}
const COLORS := {"ferrite":Color("909edd"),"quartz":Color("c1d9f2"),"hematite":Color("ed765e"),"olivine":Color("c2b577"),"cryolite":Color("a5e6ff"),"azurite":Color("539ec6"),"fulgurite":Color("dec08b"),"magnetite":Color("b0a3ff"),"nexite":Color("e4b5ff"),"prism":Color("a78dd1"),"frostcarbon":Color("7788a6"),"glacialite":Color("b3e6ed"),"scrap":Color("b08b6e"),"biomass":Color("81ad9b")}
static var icons: Dictionary = {}
static func ore_for(planet: int,index: int) -> String:
	return (GENERAL+PLANET[clampi(planet,0,4)])[posmod(index,4)]
static func yield_for(planet: int,difficulty: String,dungeon: bool = false) -> int:
	var factor: float = {"easy":.75,"medium":1.0,"hard":1.5}.get(difficulty,1.0)
	return maxi(1,roundi((2+clampi(planet,0,4))*factor*(2 if dungeon else 1)))
static func icon(key: String) -> Texture2D:
	if icons.has(key): return icons[key]
	var image := Image.create(24,24,false,Image.FORMAT_RGBA8)
	var color: Color = COLORS.get(key,Color("78fae6"))
	image.fill_rect(Rect2i(3,8,18,12),Color("12173d"))
	image.fill_rect(Rect2i(8,2,8,19),Color("12173d"))
	image.fill_rect(Rect2i(9,4,5,15),color)
	image.fill_rect(Rect2i(5,10,3,7),color.darkened(.2))
	image.fill_rect(Rect2i(16,10,3,7),color.lightened(.15))
	image.fill_rect(Rect2i(10,4,2,7),Color("c1d9f2"))
	if key in ["scrap","biomass","armor","scanner"]:
		image.fill(Color.TRANSPARENT)
		if key == "armor":
			image.fill_rect(Rect2i(2,4,20,7),Color("12173d")); image.fill_rect(Rect2i(5,8,14,14),Color("12173d")); image.fill_rect(Rect2i(7,5,10,14),Color("6b74b2")); image.fill_rect(Rect2i(8,6,8,4),Color("53a1ad")); image.fill_rect(Rect2i(3,5,4,4),Color("c1d9f2")); image.fill_rect(Rect2i(17,5,4,4),Color("c1d9f2"))
		elif key == "scanner":
			image.fill_rect(Rect2i(3,3,18,16),Color("12173d")); image.fill_rect(Rect2i(5,5,14,10),Color("53a1ad")); image.fill_rect(Rect2i(10,19,4,3),Color("6b74b2")); image.fill_rect(Rect2i(6,21,12,2),Color("c1d9f2")); image.fill_rect(Rect2i(7,9,8,2),Color("12173d"))
		elif key == "scrap":
			for at in [Vector2i(2,6),Vector2i(9,2),Vector2i(16,9),Vector2i(7,16)]: image.fill_rect(Rect2i(at,Vector2i(7,7)),Color("12173d")); image.fill_rect(Rect2i(at+Vector2i(1,1),Vector2i(4,4)),color)
		else:
			for row in 4: image.fill_rect(Rect2i(4+row%2*3,3+row*4,14,5),Color("12173d")); image.fill_rect(Rect2i(6+row%2*3,4+row*4,9,2),color)
	icons[key] = ImageTexture.create_from_image(image)
	return icons[key]
