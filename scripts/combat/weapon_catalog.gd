extends RefCounted

const I18n = preload("res://scripts/core/i18n.gd")
# Base values before permanent and run upgrades.
const DATA := {
	"original":{"name":"VIGIA", "class":"PISTOLA", "cost":0, "interval":0.18, "damage":1.0, "pellets":1, "color":Color("8bd7ca"), "passive":"Sangue-frio: primeiro tiro após o dash causa +60% de dano.", "trade":"Precisa e versátil. Dano concentrado em um alvo."},
	"melee":{"name":"CHAVE DE IMPACTO", "class":"CORPO A CORPO", "cost":2, "interval":0.55, "damage":3.0, "pellets":0, "color":Color("ebbd83"), "passive":"Contrapeso: acertar um golpe reduz a recarga do dash em 0,25s.", "trade":"Arco amplo de 100 px. Exige aproximação; não dispara projéteis."},
	"shotgun":{"name":"ESCOPETA FERRUGEM", "class":"ESCOPETA", "cost":3, "interval":0.46, "damage":0.72, "pellets":5, "color":Color("e99979"), "passive":"Abre-alas: cada chumbo empurra inimigos; minibosses e bosses resistem mais.", "trade":"Cinco chumbos. Forte de perto; alcance limitado a 300 px."},
	"rifle":{"name":"LINHA DE FRENTE", "class":"RIFLE", "cost":4, "interval":0.30, "damage":1.65, "pellets":1, "color":Color("a8bce2"), "passive":"Perfuração: cada quarto tiro causa +60% e atravessa um alvo.", "trade":"Precisão e alcance. Menos tolerante a erros de mira."},
	"smg":{"name":"VAGA-LUME", "class":"SUBMETRALHADORA", "cost":4, "interval":0.085, "damage":0.50, "pellets":1, "color":Color("dec08b"), "passive":"Sobressalto: cada oitavo disparo solta três balas em leque.", "trade":"Resposta rápida. Dispersão alternada e pouco dano por bala."},
	"machinegun":{"name":"LASTRO", "class":"METRALHADORA", "cost":5, "interval":0.16, "damage":0.85, "pellets":1, "color":Color("bca5d4"), "passive":"Volante: fogo contínuo aumenta a cadência em até 50%.", "trade":"Pressão sustentada. Movimento -12% enquanto dispara."},
	"chainsaw":{"name":"MOTOSSERRA", "class":"CORPO A CORPO", "cost":2, "interval":0.12, "damage":0.80, "pellets":0, "color":Color("ebbd83"), "passive":"Corte contínuo enquanto o ataque estiver pressionado.", "trade":"A lâmina corta o primeiro alvo à frente, a curta distância."},
	"laser":{"name":"LASER", "class":"ARMA DE FEIXE", "cost":4, "interval":0.30, "damage":1.55, "pellets":1, "color":Color("a8bce2"), "passive":"Perfuração: cada quarto tiro causa +60% e atravessa um alvo.", "trade":"Feixe instantâneo bloqueado por paredes. O quarto disparo atinge até dois alvos."},
	"minigun":{"name":"MINIGUN", "class":"METRALHADORA", "cost":5, "interval":0.16, "damage":0.92, "pellets":1, "color":Color("bca5d4"), "passive":"Gira os canos antes do primeiro tiro. A cadência sobe até +50% enquanto o ataque estiver pressionado.", "trade":"Pressão sustentada. Movimento -12% enquanto dispara."},
	"redesigned":{"name":"REPAGINADA", "class":"ESCOPETA", "cost":3, "interval":0.52, "damage":0.80, "pellets":5, "color":Color("e99979"), "passive":"Abre-alas: cada chumbo empurra inimigos; minibosses e bosses resistem mais.", "trade":"Cinco chumbos. Forte de perto; alcance limitado a 300 px."},
	"sheriff":{"name":"ARMA DO XERIFE", "class":"REVÓLVER", "cost":2, "interval":0.23, "damage":1.25, "pellets":1, "color":Color("8bd7ca"), "passive":"Sangue-frio: primeiro tiro após o dash causa +60% de dano.", "trade":"Precisa e versátil. Dano concentrado em um alvo."}
}

const SHORT_PASSIVES = {"original":"1º tiro após dash: +60% de dano.","melee":"Acertou: dash recarrega 0,25s antes.","shotgun":"Empurra inimigos; bosses resistem.","rifle":"4º tiro: +60%, atravessa um alvo.","smg":"8º disparo: três balas em leque.","machinegun":"Fogo contínuo: cadência até +50%."}

const ARCHETYPES := {"chainsaw":"melee", "laser":"rifle", "minigun":"machinegun", "redesigned":"shotgun", "sheriff":"original"}


static func archetype(key: String) -> String:
	return ARCHETYPES.get(key, key)


static func is_sidearm(key: String) -> bool:
	return archetype(key) in ["original", "melee"]


static func reach(key: String) -> int:
	if key == "chainsaw": return 76
	match archetype(key):
		"melee": return 100
		"shotgun": return 300
		_: return 1650


static func short_passive(key: String) -> String:
	if key == "chainsaw": return I18n.t("Segure o ataque para cortar continuamente.")
	if key == "minigun": return I18n.t("Gira antes de atirar. Segure para ganhar até +50% de cadência.")
	if key == "laser": return I18n.t("Feixe instantâneo. O quarto atravessa um alvo.")
	return I18n.t(SHORT_PASSIVES[archetype(key)])


static func compact_stats(key: String) -> String:
	var data: Dictionary = DATA[key]
	var amount := "%.2f × %d" % [data.damage,data.pellets] if data.pellets > 1 else "%.2f" % data.damage
	var distance := reach(key)
	return "Base %s · %.2f/s\n%d px · %s\n%s" % [amount, 1.0/data.interval, distance, I18n.t("Golpe") if archetype(key) == "melee" else "∞", short_passive(key)]

static func stats(key: String) -> String:
	var data: Dictionary = DATA[key]
	var distance := reach(key)
	var tpl := "Dano %.2f × %d / %.2f tiros/s\nAlcance aprox. %d px / munição ilimitada"
	if I18n.current() == "en":
		tpl = "Damage %.2f × %d / %.2f shots/s\nRange approx. %d px / unlimited ammo"
	elif I18n.current() == "es":
		tpl = "Daño %.2f × %d / %.2f disp./s\nAlcance aprox. %d px / munición ilimitada"
	return tpl % [data.damage, maxi(1, data.pellets), 1.0/data.interval, distance]

const ART := {
	"melee": {"strip": preload("res://assets/weapons/melee_32x32.png"), "frames": 1, "rotation": 0.0, "scale": 2.0, "muzzle": Vector2(0, 0)},
	"rifle": {"strip": preload("res://assets/weapons/rifle_32x32.png"), "frames": 1, "rotation": 0.0, "scale": 2.0, "muzzle": Vector2(18, 0)},
	"machinegun": {"strip": preload("res://assets/weapons/machinegun_32x32.png"), "frames": 1, "rotation": 0.0, "scale": 2.0, "muzzle": Vector2(18, 0)},
	"shotgun": {"strip": preload("res://assets/weapons/shotgun_32x32.png"), "frames": 1, "rotation": 0.0, "scale": 2.0, "muzzle": Vector2(18, 0)},
	"smg": {"strip": preload("res://assets/weapons/smg_32x32.png"), "frames": 1, "rotation": 0.0, "scale": 2.0, "muzzle": Vector2(18, 0)},
	"original": {"strip": preload("res://assets/weapons/author/original_strip.png"), "frames": 6, "rotation": PI / 4, "scale": 0.63, "muzzle": Vector2(23, 2)},
	"chainsaw": {"strip": preload("res://assets/weapons/author/melee_strip.png"), "frames": 3, "rotation": PI / 4, "scale": 1.45, "muzzle": Vector2.ZERO},
	"redesigned": {"strip": preload("res://assets/weapons/author/shotgun_strip.png"), "frames": 1, "rotation": 0.0, "scale": 1.9, "muzzle": Vector2(29, -6)},
	"laser": {"strip": preload("res://assets/weapons/author/rifle_strip.png"), "frames": 4, "rotation": PI / 4, "scale": 1.5, "muzzle": Vector2(30, -1)},
	"sheriff": {"strip": preload("res://assets/weapons/author/smg_strip.png"), "frames": 1, "rotation": 0.0, "scale": 2.0, "muzzle": Vector2(22, -4)},
	"minigun": {"strip": preload("res://assets/weapons/author/machinegun_strip.png"), "frames": 4, "rotation": 0.0, "scale": 1.65, "muzzle": Vector2(33, -1)},
}
static var _art_frames: Dictionary = {}


static func icon(key: String) -> Texture2D:
	return art_frame(key, 0)


static func art_frame(key: String, frame: int) -> Texture2D:
	if not ART.has(key):
		key = "original"
	var art: Dictionary = ART[key]
	var strip: Texture2D = art.strip
	if art.frames == 1:
		return strip
	if not _art_frames.has(key):
		var frames: Array[Texture2D] = []
		var frame_size := Vector2(strip.get_width() / art.frames, strip.get_height())
		for index in art.frames:
			var slice := AtlasTexture.new()
			slice.atlas = strip
			slice.region = Rect2(Vector2(index * frame_size.x, 0), frame_size)
			slice.filter_clip = true
			frames.append(slice)
		_art_frames[key] = frames
	return _art_frames[key][clampi(frame, 0, art.frames - 1)]
