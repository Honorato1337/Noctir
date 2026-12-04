extends RefCounted
var expedition: Node2D
var clock := 0.0
var sweep_clock := 0.0
var miniboss_clock := 70.0
var last_nest_time := 0.0
var pressure := 0
func tick(delta: float) -> void:
	var game = expedition.game
	var pressure_interval := 50.0 if int(game.progression.crafted.get("mars_dampener",0)) > 0 else 40.0
	pressure = clampi(int((game.elapsed-last_nest_time)/pressure_interval),0,5)
	if expedition.boss_started and (not is_instance_valid(expedition.final_boss) or expedition.final_boss.is_queued_for_deletion()): return
	clock -= delta
	# Keep the canyon threatening without allowing the director, nests and timed
	# surges to fill almost the entire global enemy cap at once.
	var target := mini(expedition.enemy_limit()-10,roundi(20*float(game.difficulty().waves))+pressure*3+mini(10,int(game.elapsed/120)*2))
	if clock <= 0:
		clock = maxf(.55,.9-pressure*.07)
		for count in 3:
			if game.enemies.get_child_count()+expedition.warnings.size() < target: expedition.queue_spawn(game.player.position)
	miniboss_clock -= delta
	if miniboss_clock <= 0 and not expedition.boss_started:
		var already := false
		for enemy in game.enemies.get_children():
			if enemy.boss: already = true; break
		if already: miniboss_clock = 5
		else:
			# Reserve an advertised spawn instead of starving the miniboss when
			# the common horde has filled the shared budget.
			if expedition.warnings.size() >= 16: expedition.warnings.pop_back()
			miniboss_clock = maxf(45,80-pressure*5) if expedition.queue_spawn(game.player.position,null,true) else .5
	sweep_clock += delta
	if sweep_clock >= 1:
		sweep_clock = 0
		var far := maxf(1600,game.get_viewport_rect().size.length()+300)
		for enemy in game.enemies.get_children():
			if not enemy.boss and enemy.age > 10 and enemy.position.distance_squared_to(game.player.position) > far*far: enemy.queue_free()
