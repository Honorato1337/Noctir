extends RefCounted

# Official Traveler's Diary slots (9 collectible pages dropped by enemies).
# To fill a page with official text without touching code, drop a UTF-8 file at
# res://assets/diary/p01.txt .. res://assets/diary/p09.txt (loaded automatically).
const I18n = preload("res://scripts/core/i18n.gd")
const DEFAULT_EMPTY_BODY := "Página coletada em campo. Conteúdo oficial dos Diários do Viajante aguardando edição."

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
]


static func all_ids() -> Array[String]:
	var ids: Array[String] = []
	for entry in PAGES:
		ids.append(str(entry.id))
	return ids


static func has_page(id: String) -> bool:
	for entry in PAGES:
		if str(entry.id) == id:
			return true
	return false


static func get_page(id: String) -> Dictionary:
	for entry in PAGES:
		if str(entry.id) == id:
			return entry
	return {}


static func page_title(id: String) -> String:
	var entry := get_page(id)
	if entry.is_empty():
		return I18n.t("DIÁRIOS DO VIAJANTE")
	return I18n.tf("DIÁRIO DO VIAJANTE — PÁGINA %02d", [int(entry.get("number", 1))])


static func page_body(id: String) -> String:
	var entry := get_page(id)
	if entry.is_empty():
		return I18n.t(DEFAULT_EMPTY_BODY)
	var path := str(entry.get("text_path", ""))
	if not path.is_empty() and FileAccess.file_exists(path):
		var raw := FileAccess.get_file_as_string(path).strip_edges()
		if not raw.is_empty():
			return raw
	return I18n.t(DEFAULT_EMPTY_BODY)


static func documents_map() -> Dictionary:
	var result: Dictionary = {}
	for entry in PAGES:
		var id := str(entry.id)
		result[id] = "%s: %s" % [page_title(id), page_body(id)]
	return result
