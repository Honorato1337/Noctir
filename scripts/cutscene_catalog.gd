extends RefCounted

# Official comic-style cutscene catalog (9 cutscenes x 2 pages = 18 pages).
# Design team drops final PNGs into res://assets/cutscenes/cs01..cs09/p1.png and p2.png.
# When art files are not present yet, CutscenePlayer renders the storyboard placeholder fields.

const ORDER: Array[String] = [
	"cs01", "cs02", "cs03", "cs04", "cs05", "cs06", "cs07", "cs08", "cs09"
]

const TRIGGER_NEW_SAVE := "new_save_first_expedition"
const TRIGGER_AFTER_CS01 := "after_cs01"
const TRIGGER_MARS_MID := "mars_midpoint"
const TRIGGER_MARS_TO_JUPITER := "mars_extraction_to_jupiter"
const TRIGGER_JUPITER_MID := "jupiter_midpoint"
const TRIGGER_JUPITER_TO_NEPTUNE := "jupiter_extraction_to_neptune"
const TRIGGER_NEPTUNE_MID := "neptune_midpoint"
const TRIGGER_NEPTUNE_VICTORY := "neptune_victory"
const TRIGGER_NEXO_EMBARK := "nexo_embark"

const DATA := {
	"cs01": {
		"id": "cs01",
		"order": 1,
		"title": "A MISSÃO E O CHAMADO",
		"act": "PRÓLOGO",
		"planet": "uranus",
		"trigger": TRIGGER_NEW_SAVE,
		"trigger_label": "Novo Save / 1ª expedição",
		"chain_next": "cs02",
		"accent": Color("78cef5"),
		"pages": [
			{
				"page": 1,
				"side": "FRENTE",
				"path": "res://assets/cutscenes/cs01/p1.png",
				"heading": "URANO — CÚPULAS SOB O GELO",
				"placeholder_text": "Cúpulas submersas em crise de água. A repressão fecha os corredores enquanto o piloto embarca na Missão Horizonte em busca de saída."
			},
			{
				"page": 2,
				"side": "VERSO",
				"path": "res://assets/cutscenes/cs01/p2.png",
				"heading": "TRANSMISSÃO FINAL • CÓDIGO VERMELHO",
				"placeholder_text": "No espaço profundo, chega o último vídeo da mãe morrendo na revolta — seguido imediatamente por um alerta de Código Vermelho da base."
			}
		]
	},
	"cs02": {
		"id": "cs02",
		"order": 2,
		"title": "A EMBOSCADA E O DESPERTAR",
		"act": "PRÓLOGO",
		"planet": "space",
		"trigger": TRIGGER_AFTER_CS01,
		"trigger_label": "Logo após CS1",
		"chain_next": "",
		"accent": Color("8bd7ca"),
		"pages": [
			{
				"page": 1,
				"side": "FRENTE",
				"path": "res://assets/cutscenes/cs02/p1.png",
				"heading": "EMBOSCADA NO RETORNO",
				"placeholder_text": "Interceptado antes de voltar para casa, o piloto é selado na cápsula de suspensão enquanto a nave se parte na órbita."
			},
			{
				"page": 2,
				"side": "VERSO",
				"path": "res://assets/cutscenes/cs02/p2.png",
				"heading": "+60 ANOS DEPOIS",
				"placeholder_text": "A cápsula desperta décadas depois e cai em um Sistema Solar devastado. Só resta o traje, o eco do tempo e mais uma órbita."
			}
		]
	},
	"cs03": {
		"id": "cs03",
		"order": 3,
		"title": "O PESADELO DE CARNE E INSETOS",
		"act": "ATO 1 — MARTE",
		"planet": "mars",
		"trigger": TRIGGER_MARS_MID,
		"trigger_label": "Meio de Marte",
		"chain_next": "",
		"accent": Color("f39b70"),
		"pages": [
			{
				"page": 1,
				"side": "FRENTE",
				"path": "res://assets/cutscenes/cs03/p1.png",
				"heading": "COLÔNIA FERRUGEM — REGISTROS BIOLÓGICOS",
				"placeholder_text": "Os laboratórios de Mercúrio, Vênus e Marte não foram invadidos: os parasitas, vermes e decompositores nasceram de testes humanos."
			},
			{
				"page": 2,
				"side": "VERSO",
				"path": "res://assets/cutscenes/cs03/p2.png",
				"heading": "PRAGA SEM CONTROLE",
				"placeholder_text": "As colônias rochosas foram devoradas por dentro. Algo maior — a Mandíbula Ferrugem — guarda o que restou do setor."
			}
		]
	},
	"cs04": {
		"id": "cs04",
		"order": 4,
		"title": "A CORRUPÇÃO DE METAL E GÁS",
		"act": "ATO 1 → ATO 2",
		"planet": "jupiter",
		"trigger": TRIGGER_MARS_TO_JUPITER,
		"trigger_label": "Extração de Marte → Júpiter",
		"chain_next": "",
		"accent": Color("b0a3ff"),
		"pages": [
			{
				"page": 1,
				"side": "FRENTE",
				"path": "res://assets/cutscenes/cs04/p1.png",
				"heading": "DECOLAGEM PARA OS GIGANTES GASOSOS",
				"placeholder_text": "Deixando a poeira vermelha para trás, o foguete aponta para as plataformas suspensas de Júpiter e Saturno."
			},
			{
				"page": 2,
				"side": "VERSO",
				"path": "res://assets/cutscenes/cs04/p2.png",
				"heading": "CARNE E METAL EM COLAPSO",
				"placeholder_text": "Tentativas humanas de fundir carne e aço falharam sob manipulação alienígena, despertando andróides biomecânicos na tempestade."
			}
		]
	},
	"cs05": {
		"id": "cs05",
		"order": 5,
		"title": "O ECO DO PASSADO",
		"act": "ATO 2 — JÚPITER",
		"planet": "jupiter",
		"trigger": TRIGGER_JUPITER_MID,
		"trigger_label": "Meio de Júpiter",
		"chain_next": "",
		"accent": Color("c8a0f5"),
		"pages": [
			{
				"page": 1,
				"side": "FRENTE",
				"path": "res://assets/cutscenes/cs05/p1.png",
				"heading": "ASFIXIA NA TEMPESTADE",
				"placeholder_text": "O filtro do capacete cede por um instante no gás denso de Júpiter. A visão escurece e o corpo tomba na plataforma."
			},
			{
				"page": 2,
				"side": "VERSO",
				"path": "res://assets/cutscenes/cs05/p2.png",
				"heading": "FLASHBACKS DE URANO",
				"placeholder_text": "Entre estática e trovões, retornam o rosto da mãe, os gritos sob o gelo e a emboscada — o passado se recusa a ficar enterrado."
			}
		]
	},
	"cs06": {
		"id": "cs06",
		"order": 6,
		"title": "OS PRIMITIVOS DO GELO",
		"act": "ATO 2 — PARTE 1 → PARTE 2",
		"planet": "neptune",
		"trigger": TRIGGER_JUPITER_TO_NEPTUNE,
		"trigger_label": "Extração de Júpiter → Netuno",
		"chain_next": "",
		"accent": Color("78cef5"),
		"pages": [
			{
				"page": 1,
				"side": "FRENTE",
				"path": "res://assets/cutscenes/cs06/p1.png",
				"heading": "ROTA DOS PLANETAS FRIOS",
				"placeholder_text": "Após derrubar o Titã de Íons, os dados recuperados apontam para estações secretas nos confins congelados de Netuno."
			},
			{
				"page": 2,
				"side": "VERSO",
				"path": "res://assets/cutscenes/cs06/p2.png",
				"heading": "SELO DO GOVERNO DE URANO",
				"placeholder_text": "As autorizações de hibridização genética com DNA alienígena carregam a assinatura do próprio governo de Urano — gerando feras primitivas."
			}
		]
	},
	"cs07": {
		"id": "cs07",
		"order": 7,
		"title": "O MONSTRO QUE CRIARAM",
		"act": "ATO 2 — NETUNO",
		"planet": "neptune",
		"trigger": TRIGGER_NEPTUNE_MID,
		"trigger_label": "Meio de Netuno (Plot Twist)",
		"chain_next": "",
		"accent": Color("e99979"),
		"pages": [
			{
				"page": 1,
				"side": "FRENTE",
				"path": "res://assets/cutscenes/cs07/p1.png",
				"heading": "TERMINAL CONFIDENCIAL — PROJETO HÍBRIDO",
				"placeholder_text": "No terminal selado do governo de Urano, o registro genético acende com o rosto do próprio piloto: ele é o estágio ápice do Projeto Híbrido."
			},
			{
				"page": 2,
				"side": "VERSO",
				"path": "res://assets/cutscenes/cs07/p2.png",
				"heading": "FÚRIA NIILISTA • BERSERK",
				"placeholder_text": "Tudo o que amou foi sacrificado por quem o fabricou como arma. A dor vira raiva pura — o selo do Berserk desperta."
			}
		]
	},
	"cs08": {
		"id": "cs08",
		"order": 8,
		"title": "A LUZ NA ESCURIDÃO",
		"act": "ATO 2 — NETUNO",
		"planet": "neptune",
		"trigger": TRIGGER_NEPTUNE_VICTORY,
		"trigger_label": "Vitória em Netuno (Virada)",
		"chain_next": "",
		"accent": Color("a5e6ff"),
		"pages": [
			{
				"page": 1,
				"side": "FRENTE",
				"path": "res://assets/cutscenes/cs08/p1.png",
				"heading": "SINAL ENTRE OS ESCOMBROS",
				"placeholder_text": "Com o Cervo Abissal derrotado, um antigo transmissor vibra na neve: uma mensagem quebrada vindo da resistência humana viva na Terra."
			},
			{
				"page": 2,
				"side": "VERSO",
				"path": "res://assets/cutscenes/cs08/p2.png",
				"heading": "DE VINGANÇA A ESPERANÇA",
				"placeholder_text": "Ainda há gente viva esperando o amanhã. O piloto ergue a arma não mais por ódio cego, mas para proteger quem resistiu."
			}
		]
	},
	"cs09": {
		"id": "cs09",
		"order": 9,
		"title": "RUMO AO CONFRONTO FINAL",
		"act": "ATO 3 — NEXO",
		"planet": "nexo",
		"trigger": TRIGGER_NEXO_EMBARK,
		"trigger_label": "Embarque para o Nexo",
		"chain_next": "",
		"accent": Color("e4b5ff"),
		"pages": [
			{
				"page": 1,
				"side": "FRENTE",
				"path": "res://assets/cutscenes/cs09/p1.png",
				"heading": "ÚLTIMA DECOLAGEM",
				"placeholder_text": "Na doca da Estação Última Órbita, o foguete acende os propulsores em direção ao Trono da Convergência."
			},
			{
				"page": 2,
				"side": "VERSO",
				"path": "res://assets/cutscenes/cs09/p2.png",
				"heading": "ARGOS, O OLHO DO CAOS",
				"placeholder_text": "No coração do Nexo, todos os horrores do Sistema Solar convergem sob um único olhar. Só mais uma órbita para decidir tudo."
			}
		]
	}
}

static func all_ids() -> Array[String]:
	return ORDER.duplicate()

static func has_cutscene(id: String) -> bool:
	return DATA.has(id)

static func get_cutscene(id: String) -> Dictionary:
	return DATA.get(id, {})

static func get_by_trigger(trigger: String) -> Array[Dictionary]:
	var matches: Array[Dictionary] = []
	for id: String in ORDER:
		var entry: Dictionary = DATA[id]
		if str(entry.get("trigger", "")) == trigger:
			matches.append(entry)
	return matches

static func page_paths(id: String) -> PackedStringArray:
	var paths := PackedStringArray()
	if not DATA.has(id):
		return paths
	for page_data: Dictionary in DATA[id].get("pages", []):
		paths.append(str(page_data.get("path", "")))
	return paths

static func has_art(path: String) -> bool:
	return not path.is_empty() and ResourceLoader.exists(path)
