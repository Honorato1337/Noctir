extends RefCounted

const I18n = preload("res://scripts/core/i18n.gd")
const VERSION := 2
var temporary := false
var notice := ""
var recovery_source := ""
var last_error := OK

func inspect(path: String) -> Dictionary:
	var config := ConfigFile.new()
	var error := config.load(path)
	if error != OK: return {"error":error}
	var version: Variant = config.get_value("meta", "version", 0)
	if typeof(version) != TYPE_INT or version < 0: return {"error":ERR_FILE_CORRUPT}
	if version > VERSION: return {"error":ERR_UNAVAILABLE, "future":true}
	if not config.has_section_key("wallet", "coins"): return {"error":ERR_FILE_CORRUPT}
	if version >= 1:
		var checksum: Variant = config.get_value("meta", "checksum", "")
		config.erase_section_key("meta", "checksum")
		if not checksum is String or checksum.is_empty() or config.encode_to_text().sha256_text() != checksum:
			return {"error":ERR_FILE_CORRUPT}
	return {"error":OK, "config":config, "version":version}

func load_file(path: String) -> Dictionary:
	temporary = false
	notice = ""
	recovery_source = ""
	var main := inspect(path)
	if main.error == OK: return main
	# Never downgrade a profile produced by a newer game, even if an old backup exists.
	if not main.get("future", false):
		for suffix in [".bak1", ".bak2"]:
			var backup := inspect(path + suffix)
			if backup.error == OK:
				recovery_source = path + suffix
				notice = I18n.t("Perfil recuperado de um backup. O arquivo anterior será preservado.")
				return backup
	if main.error == ERR_FILE_NOT_FOUND and not FileAccess.file_exists(path + ".bak1") and not FileAccess.file_exists(path + ".bak2"):
		return main # First launch is a normal new profile, not a damaged profile.
	temporary = true
	last_error = main.error
	notice = I18n.t("Save de uma versão mais nova. Sessão temporária; arquivo preservado." if main.get("future", false) else "Não foi possível recuperar o perfil. Sessão temporária; arquivos preservados.")
	return main

func copy_atomic(source: String, destination: String) -> Error:
	var error := DirAccess.copy_absolute(ProjectSettings.globalize_path(source), ProjectSettings.globalize_path(destination + ".tmp"))
	if error != OK: return error
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(destination + ".tmp"), ProjectSettings.globalize_path(destination))

func preserve(source: String, suffix: String) -> Error:
	var destination := source + suffix
	if FileAccess.file_exists(destination):
		if FileAccess.get_sha256(source) == FileAccess.get_sha256(destination): return OK
		destination += "-" + str(Time.get_ticks_usec())
	return copy_atomic(source, destination)

func write_file(path: String, config: ConfigFile) -> Error:
	if temporary: return fail(path, ERR_UNAVAILABLE)
	var old := inspect(path)
	if old.get("future", false):
		temporary = true
		notice = I18n.t("Save de uma versão mais nova. Arquivo preservado.")
		return fail(path, ERR_UNAVAILABLE)
	if old.error != OK and old.error != ERR_FILE_NOT_FOUND and recovery_source.is_empty():
		return fail(path, old.error)
	if not recovery_source.is_empty() and int(inspect(recovery_source).get("version", VERSION)) == 0:
		var migration_error := preserve(recovery_source, ".pre-v1.cfg")
		if migration_error != OK: return fail(path, migration_error)
	config.set_value("meta", "version", VERSION)
	config.set_value("meta", "checksum", config.encode_to_text().sha256_text())
	if old.error == OK and FileAccess.get_file_as_string(path) == config.encode_to_text():
		last_error = OK
		return OK # Repeated retries must not rotate identical states over useful history.
	var error := config.save(path + ".tmp")
	if error != OK: return fail(path, error)
	if inspect(path + ".tmp").error != OK: return fail(path, ERR_FILE_CORRUPT)
	if old.error == OK:
		if int(old.version) == 0:
			error = preserve(path, ".pre-v1.cfg")
			if error != OK: return fail(path, error)
		if inspect(path + ".bak1").error == OK:
			error = copy_atomic(path + ".bak1", path + ".bak2")
			if error != OK: return fail(path, error)
		error = copy_atomic(path, path + ".bak1")
		if error != OK: return fail(path, error)
	elif FileAccess.file_exists(path):
		error = preserve(path, ".invalid.cfg")
		if error != OK: return fail(path, error)
	# Keep good recovery backups in place rather than rotating a corrupt primary over them.
	error = DirAccess.rename_absolute(ProjectSettings.globalize_path(path + ".tmp"), ProjectSettings.globalize_path(path))
	if error != OK: return fail(path, error)
	recovery_source = ""
	last_error = OK
	diagnostic(path, OK)
	return OK

func fail(path: String, error: Error) -> Error:
	last_error = error
	diagnostic(path, error)
	return error

func diagnostic(path: String, error: Error) -> void:
	# No usernames, filesystem paths, balances or profile contents in the diagnostic.
	var config := ConfigFile.new()
	config.set_value("save", "format_version", VERSION)
	config.set_value("save", "engine", Engine.get_version_info().string)
	config.set_value("save", "error_code", error)
	config.set_value("save", "temporary_session", temporary)
	config.save(path + ".diagnostic.cfg")
