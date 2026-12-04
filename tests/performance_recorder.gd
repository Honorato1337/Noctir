extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func run() -> void:
	var recorder = load("res://scripts/core/performance_recorder.gd").new()
	recorder.output_dir = "user://performance-test"
	recorder.begin_session({"mode":"test"})
	for index in 95: recorder.sample_ms(16.2)
	for index in 4: recorder.sample_ms(33.5)
	recorder.sample_ms(120)
	recorder.sample_ms(-1)
	recorder.sample_ms(NAN)
	var summary: Dictionary = recorder.summary()
	check(summary.frames == 100,"invalid samples do not contaminate the histogram")
	check(summary.p95_frame_ms_upper_bound == 17 and summary.p99_frame_ms_upper_bound == 34,"histogram includes slow frames in the correct percentile")
	check(summary.max_frame_ms == 120 and summary.mean_fps < 60,"maximum and average retain frame stalls")
	check(recorder.flush() == OK and FileAccess.file_exists(recorder.last_report_path),"report is written locally as JSON")
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(recorder.last_report_path))
	check(saved is Dictionary and saved.frames == 100 and saved.metadata.mode == "test","JSON report can be read independently")
	recorder.begin_session({"mode":"stall"})
	recorder.sample_ms(1500)
	check(recorder.percentile(.95) >= 1500,"stalls beyond one second retain an honest percentile upper bound")
	recorder.free()
	var settings = load("res://scripts/core/user_settings.gd").new()
	settings.save_path = "user://training-preferences-test.cfg"
	settings.tutorial_offer_seen = true
	settings.tutorial_completed = true
	settings.canyon_tips_completed = 5
	check(settings.save_settings() == OK,"training preferences save atomically")
	var reloaded = load("res://scripts/core/user_settings.gd").new()
	reloaded.save_path = settings.save_path
	check(reloaded.load_settings() == OK and reloaded.tutorial_completed and reloaded.tutorial_offer_seen and reloaded.canyon_tips_completed == 5,"training completion and contextual discoveries survive reload")
	print("PERFORMANCE RECORDER RESULT: %d failures" % failures)
	quit(1 if failures else 0)
