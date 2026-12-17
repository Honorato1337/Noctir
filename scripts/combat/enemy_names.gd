extends RefCounted
const I18n = preload("res://scripts/core/i18n.gd")
# Public names follow the authored silhouettes; keep filenames stable.
const MOBS := ["GOSMA RUBRA", "ESPINHO BOREAL"]
const JUPITER := ["CUBO INVESTIDOR", "CUBO ARTILHEIRO", "CUBO GRAVITACIONAL"]
const MUTANTS := {
	&"spitter": "CUSPIDOR DE FERRUGEM",
	&"ember": "VEIO RUBRO",
	&"gorilla": "GORILA DE ÍONS",
	&"mantis": "LOUVA-GELO",
	&"sludge": "LODO GLACIAL",
}
const BOSSES := ["DEVORADOR DE SUCATA", "LANCEIRO BOREAL", "NÚCLEO DA TORMENTA"]
const SUPERS := ["MANDÍBULA FERRUGEM", "CERVO ABISSAL", "TITÃ DE ÍONS"]
const FINAL := "ARGOS, O OLHO DO CAOS"
static func name_for(kind: int, boss: bool, superboss: bool, god: bool, role: int = 0) -> String:
	if god: return I18n.t(FINAL)
	if superboss: return I18n.t(SUPERS[clampi(kind,0,2)])
	if boss: return I18n.t(BOSSES[clampi(kind,0,2)])
	if kind == 2: return I18n.t(JUPITER[clampi(role,0,2)])
	return I18n.t(MOBS[clampi(kind,0,1)])
