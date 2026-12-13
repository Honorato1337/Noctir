extends RefCounted

const UIData = preload("res://scripts/core/i18n_data_ui.gd")
const WorldData = preload("res://scripts/core/i18n_data_world.gd")

const LOCALES := ["pt", "en", "es"]
const LOCALE_NAMES := {
	"pt": "PORTUGUÊS",
	"en": "ENGLISH",
	"es": "ESPAÑOL",
}

static var _installed := false
static var _catalog: Dictionary = {}
static var _patterns: Array[Dictionary] = []
static var _placeholder_re: RegEx


static func install() -> void:
	if _installed:
		return
	_installed = true
	_catalog.clear()
	for pt_key: String in UIData.CATALOG:
		_catalog[pt_key] = UIData.CATALOG[pt_key]
	for pt_key: String in WorldData.CATALOG:
		_catalog[pt_key] = WorldData.CATALOG[pt_key]
	_patterns.clear()
	for spec: Dictionary in WorldData.PATTERNS:
		var rx := RegEx.new()
		if rx.compile(str(spec.re)) == OK:
			_patterns.append({"rx": rx, "en": str(spec.en), "es": str(spec.es)})
	for locale: String in ["en", "es"]:
		var tr := Translation.new()
		tr.locale = locale
		for pt_key: String in _catalog:
			var entry: Dictionary = _catalog[pt_key]
			if entry.has(locale):
				tr.add_message(pt_key, str(entry[locale]))
		TranslationServer.add_translation(tr)


static func normalize(lang: String) -> String:
	var low := lang.to_lower().strip_edges()
	for loc: String in LOCALES:
		if low == loc or low.begins_with(loc + "_"):
			return loc
	return "pt"


static func set_language(lang: String) -> String:
	install()
	var norm := normalize(lang)
	TranslationServer.set_locale(norm)
	return norm


static func current() -> String:
	install()
	return normalize(TranslationServer.get_locale())


static func _translate_capture(token: String, lang: String, depth: int) -> String:
	if token.is_empty():
		return token
	var direct: Variant = _catalog.get(token, null)
	if direct is Dictionary and direct.has(lang):
		return str(direct[lang])
	if depth < 2:
		var nested := _match_patterns(token, lang, depth + 1)
		if not nested.is_empty():
			return nested
	return token


static func _match_patterns(pt_text: String, lang: String, depth: int = 0) -> String:
	for item: Dictionary in _patterns:
		var rx: RegEx = item.rx
		var m := rx.search(pt_text)
		if m == null:
			continue
		var out := str(item.get(lang, ""))
		for idx in range(m.get_group_count(), 0, -1):
			var cap := _translate_capture(m.get_string(idx), lang, depth)
			out = out.replace("$%d" % idx, cap)
		return out
	return ""


static func t(pt_text: String) -> String:
	var lang := current()
	if lang == "pt" or pt_text.is_empty():
		return pt_text
	var entry: Variant = _catalog.get(pt_text, null)
	if entry is Dictionary and entry.has(lang):
		return str(entry[lang])
	var pat := _match_patterns(pt_text, lang, 0)
	if not pat.is_empty():
		return pat
	if "\n" in pt_text:
		var lines := pt_text.split("\n", true)
		var any_changed := false
		for i in lines.size():
			var tr_line := t(lines[i])
			if tr_line != lines[i]:
				any_changed = true
				lines[i] = tr_line
		if any_changed:
			return "\n".join(lines)
	return pt_text


static func tf(pt_template: String, args: Array) -> String:
	var tpl := t(pt_template)
	if args.is_empty():
		return tpl
	if _extract_placeholders(tpl) != _extract_placeholders(pt_template):
		return pt_template % args
	return tpl % args


static func _translate_text_prop(obj: Object, get_fn: Callable, set_fn: Callable, pt_meta: StringName, last_meta: StringName) -> void:
	var cur := str(get_fn.call())
	if not obj.has_meta(pt_meta) or cur != str(obj.get_meta(last_meta, "")):
		obj.set_meta(pt_meta, cur)
	var src := str(obj.get_meta(pt_meta, cur))
	var tr_txt := t(src)
	obj.set_meta(last_meta, tr_txt)
	if cur != tr_txt:
		set_fn.call(tr_txt)


static func translate_node(root: Node) -> void:
	if not is_instance_valid(root):
		return
	install()
	var queue: Array[Node] = [root]
	while not queue.is_empty():
		var node: Node = queue.pop_back()
		if not is_instance_valid(node):
			continue
		if node is Label:
			_translate_text_prop(node, func(): return (node as Label).text, func(v): (node as Label).text = v, &"_i18n_pt", &"_i18n_last")
		elif node is OptionButton:
			var opt := node as OptionButton
			for i in opt.item_count:
				var pt_m := StringName("_i18n_item_pt_%d" % i)
				var last_m := StringName("_i18n_item_last_%d" % i)
				var cur := opt.get_item_text(i)
				if not opt.has_meta(pt_m) or cur != str(opt.get_meta(last_m, "")):
					opt.set_meta(pt_m, cur)
				var tr_txt := t(str(opt.get_meta(pt_m, cur)))
				opt.set_meta(last_m, tr_txt)
				if cur != tr_txt:
					opt.set_item_text(i, tr_txt)
		elif node is Button:
			_translate_text_prop(node, func(): return (node as Button).text, func(v): (node as Button).text = v, &"_i18n_pt", &"_i18n_last")
		elif node is LineEdit:
			_translate_text_prop(node, func(): return (node as LineEdit).placeholder_text, func(v): (node as LineEdit).placeholder_text = v, &"_i18n_ph_pt", &"_i18n_ph_last")
		elif node is TabContainer:
			var tabs := node as TabContainer
			for i in tabs.get_tab_count():
				var child := tabs.get_tab_control(i)
				var m_key := StringName("_i18n_tab_pt_%d" % i)
				if not tabs.has_meta(m_key):
					tabs.set_meta(m_key, str(child.name) if is_instance_valid(child) else tabs.get_tab_title(i))
				var tr_title := t(str(tabs.get_meta(m_key)))
				if tabs.get_tab_title(i) != tr_title:
					tabs.set_tab_title(i, tr_title)
		elif node is AcceptDialog:
			var dlg := node as AcceptDialog
			_translate_text_prop(dlg, func(): return dlg.title, func(v): dlg.title = v, &"_i18n_title_pt", &"_i18n_title_last")
			_translate_text_prop(dlg, func(): return dlg.dialog_text, func(v): dlg.dialog_text = v, &"_i18n_dlg_pt", &"_i18n_dlg_last")
			_translate_text_prop(dlg, func(): return dlg.ok_button_text, func(v): dlg.ok_button_text = v, &"_i18n_ok_pt", &"_i18n_ok_last")
			if dlg is ConfirmationDialog:
				var cancel_btn := (dlg as ConfirmationDialog).get_cancel_button()
				if is_instance_valid(cancel_btn):
					_translate_text_prop(cancel_btn, func(): return cancel_btn.text, func(v): cancel_btn.text = v, &"_i18n_pt", &"_i18n_last")
		if node is Control:
			var ctrl := node as Control
			if not ctrl.tooltip_text.is_empty() or ctrl.has_meta(&"_i18n_tip_pt"):
				_translate_text_prop(ctrl, func(): return ctrl.tooltip_text, func(v): ctrl.tooltip_text = v, &"_i18n_tip_pt", &"_i18n_tip_last")
			if ctrl.has_meta(&"specifications"):
				_translate_text_prop(ctrl, func(): return ctrl.get_meta(&"specifications", ""), func(v): ctrl.set_meta(&"specifications", v), &"_i18n_spec_pt", &"_i18n_spec_last")
		for child: Node in node.get_children():
			queue.append(child)


static func _extract_placeholders(s: String) -> Array[String]:
	if _placeholder_re == null:
		_placeholder_re = RegEx.new()
		_placeholder_re.compile("%[0-9.]*[dfsuxX]")
	var out: Array[String] = []
	for m: RegExMatch in _placeholder_re.search_all(s):
		out.append(m.get_string())
	return out


static func validate_catalog() -> Array[String]:
	install()
	var errors: Array[String] = []
	for pt_key: String in _catalog:
		var entry: Dictionary = _catalog[pt_key]
		var expected_ph := _extract_placeholders(pt_key)
		for loc: String in ["en", "es"]:
			var val := str(entry.get(loc, "")).strip_edges()
			if val.is_empty():
				errors.append("Missing %s translation for '%s'" % [loc, pt_key])
			elif _extract_placeholders(val) != expected_ph:
				errors.append("Placeholder mismatch (%s) for '%s': %s vs %s" % [loc, pt_key, _extract_placeholders(val), expected_ph])
	return errors
