extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	print(("PASS: " if ok else "FAIL: ") + label)
	if not ok: failures += 1

func run() -> void:
	var g = load("res://scenes/main.tscn").instantiate()
	g.smoke_mode = true
	root.add_child(g)
	g.set_physics_process(false)
	for mobile in [false,true]:
		g.mobile_profile_override = mobile
		g.start_run()
		g.player.set_physics_process(false)
		for i in 120: g._physics_process(1.0/60)
		check(g.enemies.get_child_count() == (8 if mobile else 12), "opening group")
		check(g.enemies.get_children().all(func(e): return not e.mutant), "introduces pursuit first")
		for i in 300: g._physics_process(1.0/60)
		check(g.enemies.get_children().any(func(e): return e.mutant and e.mutant.species == &"spitter"), "next group introduces fan")
		for i in 300: g._physics_process(1.0/60)
		check(g.pending == 0 and g.enemies.get_child_count() == g.wave_total, "full wave preserves total")
		check(g.enemies.get_children().any(func(e): return e.mutant and e.mutant.species == &"ember"), "last group introduces eruptions")
	var p = g.player
	g.room = 1
	g.start_room()
	check(g.director.signal_at.is_finite(),"optional reachable beacon")
	if g.director.signal_at.is_finite():
		p.position = g.director.signal_at
		g.director.tick(.1)
		g.open_shop()
		check(g.shop_stock[0].key == "speed" and g.shop_left == 20, "signal targets Vigia without adding shop time")
		check(g.panel.summary_for(g,0).contains("Tiro de retorno"),"evolution on offer")
	g.close_panel()
	g.room = 0
	g.start_room()
	var at := Vector2(960,680)
	p.position = at
	p.clock = 2
	for key in ["speed","spread","damage","rate"]: g.apply_upgrade(key)
	g.spawn_enemy(false,at+Vector2(35,0))
	var e = g.enemies.get_child(-1)
	e.health = 100
	p.precision_ready = true
	var bullet = p.spawn_weapon_shot(at,Vector2.RIGHT,1,false,"original",1)
	bullet._physics_process(0)
	check(e.has_meta("return_until"),"Vigia marks after dash")
	var replay = p.spawn_weapon_shot(at,Vector2.RIGHT,1,true,"original",1)
	replay._physics_process(0)
	check(not e.has_meta("return_until") and not replay.is_queued_for_deletion(),"echo consumes mark for one pierce")
	var pull = p.spawn_weapon_shot(at,Vector2.RIGHT,1,true,"shotgun",1)
	pull._physics_process(0)
	check(e.position.x < at.x+35,"shotgun echo pulls")
	g.spawn_enemy(false,at+Vector2(30,40))
	var neighbor = g.enemies.get_child(-1)
	neighbor.health = 100
	p.evolution.laser_hit(g,e,false,1)
	p.evolution.laser_hit(g,e,true,1)
	p.evolution.laser_hit(g,e,true,1)
	check(neighbor.health == 99,"laser crossfire has cooldown")
	p.evolution.leave_blade(g,e.position)
	p.evolution.tick(p)
	var hp: float = e.health
	p.evolution.tick(p)
	check(hp < 97 and hp == e.health,"saw trail hits once per section")
	p.clock += 1
	p.evolution.tick(p)
	check(p.evolution.blades.is_empty(),"saw trail expires")
	p.weapon_id = "minigun"
	p.echo_frames.assign([{"t":0.0,"pos":at,"shots":[],"weapon_id":"minigun","spin":0.5,"aim":Vector2.RIGHT}])
	p._physics_process(0.016)
	check(p.minigun_spin_time >= 0.5,"replay restores spin")
	g.start_run(false,0,"medium","endless")
	g.survival.wave = 2
	g.survival.start_wave()
	check(g.director.signal_at.is_finite() and g.chosen_upgrades.is_empty(),"Pluto third wave and fresh loadout")
	g.director.tick(19)
	check(not g.director.reward and not g.director.signal_at.is_finite(),"missed signal expires")
	g.queue_free()
	await process_frame
	quit(failures)
