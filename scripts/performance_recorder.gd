extends Node
var game: Node2D
var output_dir := "user://performance"
var last_report_path := ""
var last_error: Error = OK
var active := false
var metadata: Dictionary = {}
var bins := PackedInt64Array()
var frames := 0
var elapsed_ms := 0.0
var maximum_ms := 0.0
var memory_mb := 0.0
var previous_us := 0
var monitor_clock := 0.0
var sequence := 0
var room_key := ""
func _ready() -> void:
	if game.smoke_mode: set_process(false)
func begin_session(data: Dictionary) -> void:
	metadata = data.duplicate(true)
	bins.resize(1001)
	bins.fill(0)
	frames = 0
	elapsed_ms = 0
	maximum_ms = 0
	memory_mb = 0
	active = true
func sample_ms(value: float) -> void:
	if not is_finite(value) or value <= 0: return
	frames += 1
	elapsed_ms += value
	maximum_ms = maxf(maximum_ms,value)
	bins[clampi(ceili(value),0,1000)] += 1
func percentile(fraction: float) -> int:
	var target := ceili(frames*fraction)
	var total := 0
	for index in bins.size():
		total += bins[index]
		if total >= target: return ceili(maximum_ms) if index == 1000 else index
	return 0
func summary() -> Dictionary:
	return {"metadata":metadata,"frames":frames,"mean_fps":frames*1000/maxf(.001,elapsed_ms),"mean_frame_ms":elapsed_ms/maxi(1,frames),"p95_frame_ms_upper_bound":percentile(.95),"p99_frame_ms_upper_bound":percentile(.99),"max_frame_ms":maximum_ms,"static_memory_peak_mb":memory_mb,"histogram_resolution_ms":1,"percentile_bucket_limit_ms":1000}
func flush() -> Error:
	if not active: return OK
	active = false
	if frames == 0: return OK
	var error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))
	if error != OK: last_error = error; return error
	sequence += 1
	var name := "%s-%s-%d.json" % [Time.get_datetime_string_from_system().replace(":","-"),str(metadata.get("mode","run")),sequence]
	var path := output_dir.path_join(name)
	var file := FileAccess.open(path,FileAccess.WRITE)
	if file == null: last_error = FileAccess.get_open_error(); return last_error
	file.store_string(JSON.stringify(summary(),"\t"))
	file.close()
	last_report_path = ProjectSettings.globalize_path(path)
	last_error = OK
	return OK
func _process(delta: float) -> void:
	var now := Time.get_ticks_usec()
	var eligible: bool = game.run_active and not game.practice_mode
	var key := "%s:%d:%s" % [game.run_mode,game.room,str(game.experimental_mode)]
	var zone := "superfície"
	if game.experimental_mode and is_instance_valid(game.expedition) and game.expedition.in_dungeon(): zone = "dungeon-%d" % game.expedition.dungeons.index
	key += ":"+zone
	if active and (not eligible or key != room_key): flush()
	if eligible and game.state == "playing" and not active:
		room_key = key
		begin_session({"version":str(ProjectSettings.get_setting("application/config/version")),"mode":"canyon" if game.experimental_mode else game.run_mode,"room":game.room,"difficulty":game.run_difficulty,"viewport":str(get_viewport().get_visible_rect().size),"gpu":RenderingServer.get_video_adapter_name(),"developer":game.developer_unlocked})
		previous_us = now
		metadata["zone"] = zone
	if active and game.state == "playing" and previous_us > 0: sample_ms(float(now-previous_us)/1000)
	previous_us = now
	monitor_clock += delta
	if active and monitor_clock >= .5:
		memory_mb = maxf(memory_mb,Performance.get_monitor(Performance.MEMORY_STATIC)/1048576)
		monitor_clock = 0
func _exit_tree() -> void:
	flush()
