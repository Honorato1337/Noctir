extends SceneTree
var game: Node2D
var report: Dictionary
var phase := "before"
var next_stress_us := 0
func _initialize() -> void: call_deferred("run")
func percentile(values: Array[float], fraction: float) -> float:
	return values[clampi(ceili(values.size()*fraction)-1,0,values.size()-1)]
func run() -> void:
	create_timer(240).timeout.connect(func(): push_error("RUNTIME BENCHMARK TIMEOUT"); quit(1))
	if DisplayServer.get_name() == "headless": push_error("Graphical renderer required"); quit(1); return
	var args := OS.get_cmdline_user_args()
	if args.size() > 0: phase = args[0].validate_filename()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	report = {"phase":phase,"engine":Engine.get_version_info().string,"gpu":RenderingServer.get_video_adapter_name(),"cpu":OS.get_processor_name(),"target_fps":60,"minimum_samples":120,"sample_seconds":2.0,"warmup_seconds":1.2,"vsync":false,"cases":[]}
	game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	for experimental in [false,true]:
		for count in [0,48]: await measure(experimental,count)
	await measure(true,80)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tmp/performance"))
	var path := "res://tmp/performance/runtime-"+phase+".json"
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	print("RUNTIME BENCHMARK SAVED ",ProjectSettings.globalize_path(path))
	game.queue_free()
	await process_frame
	quit()
func measure(experimental: bool, count: int) -> void:
	next_stress_us = 0
	game.progression = load("res://scripts/core/progression.gd").new()
	game.rng.seed = 314159
	game.start_run(false,0,"medium","campaign",-1,experimental)
	game.player.set_physics_process(false)
	game.player.immunity = 100000
	game.player.position = Vector2(3300,7450) if experimental else Vector2(800,550)
	game.configure_camera()
	for index in count:
		var point: Vector2 = game.player.position+Vector2.from_angle(index*TAU/maxi(1,count))*Vector2(240,180)
		game.spawn_enemy(false,point)
	var warmup := Time.get_ticks_msec()
	var warm_frame := 0
	while Time.get_ticks_msec()-warmup < 1200:
		stress(count,warm_frame)
		warm_frame += 1
		await process_frame
	var frames: Array[float] = []
	var cpu: Array[float] = []
	var physics: Array[float] = []
	var memory := 0.0
	var draws := 0.0
	var previous := Time.get_ticks_usec()
	var started := Time.get_ticks_msec()
	while frames.size() < 120 or Time.get_ticks_msec()-started < 2000:
		stress(count,frames.size())
		await process_frame
		var now := Time.get_ticks_usec()
		frames.append(float(now-previous)/1000)
		previous = now
		cpu.append(Performance.get_monitor(Performance.TIME_PROCESS)*1000)
		physics.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000)
		memory = maxf(memory,Performance.get_monitor(Performance.MEMORY_STATIC)/1048576)
		draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	frames.sort(); cpu.sort(); physics.sort()
	var mean := 0.0
	for value in frames: mean += value/frames.size()
	var result := {"mode":"canyon" if experimental else "campaign","enemies_initial":count,"sample_count":frames.size(),"mean_frame_ms":mean,"fps":1000/maxf(.001,mean),"p95_ms":percentile(frames,.95),"p99_ms":percentile(frames,.99),"cpu_p95_ms":percentile(cpu,.95),"physics_p95_ms":percentile(physics,.95),"static_memory_peak_mb":memory,"draw_calls_mean":draws/frames.size(),"viewport":str(root.get_visible_rect().size)}
	report.cases.append(result)
	print("RUNTIME CASE ",JSON.stringify(result))

func stress(count: int, frame: int) -> void:
	if count <= 0 or Time.get_ticks_usec() < next_stress_us: return
	next_stress_us = Time.get_ticks_usec()+100000
	for shot in 8: game.shoot(game.player.position,Vector2.from_angle(shot*TAU/8),0,false)
	game.fx.sparks(game.player.position,Color("78fae6"),12,80)
