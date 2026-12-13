extends Node2D
const I18n = preload("res://scripts/core/i18n.gd")
const Preview = preload("res://scripts/ui/ui_pixel_preview.gd")
const Weapons = preload("res://scripts/combat/weapon_catalog.gd")
const THEME = preload("res://ui_theme.tres")
const TITLES := ["MOVIMENTO","COMBATE","DASH","CONSUMÍVEL","EQUIPAMENTO","ECO"]
var game: Node2D
var saved_profile: RefCounted
var saved_values: Dictionary = {}
var saved_contract: Dictionary = {}
var continuation: Array = []
var step := 0
var step_time := 0.0
var completed := false
var restored := false
var goal := Vector2.ZERO
var target: Node2D
var before_health := 0
var ui: CanvasLayer
var card: PanelContainer
var heading: Label
var instruction: Label
var counter: Label
var image: Control
var leave_button: Button
var complete_button: Button
var device := ""
var help_shown := false
var auto_lesson := false
var approach_distance := 0.0
var drill_button: Button

func waiting_for_approach() -> bool:
	return step == 1 and is_instance_valid(target) and game.player.position.distance_to(target.position) > approach_distance

func practice_departure() -> void:
	if not completed or game.state != "playing": return
	game.loot.coins = 120
	game.loot.slots.assign(["medkit", ""])
	game.finish_arena()
	card.hide()

static func words(parent: Node,text: String,size: int = 20) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size",size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	parent.add_child(label)
	return label

static func offer(game: Node2D, args: Array) -> void:
	game.close_panel()
	game.state = "training_offer"
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.theme = THEME
	game.get_node("UI/ScreenHost").add_child(root)
	game.panel = root
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color("0a101b")
	root.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 480
	box.add_theme_constant_override("separation",16)
	center.add_child(box)
	words(box,I18n.t("ANTES DA PRIMEIRA EXPEDIÇÃO"),26)
	var preview := Preview.new()
	preview.custom_minimum_size = Vector2(0,100)
	preview.texture = game.Progression.Skins.DATA.astronaut.frames.get_frame_texture(&"walk",0)
	box.add_child(preview)
	words(box,I18n.t("Pratique os comandos em um treino seguro e curto."),20)
	for choice in [["COMEÇAR TREINO",true],["PULAR E EMBARCAR",false]]:
		var button := Button.new()
		button.name = "BeginTraining" if choice[1] else "SkipTraining"
		button.text = I18n.t(choice[0])
		button.custom_minimum_size.y = 50
		button.pressed.connect(choose_offer.bind(game,args,choice[1]))
		box.add_child(button)
		if choice[1]: button.grab_focus()
	var back := Button.new()
	back.name = "BackButton"
	back.text = I18n.t("VOLTAR À ESTAÇÃO")
	back.custom_minimum_size.y = 44
	back.pressed.connect(game.show_station)
	box.add_child(back)

static func choose_offer(game: Node2D,args: Array,learn: bool) -> void:
	game.preferences.tutorial_offer_seen = true
	game.save_preferences()
	if learn: game.start_training(args)
	else: game.callv("start_run",args)

func begin(args: Array) -> void:
	continuation = args.duplicate()
	saved_profile = game.progression
	for key in ["developer_unlocked","practice_mode","practice_invincible","developer_run","score","kills","best","run_reward","run_space_reward","run_banked_score","run_chances_left","run_mode","run_difficulty","room","planet_index"]:
		saved_values[key] = game.get(key)
	for key in ["enabled","kind","progress","target","reward","completed","expired","previous_kind","save_pending","retry_clock"]:
		saved_contract[key] = game.contracts.get(key)
	game.developer_session.suspended = true
	game.developer_unlocked = false
	game.progression = game.Progression.new()
	game.progression.store.temporary = true
	game.preferences.tutorial_offer_seen = true
	game.save_preferences()
	game.start_run(false,0,"easy","campaign",-1,false,true)
	game.practice_invincible = true
	game.player.pickup_bonus = 0
	game.pending = 0
	game.loot.coins = 0
	game.loot.slots.assign(["",""])
	game.deployables.inventory = ""
	game.deployables.clear_room()
	game.message_time = 0
	game.clear_container(game.enemies)
	build_ui()
	enter_step(0)

func build_ui() -> void:
	ui = CanvasLayer.new()
	ui.layer = 9
	add_child(ui)
	card = PanelContainer.new()
	card.theme = THEME
	card.custom_minimum_size.x = 500
	card.add_theme_stylebox_override("panel",game.get_node("UI/HUD").visual_hud.panel_style())
	ui.add_child(card)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation",8)
	card.add_child(rows)
	var top := HBoxContainer.new()
	rows.add_child(top)
	counter = words(top,"",18)
	counter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	leave_button = Button.new()
	leave_button.name = "LeaveTraining"
	leave_button.text = I18n.t("PULAR TREINO")
	leave_button.custom_minimum_size.y = 36
	leave_button.add_theme_font_size_override("font_size",16)
	leave_button.pressed.connect(leave.bind(false))
	top.add_child(leave_button)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",16)
	rows.add_child(row)
	image = Preview.new()
	image.custom_minimum_size = Vector2(80,80)
	row.add_child(image)
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(texts)
	heading = words(texts,"",22)
	instruction = words(texts,"",19)
	instruction.custom_minimum_size.x = 350
	complete_button = Button.new()
	complete_button.name = "FinishTraining"
	complete_button.text = I18n.t("EMBARCAR" if not continuation.is_empty() else "VOLTAR À ESTAÇÃO")
	complete_button.custom_minimum_size.y = 44
	complete_button.pressed.connect(leave.bind(true))
	complete_button.hide()
	rows.add_child(complete_button)
	drill_button = Button.new()
	drill_button.name = "PracticeDeparture"
	drill_button.text = I18n.t("PRATICAR EXTRAÇÃO E LOJA")
	drill_button.custom_minimum_size.y = 52
	drill_button.pressed.connect(practice_departure)
	drill_button.hide()
	rows.add_child(drill_button)

func _process(_delta: float) -> void:
	if not is_instance_valid(card): return
	card.visible = game.state == "playing"
	card.position = Vector2((get_viewport_rect().size.x-500)*.5,84)
	card.size.x = 500
	if device != game.controls.last_device or auto_lesson != game.controls.auto_attack_enabled():
		auto_lesson = game.controls.auto_attack_enabled()
		device = game.controls.last_device
		refresh_instruction()

func enter_step(value: int) -> void:
	step = value
	step_time = 0
	help_shown = false
	game.message_time = 0
	if value >= TITLES.size(): finish_training(); return
	counter.text = I18n.t("TREINO  %d / %d" % [value+1,TITLES.size()])
	heading.text = I18n.t(TITLES[value])
	match value:
		0: goal = game.player.position+Vector2(130,0)
		1:
			var at: Vector2 = game.player.position+Vector2(190,0)
			if game.blocked(at,20): at = game.player.position+Vector2(0,150)
			game.spawn_enemy(false,at)
			target = game.enemies.get_child(-1)
			target.set_physics_process(false)
			approach_distance = game.player.position.distance_to(at) - 45.0
			target.health = 2
			target.max_health = 2
		2:
			game.loot.reset_run()
			game.player.dash_cd = 0
			game.player.dash_time = 0
		3:
			game.player.health = maxi(1,game.player.max_health-2)
			before_health = game.player.health
			game.loot.slots.assign(["medkit",""])
		4:
			game.deployables.clear_room()
			game.deployables.inventory = "mine"
		5:
			game.player.history.clear()
			game.player.rewind_ready = true
			game.player.echo_frames.clear()
	refresh_instruction()
	queue_redraw()

func refresh_instruction() -> void:
	if completed or not is_instance_valid(instruction): return
	var controls = game.controls
	var move := I18n.t("ANALÓGICO ESQUERDO") if controls.last_device == "joypad" else "%s / %s / %s / %s" % [controls.hint("up"),controls.hint("left"),controls.hint("down"),controls.hint("right")]
	var messages := [
		I18n.tf("[%s] Chegue à marca no chão.", [move]),
		I18n.tf("[%s] Mire e acerte o alvo de treino.", [controls.hint("fire")]),
		I18n.tf("[%s] Use o dash para avançar rapidamente.", [controls.hint("dash")]),
		I18n.tf("[%s] Use o kit para recuperar os corações.", [controls.hint("slot_one")]),
		I18n.tf("[%s] Coloque a mina em uma área livre.", [controls.hint("slot_three")]),
		I18n.tf("Mova-se por um instante. [%s] Crie o Eco do seu passado.", [controls.hint("rewind")]),
	]
	var touch: bool = controls.touch_enabled() and controls.last_device != "joypad"
	if touch:
		messages[0] = I18n.t("Use o direcional para chegar à marca.")
		messages[1] = I18n.t("Arraste o controle de mira em direção ao alvo.")
		messages[2] = I18n.t("Toque em DASH para avançar rapidamente.")
		messages[3] = I18n.t("Toque no slot 1 para recuperar vida.")
		messages[4] = I18n.t("Toque no slot 3 em uma área livre.")
		messages[5] = I18n.t("Mova-se por um instante e toque em ECO.")
	if controls.auto_attack_enabled():
		messages[1] = I18n.t("Aproxime-se do alvo para disparar automaticamente.")
	instruction.text = messages[step]
	if help_shown:
		var help := [
			I18n.t("Siga o losango azul no chão."),
			I18n.t("Aponte o cursor para a criatura e segure o tiro."),
			I18n.t("Você pode usar o dash parado ou enquanto anda."),
			I18n.t("O kit azul está no primeiro slot, à direita."),
			I18n.t("A mina laranja ocupa o terceiro slot."),
			I18n.t("Ande por um segundo antes de usar o Eco."),
		]
		if controls.last_device == "joypad": help[1] = I18n.t("Aponte com o analógico direito e segure o gatilho direito.")
		if touch:
			help[1] = I18n.t("Mantenha o direcional de mira apontado para o alvo.")
			help[3] = I18n.t("Use o kit azul no primeiro slot.")
		if controls.auto_attack_enabled():
			help[1] = I18n.t("Ande na direção do alvo até o disparo começar.")
		instruction.text += "\n"+help[step]
	if step in [0,2]: image.texture = game.player.visual.sprite_frames.get_frame_texture(&"walk",0)
	elif step == 1: image.texture = Weapons.icon("original")
	elif step == 3: image.texture = game.loot.ICONS.medkit
	elif step == 4: image.texture = game.loot.ICONS.mine
	else: image.texture = preload("res://assets/items/echo_32x32.png")

func tick(delta: float) -> void:
	game.message_time = maxf(0,game.message_time-delta)
	if completed: return
	step_time += delta
	if step_time >= 12 and not help_shown:
		help_shown = true
		refresh_instruction()
	if step_time < .2: return
	var done := false
	match step:
		0: done = game.player.position.distance_to(goal) < 30
		1: done = not is_instance_valid(target) or target.is_queued_for_deletion()
		2: done = game.player.dash_cd > 0
		3: done = game.loot.slots[0] != "medkit" and game.player.health > before_health
		4: done = not game.deployables.placed.is_empty()
		5: done = not game.player.rewind_ready
	if done: enter_step(step+1)

func finish_training() -> void:
	completed = true
	counter.text = I18n.t("TREINO  6 / 6")
	heading.text = I18n.t("PRONTO PARA A EXPEDIÇÃO")
	instruction.text = I18n.t("Treino opcional com 15 s para embarcar e 20 s para comprar.")
	image.texture = game.player.visual.sprite_frames.get_frame_texture(&"walk",0)
	leave_button.hide()
	drill_button.show()
	complete_button.show()
	complete_button.grab_focus()
	var previous: bool = game.preferences.tutorial_completed
	game.preferences.tutorial_completed = true
	if not game.smoke_mode and game.preferences.save_settings() != OK:
		game.preferences.tutorial_completed = previous
		instruction.text = I18n.t("Treino concluído nesta sessão. Não foi possível gravar o registro.")

func leave(_finished: bool = false) -> void:
	var args := continuation.duplicate()
	game.show_station()
	if not args.is_empty(): game.callv("start_run",args)

func restore() -> void:
	if restored: return
	restored = true
	if is_instance_valid(card): card.hide()
	game.progression = saved_profile
	for key in saved_values: game.set(key,saved_values[key])
	for key in saved_contract: game.contracts.set(key,saved_contract[key])
	game.developer_session.suspended = false
	game.run_active = false
	game.loot.reset_run()
	game.deployables.clear_room()
	game.clear_container(game.enemies)
	game.clear_container(game.bullets)
	if is_instance_valid(game.player):
		game.remove_child(game.player)
		game.player.queue_free()
		game.player = null

func _draw() -> void:
	if step != 0 or completed: return
	var points := PackedVector2Array([goal+Vector2(0,-22),goal+Vector2(22,0),goal+Vector2(0,22),goal+Vector2(-22,0),goal+Vector2(0,-22)])
	draw_polyline(points,Color("78fae6"),3)
