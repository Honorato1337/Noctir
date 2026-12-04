extends SceneTree
var failures := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, detail: String) -> void:
	print(("PASS: " if ok else "FAIL: ")+detail)
	if not ok: failures += 1
func run() -> void:
	create_timer(60).timeout.connect(func(): quit(1))
	var game = load("res://scenes/main.tscn").instantiate()
	game.smoke_mode = true
	root.add_child(game)
	game.set_physics_process(false)
	game.start_run(false,0,"easy","campaign",-1,true)
	game.player.set_physics_process(false)
	var guide = load("res://scripts/expedition/canyon_guidance.gd").new()
	guide.game = game
	game.expedition.add_child(guide)
	game.canyon_guidance = guide
	guide.set_process(false)
	var ore: Node2D
	for prop in game.expedition.targets.get_children():
		if prop.kind == "ore": ore = prop; break
	game.player.position = ore.position+Vector2(0,80)
	guide._process(.3)
	check(guide.card.visible and guide.topic == 1,"mining guidance appears near an actual ore deposit")
	guide.card.find_children("*","Button",true,false)[0].pressed.emit()
	check(not guide.card.visible and game.preferences.canyon_tips_completed == 0,"hiding a hint does not falsely mark the action learned")
	ore.hurt(100)
	game.loot.collect(0,false)
	guide._process(.3)
	check((game.preferences.canyon_tips_completed & 1) != 0,"collecting a mined resource records the mining discovery")
	var nest = game.expedition.nests[0]
	game.player.position = nest.position+Vector2(0,100)
	guide._process(.3)
	check(guide.card.visible and guide.topic == 2,"nest guidance appears close to a fixed nest")
	nest.hurt(10000)
	guide._process(.3)
	check((game.preferences.canyon_tips_completed & 2) != 0,"destroying a nest records the nest discovery")
	game.elapsed = 10
	game.player.position = Vector2(1600,5880)
	guide._process(.3)
	check(guide.topic == 4 and guide.text.text.contains(game.controls.hint("radio")),"radio hint shows the real input binding")
	game.expedition.radio.open_menu()
	guide._process(.3)
	check(not guide.card.visible,"the hint does not overlap an open radial menu")
	game.expedition.radio.select_category("consumiveis")
	game.loot.slots.assign(["",""])
	game.loot.coins = 1000
	check(game.expedition.radio.request("medkit"),"the contextual radio lesson uses a real order")
	check(game.preferences.canyon_tips_completed == 7,"only real discoveries complete all contextual lessons")
	game.show_station()
	check(not is_instance_valid(game.expedition),"leaving the canyon releases its guidance with the expedition")
	game.queue_free()
	await process_frame
	print("CANYON GUIDANCE RESULT: %d failures" % failures)
	quit(1 if failures else 0)
