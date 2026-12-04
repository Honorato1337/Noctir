extends Label

# Fit complete words before wrapping; never split a weapon name mid-word.
@export var preferred_size := 22
@export var minimum_size := 16
@export var line_limit := 2
var _fit_pending := false
var _fitting := false

func _ready() -> void:
	autowrap_mode = TextServer.AUTOWRAP_WORD
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_fit()

func set_value(value: String) -> void:
	text = value
	queue_fit()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_RESIZED, NOTIFICATION_THEME_CHANGED] and not _fitting:
		queue_fit()

func queue_fit() -> void:
	if _fit_pending: return
	_fit_pending = true
	call_deferred("fit_to_width")

func fit_to_width() -> void:
	_fit_pending = false
	if not is_inside_tree() or size.x < 1: return
	var font := get_theme_font("font")
	var chosen := minimum_size
	for font_size in range(preferred_size,minimum_size-1,-1):
		var lines := 0
		var complete := true
		for paragraph in text.split("\n"):
			lines += 1
			var used := 0.0
			for word in paragraph.split(" ",false):
				var width := font.get_string_size(word,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
				var space := font.get_string_size(" ",HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x if used > 0 else 0.0
				if width > size.x: complete = false; break
				if used+space+width > size.x:
					lines += 1
					used = width
				else: used += space+width
			if not complete: break
		if complete and lines <= maxi(1,line_limit):
			chosen = font_size
			break
	_fitting = true
	if get_theme_font_size("font_size") != chosen: add_theme_font_size_override("font_size",chosen)
	_fitting = false
