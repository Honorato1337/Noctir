extends RefCounted

# Base values before permanent/run upgrades. Original authored sprites stay intact.
const DATA := {
	"original":{"name":"VIGIA", "class":"PISTOLA", "cost":0, "interval":0.18, "damage":1.0, "pellets":1, "color":Color("8bd7ca"), "passive":"Sangue-frio: primeiro tiro após o dash causa +60% de dano.", "trade":"Precisa e versátil. Dano concentrado em um alvo."},
	"melee":{"name":"CHAVE DE IMPACTO", "class":"CORPO A CORPO", "cost":2, "interval":0.55, "damage":2.8, "pellets":0, "color":Color("ebbd83"), "passive":"Contrapeso: acertar um golpe reduz a recarga do dash em 0,25s.", "trade":"Arco amplo de 100 px. Exige aproximação; não dispara projéteis."},
	"shotgun":{"name":"ESCOPETA FERRUGEM", "class":"ESCOPETA", "cost":3, "interval":0.46, "damage":0.72, "pellets":5, "color":Color("e99979"), "passive":"Abre-alas: cada chumbo empurra inimigos; minibosses e bosses resistem mais.", "trade":"Cinco chumbos. Forte de perto; alcance limitado a 300 px."},
	"rifle":{"name":"LINHA DE FRENTE", "class":"RIFLE", "cost":4, "interval":0.30, "damage":1.65, "pellets":1, "color":Color("a8bce2"), "passive":"Perfuração: cada quarto tiro causa +60% e atravessa um alvo.", "trade":"Precisão e alcance. Menos tolerante a erros de mira."},
	"smg":{"name":"VAGA-LUME", "class":"SUBMETRALHADORA", "cost":4, "interval":0.085, "damage":0.50, "pellets":1, "color":Color("dec08b"), "passive":"Sobressalto: cada oitavo disparo solta três balas em leque.", "trade":"Resposta rápida. Dispersão alternada e pouco dano por bala."},
	"machinegun":{"name":"LASTRO", "class":"METRALHADORA", "cost":5, "interval":0.16, "damage":0.75, "pellets":1, "color":Color("bca5d4"), "passive":"Volante: fogo contínuo aumenta a cadência em até 25%.", "trade":"Pressão sustentada. Movimento -12% enquanto dispara."}
}

static func icon(key: String) -> Texture2D:
	if key == "shotgun": return load("res://assets/gun2/pixil-frame-0.png")
	if key == "original":
		var crop := AtlasTexture.new()
		crop.atlas = load("res://assets/gun/gun.png")
		crop.region = Rect2(7,12,10,9)
		return crop
	var img := Image.create(32,20,false,Image.FORMAT_RGBA8)
	var outline := Color("171a2a")
	var body := Color("aab4d0")
	var accent: Color = DATA[key].color
	if key == "melee":
		img.fill_rect(Rect2i(7,4,7,15),outline)
		img.fill_rect(Rect2i(9,5,3,13),body)
		img.fill_rect(Rect2i(3,1,15,7),outline)
		img.fill_rect(Rect2i(5,2,11,4),accent)
	else:
		var length := 28 if key != "smg" else 22
		img.fill_rect(Rect2i(2,5,length,8),outline)
		img.fill_rect(Rect2i(4,6,length-4,4),body)
		img.fill_rect(Rect2i(9,12,5,7),outline)
		img.fill_rect(Rect2i(10,12,3,5),accent)
		img.fill_rect(Rect2i(3,7,5,3),accent)
		img.fill_rect(Rect2i(length-2,7,4,3),Color("59627d"))
		if key == "rifle": img.fill_rect(Rect2i(12,2,9,3),outline)
		if key == "machinegun":
			img.fill_rect(Rect2i(17,12,9,7),outline)
			img.fill_rect(Rect2i(19,13,5,4),accent)
	return ImageTexture.create_from_image(img)
