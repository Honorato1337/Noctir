extends Node2D
const ENTRIES := [Vector2(650,5050),Vector2(6250,4620),Vector2(5450,1050)]
const NAMES := ["HAB-03 / SUBSOLO","MINA SECUNDÁRIA","LABORATÓRIO DO SINAL"]
var game: Node2D
var expedition: Node2D
var inside := false
var index := -1
var used: Array[int] = []
var completed: Array[int] = []
var stash: Node2D
var original_arena: Node2D
var targets: Node2D
var saved: Dictionary = {}
var boss: Node2D
var boss_started := false
var guardian_spawned := false
var cleared := false
var wave_clock := 0.0
var population := 0
var warnings: Array[Dictionary] = []
var hint: Label
func _ready() -> void:
	var layer := CanvasLayer.new(); layer.layer = 6; add_child(layer)
	hint = Label.new(); hint.theme = preload("res://ui_theme.tres"); hint.add_theme_font_size_override("font_size",18); hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; layer.add_child(hint)
	for entry in ENTRIES:
		var marker := preload("res://scripts/expedition/dungeon_entrance_art.gd").new(); marker.position = entry; add_child(marker)
func nearest_entry() -> int:
	for entry_index in ENTRIES.size():
		if game.player.position.distance_squared_to(ENTRIES[entry_index]) < 120*120: return entry_index
	return -1
func enter(entry_index: int) -> bool:
	if inside or entry_index in used or game.state != "playing" or entry_index < 0 or entry_index >= ENTRIES.size(): return false
	if not expedition.radio.delivery.is_empty(): game.message = "Aguarde a entrega do comunicador antes de entrar."; game.message_time = 2; return false
	expedition.radio.close_menu()
	used.append(entry_index); index = entry_index
	saved = {"arena":game.arena,"obstacles":game.obstacles.duplicate(),"hazards":game.hazards.duplicate(),"portal":game.portal,"player":game.player.position,"boss_ref":game.boss_ref,"pending":game.pending,"drops":game.loot.drops.duplicate(true)}
	stash = Node2D.new(); stash.process_mode = Node.PROCESS_MODE_DISABLED; add_child(stash); stash.hide()
	original_arena = game.get_node("Arena"); game.remove_child(original_arena); stash.add_child(original_arena)
	for enemy in game.enemies.get_children(): game.enemies.remove_child(enemy); stash.add_child(enemy)
	game.clear_container(game.bullets); game.loot.drops.clear(); game.pending = 0
	expedition.targets.hide(); expedition.targets.process_mode = Node.PROCESS_MODE_DISABLED
	var layout := preload("res://scripts/expedition/dungeon_layout.gd").new(); layout.variant = entry_index; layout.name = "Arena"; layout.z_index = -1; game.add_child(layout)
	game.terrain_layout = layout; layout.apply_to(game)
	targets = Node2D.new(); add_child(targets)
	for resource_index in 16:
		var point := Vector2(144+(resource_index%4)*240,112+(resource_index/4)*384)
		if game.blocked(point,24): continue
		var prop := preload("res://scripts/expedition/expedition_prop.gd").new(); prop.game = game; prop.kind = "ore"; prop.dungeon_ore = true; prop.resource_key = preload("res://scripts/expedition/resource_catalog.gd").ore_for(game.planet_index,resource_index); prop.position = point; targets.add_child(prop)
	inside = true; boss_started = false; guardian_spawned = false; cleared = false; population = 0; wave_clock = 0; warnings.clear()
	game.player.history.clear(); game.player.echo_frames.clear(); game.player.immunity = maxf(game.player.immunity,1.2)
	game.configure_camera(); game.target_grid_frame = -1
	game.message = NAMES[index]+" / RECURSOS EM DOBRO / ENCONTRE O MINIBOSS"; game.message_time = 4
	expedition.queue_redraw()
	queue_redraw()
	return true
func leave() -> void:
	if not inside: return
	inside = false
	warnings.clear()
	game.clear_container(game.enemies); game.clear_container(game.bullets)
	var layout := game.get_node("Arena"); game.remove_child(layout); layout.queue_free()
	stash.remove_child(original_arena); game.add_child(original_arena)
	for enemy in stash.get_children(): stash.remove_child(enemy); game.enemies.add_child(enemy)
	stash.queue_free()
	remove_child(targets)
	targets.queue_free()
	targets = null
	expedition.targets.show(); expedition.targets.process_mode = Node.PROCESS_MODE_INHERIT
	game.arena = saved.arena; game.obstacles.assign(saved.obstacles); game.hazards.assign(saved.hazards); game.portal = saved.portal; game.boss_ref = saved.boss_ref; game.pending = saved.pending; game.player.position = saved.player; game.loot.drops.assign(saved.drops); game.terrain_layout = original_arena
	game.player.history.clear(); game.player.echo_frames.clear(); game.player.immunity = maxf(game.player.immunity,1.2)
	game.target_grid_frame = -1; game.configure_camera()
	game.message = "RETORNO AO CANYON / A PRESSÃO CONTINUA"; game.message_time = 3
	expedition.queue_redraw()
	queue_redraw()
func tick(delta: float) -> void:
	if game.state != "playing": hint.hide(); return
	hint.show(); hint.position = Vector2(0,get_viewport_rect().size.y-116); hint.size.x = get_viewport_rect().size.x
	if not inside:
		var entry_index := nearest_entry()
		hint.text = ""
		if entry_index >= 0:
			hint.text = "DUNGEON EXPLORADA NESTA RUN" if entry_index in used else "[%s] ENTRAR / %s" % [game.controls.hint("interact"),NAMES[entry_index]]
			if Input.is_action_just_pressed("interact") and game.combat_input_allowed("interact") and not expedition.radio.menu_open: enter(entry_index)
		return
	var at_exit: bool = game.player.position.distance_to(Vector2(512,1376)) < 100
	hint.text = "[%s] VOLTAR AO CANYON" % game.controls.hint("interact") if at_exit else ("DUNGEON CONCLUÍDA / RECOLHA OS RECURSOS" if cleared else "DUNGEON / ELIMINE O MINIBOSS AO NORTE")
	if at_exit and Input.is_action_just_pressed("interact") and game.combat_input_allowed("interact"): leave(); return
	for warning_index in range(warnings.size()-1,-1,-1):
		var warning: Dictionary = warnings[warning_index]
		warning.left -= delta
		if warning.left > 0: continue
		game.spawn_enemy(warning.boss,warning.pos)
		if warning.boss: boss = game.boss_ref; guardian_spawned = true
		warnings.remove_at(warning_index)
	wave_clock -= delta
	if not boss_started and population < 20 and wave_clock <= 0:
		wave_clock = 2.2
		var gates: Array[Vector2] = game.get_node("Arena").spawn_gates()
		for count in 3:
			if game.enemies.get_child_count()+warnings.size() >= mini(40,game.mob_limit()-1): break
			var point: Vector2 = gates[posmod(population,gates.size())]
			if point.distance_to(game.player.position) > 130: warnings.append({"pos":point,"left":.7,"boss":false}); population += 1
	if not boss_started and game.player.position.y < 340:
		boss_started = true; warnings.append({"pos":Vector2(512,160),"left":1.2,"boss":true})
		game.message = "GUARDIÃO DO SUBSOLO"; game.message_time = 3
	if guardian_spawned and not cleared and (not is_instance_valid(boss) or boss.is_queued_for_deletion()) and game.enemies.get_child_count() == 0 and warnings.is_empty():
		cleared = true; completed.append(index)
		var supplies := 16 if int(game.progression.crafted.get("mars_salvage",0)) > 0 else 12
		for material in ["scrap","biomass"]: game.loot.drops.append({"pos":game.player.position+Vector2(24 if material == "scrap" else -24,0),"type":"material","key":material,"value":supplies,"age":0.0})
		game.loot.roll_diagram(game.player.position,.02)
		game.loot.roll_document(game.player.position,.08)
		game.loot.coins += 30
		game.message = "DUNGEON CONCLUÍDA / SUPRIMENTOS RECUPERADOS"; game.message_time = 4
	queue_redraw()
func _draw() -> void:
	for warning in warnings: draw_arc(warning.pos,34 if warning.boss else 24,0,TAU,20,Color("ffaa6e"),3)
func _process(_delta: float) -> void:
	if is_instance_valid(hint) and game.state != "playing": hint.hide()
