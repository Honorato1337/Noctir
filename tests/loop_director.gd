extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool,text: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+text)
	if not ok: failures += 1
func run() -> void:
	create_timer(120).timeout.connect(func(): quit(1))
	var game = load("res://scenes/main.tscn").instantiate(); game.smoke_mode = true; root.add_child(game); game.set_physics_process(false)
	game.start_run(false,0,"medium","campaign",-1,true); game.player.set_physics_process(false)
	var exp = game.expedition
	for tick in 20: game.elapsed += .5; exp.tick(.5)
	check(game.enemies.get_child_count() >= 24,"continuous hordes reach campaign-like density early in the canyon")
	for tick in 180: game.elapsed += .5; exp.tick(.5)
	check(exp.director.pressure >= 2,"leaving nests alive increases time pressure")
	check(game.enemies.get_child_count()+exp.warnings.size() <= game.mob_limit() and exp.warnings.size() <= 16,"hordes respect the global enemy budget and warning cap")
	check(game.enemies.get_children().any(func(enemy): return enemy.boss),"prolonged exploration introduces an actual miniboss")
	var nest = exp.nests[0]
	nest.spawn_budget = 0; nest.spawn_clock = 0
	game.clear_container(game.enemies); exp.warnings.clear(); exp.tick(.1)
	check(exp.warnings.any(func(warning): return warning.owner == nest),"a living nest remains active after its old finite budget is exhausted")
	nest.hurt(100000); exp.tick(.1)
	check(exp.director.pressure == 0,"destroying a nest relieves the accumulated delay penalty")
	game.progression.crafted.mars_dampener = 1
	game.elapsed += 45
	exp.director.tick(0)
	check(exp.director.pressure == 0,"the seismic dampener holds pressure past the default 40 seconds")
	game.elapsed += 5
	exp.director.tick(0)
	check(exp.director.pressure == 1,"the next pressure step starts after 50 seconds with the module")
	game.queue_free(); await process_frame; await process_frame
	print("LOOP DIRECTOR RESULT: %d failures" % failures); quit(1 if failures else 0)
