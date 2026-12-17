extends RefCounted

var volume := 80.0
var music_volume := 100.0
var sfx_volume := 100.0
var ui_volume := 100.0
var resolution_index := 1
var fullscreen := false
var keyboard_preset := 0
var keybinds: Dictionary = {}
var touch_mode := 0
var touch_preset := 0
var touch_scale := 1.0
var touch_opacity := 0.85
var touch_custom_offsets: Dictionary = {}
var hand_offsets := {1: {}, 2: {}}

func active_offsets() -> Dictionary:
	return hand_offsets[access.one_hand] if access.one_hand else touch_custom_offsets

func _offset_sections() -> Dictionary:
	return {"touch_hud_offsets": touch_custom_offsets, "touch_left": hand_offsets[1], "touch_right": hand_offsets[2]}
var tutorial_offer_seen := false
var tutorial_completed := false
var canyon_tips_completed := 0
var prologue_seen := false
var shake_intensity := 1.0
var show_damage_numbers := true
var aim_assist := true
# Default assistive options remain active out of the box while allowing opt-out.
const ACCESS_OPTIONS := {
	"text_size": 4, "one_hand": 3, "stick_mode": 3, "auto_attack": 2,
	"magnet": 2, "contrast": 2, "echo_marker": 2,
	"reduce_flashes": 2, "particle_level": 3, "steady_camera": 2,
}
const ACCESS_DEFAULTS := {
	"text_size": 1,
	"one_hand": 0,
	"stick_mode": 1,
	"auto_attack": 0,
	"magnet": 1,
	"contrast": 1, "echo_marker": 1,
	"reduce_flashes": 1,
	"particle_level": 1,
	"steady_camera": 1,
}
const TEXT_SCALES := [1.0, 1.25, 1.5, 2.0]
var access := Dictionary()

func _init() -> void:
	for key in ACCESS_OPTIONS:
		access[key] = ACCESS_DEFAULTS.get(key, 0)

func text_scale() -> float:
	return TEXT_SCALES[access.text_size]

var language := "pt"
var language_chosen := false
const RESOLUTIONS := [Vector2i(960, 600), Vector2i(1152, 720), Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080)]
var muted := false
var played_seconds := 0.0
var save_path := "user://settings.cfg"

func load_settings() -> Error:
	var config := ConfigFile.new()
	var error := config.load(save_path)
	if error != OK:
		return error
	var saved_volume: Variant = config.get_value("audio", "volume", 80.0)
	if (saved_volume is float or saved_volume is int) and is_finite(float(saved_volume)):
		volume = clampf(float(saved_volume), 0, 100)
	var saved_mute: Variant = config.get_value("audio", "muted", false)
	muted = saved_mute if saved_mute is bool else false
	var saved_time: Variant = config.get_value("statistics", "played_seconds", 0.0)
	if (saved_time is float or saved_time is int) and is_finite(float(saved_time)):
		played_seconds = clampf(float(saved_time), 0, 1000000000000)
	for channel: String in ["music", "sfx", "ui"]:
		var value: Variant = config.get_value("audio", channel, 100.0)
		if (value is float or value is int) and is_finite(float(value)):
			set(channel + "_volume", clampf(float(value), 0, 100))
	var resolution: Variant = config.get_value("video", "resolution", 1)
	resolution_index = clampi(resolution, 0, RESOLUTIONS.size()-1) if resolution is int else 1
	var full: Variant = config.get_value("video", "fullscreen", false)
	fullscreen = full if full is bool else false
	var preset: Variant = config.get_value("controls", "preset", 0)
	keyboard_preset = clampi(preset, 0, 1) if preset is int else 0
	var touch: Variant = config.get_value("controls", "touch", 0)
	touch_mode = clampi(touch, 0, 2) if touch is int else 0
	var t_preset: Variant = config.get_value("touch_hud", "preset", 0)
	touch_preset = clampi(t_preset, 0, 3) if t_preset is int else 0
	var t_scale: Variant = config.get_value("touch_hud", "scale", 1.0)
	if (t_scale is float or t_scale is int) and is_finite(float(t_scale)):
		touch_scale = clampf(float(t_scale), 0.75, 1.45)
	var t_opacity: Variant = config.get_value("touch_hud", "opacity", 0.85)
	if (t_opacity is float or t_opacity is int) and is_finite(float(t_opacity)):
		touch_opacity = clampf(float(t_opacity), 0.30, 1.0)
	var sections := _offset_sections()
	for section in sections:
		var offsets: Dictionary = sections[section]
		offsets.clear()
		if not config.has_section(section): continue
		for key: String in config.get_section_keys(section):
			var val: Variant = config.get_value(section, key)
			if val is Vector2 and is_finite(val.x) and is_finite(val.y):
				offsets[key] = Vector2(clampf(val.x, 0.03, 0.97), clampf(val.y, 0.08, 0.94))
	keybinds.clear()
	var seen: Variant = config.get_value("tutorial","offer_seen",false)
	var completed: Variant = config.get_value("tutorial","completed",false)
	var tips: Variant = config.get_value("tutorial","canyon_tips",0)
	tutorial_offer_seen = seen if seen is bool else false
	tutorial_completed = completed if completed is bool else false
	canyon_tips_completed = clampi(tips,0,7) if tips is int else 0
	var saved_prologue: Variant = config.get_value("narrative", "prologue_seen", false)
	prologue_seen = saved_prologue if saved_prologue is bool else false
	for key in ACCESS_OPTIONS:
		var default_val: int = ACCESS_DEFAULTS.get(key, 0)
		# Earlier builds saved automatic fire even when the player never chose it.
		var field: String = "auto_attack_opt_in" if key == "auto_attack" else key
		var value: Variant = config.get_value("accessibility", field, default_val)
		access[key] = value if value is int and value >= 0 and value < ACCESS_OPTIONS[key] else default_val
	var saved_shake: Variant = config.get_value("comfort", "shake_intensity", 1.0)
	if (saved_shake is float or saved_shake is int) and is_finite(float(saved_shake)):
		shake_intensity = clampf(float(saved_shake), 0.0, 1.0)
	var saved_dmg_nums: Variant = config.get_value("comfort", "show_damage_numbers", true)
	show_damage_numbers = saved_dmg_nums if saved_dmg_nums is bool else true
	var saved_aim_assist: Variant = config.get_value("comfort", "aim_assist", true)
	aim_assist = saved_aim_assist if saved_aim_assist is bool else true
	var saved_lang: Variant = config.get_value("language", "code", "pt")
	language = str(saved_lang) if str(saved_lang) in ["pt", "en", "es"] else "pt"
	var saved_lang_chosen: Variant = config.get_value("language", "chosen", false)
	language_chosen = saved_lang_chosen if saved_lang_chosen is bool else false
	if config.has_section("keys"):
		for action: String in config.get_section_keys("keys"):
			var code: Variant = config.get_value("keys", action)
			if code is int and code >= 0 and code < (1 << 25):
				keybinds[action] = code
	return OK

func apply_language() -> void:
	language = preload("res://scripts/core/i18n.gd").set_language(language)


func apply_audio() -> void:
	for channel: String in ["Music", "SFX", "UI"]:
		if AudioServer.get_bus_index(channel) < 0:
			AudioServer.add_bus(AudioServer.bus_count)
			var index := AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, channel)
			AudioServer.set_bus_send(index, "Master")
		var value: float = get(channel.to_lower() + "_volume")
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(channel), linear_to_db(maxf(value / 100.0, 0.0001)))
		AudioServer.set_bus_mute(AudioServer.get_bus_index(channel), value <= 0)
	var master := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(master, linear_to_db(maxf(volume / 100.0, 0.0001)))
	AudioServer.set_bus_mute(master, muted or volume <= 0)

func save_settings() -> Error:
	var config := ConfigFile.new()
	config.set_value("audio", "volume", volume)
	config.set_value("audio", "muted", muted)
	config.set_value("statistics", "played_seconds", played_seconds)
	for channel: String in ["music", "sfx", "ui"]:
		config.set_value("audio", channel, get(channel + "_volume"))
	config.set_value("video", "resolution", resolution_index)
	config.set_value("video", "fullscreen", fullscreen)
	config.set_value("controls", "preset", keyboard_preset)
	config.set_value("controls", "touch", touch_mode)
	config.set_value("touch_hud", "preset", touch_preset)
	config.set_value("touch_hud", "scale", touch_scale)
	config.set_value("touch_hud", "opacity", touch_opacity)
	var sections := _offset_sections()
	for section in sections:
		var offsets: Dictionary = sections[section]
		for key in offsets:
			if offsets[key] is Vector2:
				config.set_value(section, key, offsets[key])
	config.set_value("tutorial","offer_seen",tutorial_offer_seen)
	config.set_value("tutorial","completed",tutorial_completed)
	config.set_value("tutorial","canyon_tips",canyon_tips_completed)
	config.set_value("narrative","prologue_seen",prologue_seen)
	config.set_value("comfort", "shake_intensity", clampf(shake_intensity, 0.0, 1.0))
	config.set_value("comfort", "show_damage_numbers", show_damage_numbers)
	config.set_value("comfort", "aim_assist", aim_assist)
	for key in ACCESS_OPTIONS:
		var field: String = "auto_attack_opt_in" if key == "auto_attack" else key
		config.set_value("accessibility", field, access[key])
	config.set_value("language", "code", language if language in ["pt", "en", "es"] else "pt")
	config.set_value("language", "chosen", language_chosen)
	for action: String in keybinds:
		config.set_value("keys", action, keybinds[action])
	var error := config.save(save_path + ".tmp")
	if error != OK:
		return error
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(save_path + ".tmp"), ProjectSettings.globalize_path(save_path))

func play_time_text() -> String:
	var seconds := int(played_seconds)
	return "%02d:%02d:%02d" % [seconds / 3600, (seconds / 60) % 60, seconds % 60]

func clock_text() -> String:
	var date := Time.get_datetime_dict_from_system()
	return "%02d/%02d/%04d   %02d:%02d:%02d" % [date.day, date.month, date.year, date.hour, date.minute, date.second]

func test_tone() -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 44100
	var frames := 11025
	var data := PackedByteArray()
	data.resize(frames * 2)
	for index in frames:
		var time := float(index) / sound.mix_rate
		var envelope := minf(1, time / 0.01) * minf(1, (0.25 - time) / 0.04)
		var wave := sin(TAU * 660 * time) * 0.2 * envelope
		data.encode_s16(index * 2, int(wave * 32767))
	sound.data = data
	return sound

func desktop_video_available() -> bool:
	return not OS.has_feature("mobile") and not OS.has_feature("web") and DisplayServer.get_name() != "headless"

func apply_video() -> void:
	if not desktop_video_available():
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	if not fullscreen:
		var requested: Vector2i = RESOLUTIONS[resolution_index]
		var area := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
		var available := area.size - Vector2i(24, 60)
		var factor := minf(1, minf(float(available.x) / requested.x, float(available.y) / requested.y))
		var size := Vector2i(Vector2(requested) * factor)
		DisplayServer.window_set_size(size)
		DisplayServer.window_set_position(area.position + (area.size - size) / 2)
