extends RefCounted
const GENERAL := ["ferrite","quartz"]
const PLANET := [["hematite","olivine"],["cryolite","azurite"],["fulgurite","magnetite"],["nexite","prism"],["frostcarbon","glacialite"]]
const NAMES := {"ferrite":"Ferrita","quartz":"Quartzo","hematite":"Hematita marciana","olivine":"Olivina vermelha","cryolite":"Criolita boreal","azurite":"Azurita de Netuno","fulgurite":"Fulgurita joviana","magnetite":"Magnetita de tormenta","nexite":"Nexita","prism":"Prisma do Nexo","frostcarbon":"Carbono gélido","glacialite":"Glacialita","scrap":"Sucata mecânica","biomass":"Fibra alienígena"}
const COLORS := {"ferrite":Color("909edd"),"quartz":Color("c1d9f2"),"hematite":Color("ed765e"),"olivine":Color("c2b577"),"cryolite":Color("a5e6ff"),"azurite":Color("539ec6"),"fulgurite":Color("dec08b"),"magnetite":Color("b0a3ff"),"nexite":Color("e4b5ff"),"prism":Color("a78dd1"),"frostcarbon":Color("7788a6"),"glacialite":Color("b3e6ed"),"scrap":Color("b08b6e"),"biomass":Color("81ad9b")}
const ICON_FILES := {
	"ferrite": preload("res://assets/items/resources/ferrite.png"),
	"quartz": preload("res://assets/items/resources/quartz.png"),
	"hematite": preload("res://assets/items/resources/hematite.png"),
	"olivine": preload("res://assets/items/resources/olivine.png"),
	"cryolite": preload("res://assets/items/resources/cryolite.png"),
	"azurite": preload("res://assets/items/resources/azurite.png"),
	"fulgurite": preload("res://assets/items/resources/fulgurite.png"),
	"magnetite": preload("res://assets/items/resources/magnetite.png"),
	"nexite": preload("res://assets/items/resources/nexite.png"),
	"prism": preload("res://assets/items/resources/prism.png"),
	"frostcarbon": preload("res://assets/items/resources/frostcarbon.png"),
	"glacialite": preload("res://assets/items/resources/glacialite.png"),
	"scrap": preload("res://assets/items/resources/scrap.png"),
	"biomass": preload("res://assets/items/resources/biomass.png"),
	"armor": preload("res://assets/items/resources/armor.png"),
	"scanner": preload("res://assets/items/resources/scanner.png"),
}

static func ore_for(planet: int,index: int) -> String:
	return (GENERAL+PLANET[clampi(planet,0,4)])[posmod(index,4)]

static func yield_for(planet: int,difficulty: String,dungeon: bool = false) -> int:
	var factor: float = {"easy":.75,"medium":1.0,"hard":1.5}.get(difficulty,1.0)
	return maxi(1,roundi((2+clampi(planet,0,4))*factor*(2 if dungeon else 1)))

static func icon(key: String) -> Texture2D:
	return ICON_FILES.get(key, ICON_FILES.ferrite)
