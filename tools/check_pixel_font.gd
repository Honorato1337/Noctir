extends SceneTree
func _initialize() -> void:
	var font: FontFile = load("res://fonts/pixelify_sans/PixelifySans.ttf").duplicate()
	font.allow_system_fallback = false
	var missing := ""
	for character in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789ÁÀÂÃÉÊÍÓÔÕÚÜÇáàâãéêíóôõúüç":
		if not font.has_char(character.unicode_at(0)): missing += character
	print("PIXEL FONT family=",font.get_font_name()," antialiasing=",font.antialiasing," missing Portuguese glyphs=",missing)
	quit(1 if not missing.is_empty() else 0)
