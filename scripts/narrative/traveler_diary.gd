extends RefCounted

const I18n = preload("res://scripts/core/i18n.gd")
# Diários do Viajante (10 páginas em folha amarelada) e Documentos de Urano e Mercúrio (20 pergaminhos)
# dropados em campo por inimigos e lidos em Estação -> Acervo.
const DEFAULT_EMPTY_BODY := "Página coletada em campo. Conteúdo oficial aguardando edição."
const DIARY_ICON := preload("res://assets/items/diary_page_32x32.png")
const DOCUMENT_ICON := preload("res://assets/items/document_scroll_32x32.png")

const PAGES: Array[Dictionary] = [
	{"id": "diary_01", "number": 1, "title": "DIÁRIO DO VIAJANTE — PÁGINA 01", "text_path": "res://assets/diary/p01.txt"},
	{"id": "diary_02", "number": 2, "title": "DIÁRIO DO VIAJANTE — PÁGINA 02", "text_path": "res://assets/diary/p02.txt"},
	{"id": "diary_03", "number": 3, "title": "DIÁRIO DO VIAJANTE — PÁGINA 03", "text_path": "res://assets/diary/p03.txt"},
	{"id": "diary_04", "number": 4, "title": "DIÁRIO DO VIAJANTE — PÁGINA 04", "text_path": "res://assets/diary/p04.txt"},
	{"id": "diary_05", "number": 5, "title": "DIÁRIO DO VIAJANTE — PÁGINA 05", "text_path": "res://assets/diary/p05.txt"},
	{"id": "diary_06", "number": 6, "title": "DIÁRIO DO VIAJANTE — PÁGINA 06", "text_path": "res://assets/diary/p06.txt"},
	{"id": "diary_07", "number": 7, "title": "DIÁRIO DO VIAJANTE — PÁGINA 07", "text_path": "res://assets/diary/p07.txt"},
	{"id": "diary_08", "number": 8, "title": "DIÁRIO DO VIAJANTE — PÁGINA 08", "text_path": "res://assets/diary/p08.txt"},
	{"id": "diary_09", "number": 9, "title": "DIÁRIO DO VIAJANTE — PÁGINA 09", "text_path": "res://assets/diary/p09.txt"},
	{"id": "diary_10", "number": 10, "title": "DIÁRIO DO VIAJANTE — PÁGINA 10", "text_path": "res://assets/diary/p10.txt"},
]

const DOCUMENTS: Array[Dictionary] = [
	{"id": "doc_01", "number": 1, "category": "Relatos da Cúpula de Urano", "title": "RELATO 01 — CORREDORES A LESTE", "text_path": "res://assets/documents/d01.txt"},
	{"id": "doc_02", "number": 2, "category": "Relatos da Cúpula de Urano", "title": "RELATO 02 — CORREDOR 0431", "text_path": "res://assets/documents/d02.txt"},
	{"id": "doc_03", "number": 3, "category": "Relatos da Cúpula de Urano", "title": "RELATO 03 — A CRIANÇA NO BECO", "text_path": "res://assets/documents/d03.txt"},
	{"id": "doc_04", "number": 4, "category": "Cartas dos Contaminados", "title": "CARTA 01 — AO COORDENADOR CARLOS", "text_path": "res://assets/documents/d04.txt"},
	{"id": "doc_05", "number": 5, "category": "Cartas dos Contaminados", "title": "CARTA 02 — OS VERDADEIROS URANIANOS", "text_path": "res://assets/documents/d05.txt"},
	{"id": "doc_06", "number": 6, "category": "Cartas dos Contaminados", "title": "CARTA 03 — PASSE LIVRE NA CÚPULA", "text_path": "res://assets/documents/d06.txt"},
	{"id": "doc_07", "number": 7, "category": "Cartas dos Contaminados", "title": "CARTA 04 — CINCO DIAS APÓS O FOGO", "text_path": "res://assets/documents/d07.txt"},
	{"id": "doc_08", "number": 8, "category": "Cartas dos Contaminados", "title": "CARTA 05 — {RASURADO}", "text_path": "res://assets/documents/d08.txt"},
	{"id": "doc_09", "number": 9, "category": "Cartas dos Contaminados", "title": "CARTA 06 — RABISCO EM CARVÃO", "text_path": "res://assets/documents/d09.txt"},
	{"id": "doc_10", "number": 10, "category": "Registros dos Operários", "title": "REGISTRO 01 — A 7ª CÚPULA", "text_path": "res://assets/documents/d10.txt"},
	{"id": "doc_11", "number": 11, "category": "Registros dos Operários", "title": "REGISTRO 02 — CINCO ANOS E DEZ MILHÕES", "text_path": "res://assets/documents/d11.txt"},
	{"id": "doc_12", "number": 12, "category": "Registros dos Operários", "title": "REGISTRO 03 — AMÔNIA E METAL", "text_path": "res://assets/documents/d12.txt"},
	{"id": "doc_13", "number": 13, "category": "Registros dos Operários", "title": "REGISTRO 04 — A NOVA LEVA", "text_path": "res://assets/documents/d13.txt"},
	{"id": "doc_14", "number": 14, "category": "Registros dos Operários", "title": "REGISTRO 05 — CORMÁC", "text_path": "res://assets/documents/d14.txt"},
	{"id": "doc_15", "number": 15, "category": "Registros dos Operários", "title": "REGISTRO 06 — HISTÓRIA REPETIDA", "text_path": "res://assets/documents/d15.txt"},
	{"id": "doc_16", "number": 16, "category": "Relatos de Mercúrio", "title": "RELATO 01 — MEIA ÓRBITA EXTRA", "text_path": "res://assets/documents/d16.txt"},
	{"id": "doc_17", "number": 17, "category": "Relatos de Mercúrio", "title": "RELATO 02 — O MINERAL INCOMUM", "text_path": "res://assets/documents/d17.txt"},
	{"id": "doc_18", "number": 18, "category": "Relatos de Mercúrio", "title": "RELATO 03 — ACIDENTE NA ZONA DE CARGA", "text_path": "res://assets/documents/d18.txt"},
	{"id": "doc_19", "number": 19, "category": "Relatos de Mercúrio", "title": "RELATO 04 — SOMOS SUBSTITUÍVEIS", "text_path": "res://assets/documents/d19.txt"},
	{"id": "doc_20", "number": 20, "category": "A Alta Casta de Mercúrio", "title": "A ALTA CASTA DE MERCÚRIO", "text_path": "res://assets/documents/d20.txt"},
]


static func all_ids() -> Array[String]:
	var ids: Array[String] = []
	for entry in PAGES:
		ids.append(str(entry.id))
	return ids


static func all_document_ids() -> Array[String]:
	var ids: Array[String] = []
	for entry in DOCUMENTS:
		ids.append(str(entry.id))
	return ids


static func all_collectible_ids() -> Array[String]:
	var ids := all_ids()
	ids.append_array(all_document_ids())
	return ids


static func has_page(id: String) -> bool:
	for entry in PAGES:
		if str(entry.id) == id:
			return true
	return false


static func has_document(id: String) -> bool:
	for entry in DOCUMENTS:
		if str(entry.id) == id:
			return true
	return false


static func has_entry(id: String) -> bool:
	return has_page(id) or has_document(id)


static func is_diary(id: String) -> bool:
	return has_page(id)


static func is_document(id: String) -> bool:
	return has_document(id)


static func get_page(id: String) -> Dictionary:
	for entry in PAGES:
		if str(entry.id) == id:
			return entry
	return {}


static func get_document(id: String) -> Dictionary:
	for entry in DOCUMENTS:
		if str(entry.id) == id:
			return entry
	return {}


static func get_entry(id: String) -> Dictionary:
	var page := get_page(id)
	if not page.is_empty():
		return page
	return get_document(id)


static func page_title(id: String) -> String:
	var entry := get_page(id)
	if entry.is_empty():
		return I18n.t("DIÁRIOS DO VIAJANTE")
	return I18n.tf("DIÁRIO DO VIAJANTE — PÁGINA %02d", [int(entry.get("number", 1))])


static func entry_title(id: String) -> String:
	var doc := get_document(id)
	if not doc.is_empty():
		return I18n.t(str(doc.get("title", "DOCUMENTO")))
	return page_title(id)


static func entry_category(id: String) -> String:
	var doc := get_document(id)
	if not doc.is_empty():
		return I18n.t(str(doc.get("category", "Documento")))
	return I18n.t("Diário do Viajante")


static func entry_icon(id: String) -> Texture2D:
	return DOCUMENT_ICON if is_document(id) else DIARY_ICON


static func _localized_path(pt_path: String, lang: String) -> String:
	if lang == "pt" or pt_path.is_empty():
		return pt_path
	var idx := pt_path.rfind("/")
	if idx < 0:
		return pt_path
	return "%s/%s/%s" % [pt_path.substr(0, idx), lang, pt_path.substr(idx + 1)]


static func entry_body(id: String) -> String:
	var entry := get_entry(id)
	if entry.is_empty():
		return I18n.t(DEFAULT_EMPTY_BODY)
	var base_path := str(entry.get("text_path", ""))
	var lang := I18n.current()
	for candidate: String in [_localized_path(base_path, lang), base_path]:
		if not candidate.is_empty() and FileAccess.file_exists(candidate):
			var raw := FileAccess.get_file_as_string(candidate).strip_edges()
			if not raw.is_empty():
				return raw
	return I18n.t(DEFAULT_EMPTY_BODY)


static func page_body(id: String) -> String:
	return entry_body(id)


static func documents_map() -> Dictionary:
	var result: Dictionary = {}
	for entry in PAGES:
		var id := str(entry.id)
		result[id] = "%s: %s" % [entry_title(id), entry_body(id)]
	for entry in DOCUMENTS:
		var id := str(entry.id)
		result[id] = "%s: %s" % [entry_title(id), entry_body(id)]
	return result
