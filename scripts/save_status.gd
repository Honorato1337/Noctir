extends CanvasLayer

const HELMET = preload("res://assets/environment/save_helmet.svg")
const INDICATOR_TIME := 0.85

var game: Node2D
var banner: PanelContainer
var status: Label
var compact_notice: Button
var exit_dialog: ConfirmationDialog
var retry_clock := 0.0
var resume_after_exit := false
var indicator: TextureRect
var helmet_frame: AtlasTexture
var indicator_time := 0.0

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	helmet_frame = AtlasTexture.new()
	helmet_frame.atlas = HELMET
	helmet_frame.region = Rect2(0,0,16,16)
	indicator = TextureRect.new()
	indicator.texture = helmet_frame
	indicator.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	indicator.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	indicator.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(indicator)
	indicator.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	indicator.offset_left = -52
	indicator.offset_right = -20
	indicator.offset_top = -90
	indicator.offset_bottom = -58
	indicator.hide()
	banner = PanelContainer.new()
	banner.theme = preload("res://ui_theme.tres")
	banner.position = Vector2(16, 8)
	banner.size = Vector2(800, 0)
	add_child(banner)
	var row := HBoxContainer.new()
	banner.add_child(row)
	status = Label.new()
	status.custom_minimum_size.x = 450
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size", 18)
	row.add_child(status)
	compact_notice = add_button(self, "PROGRESSO NÃO SALVO / ESC", game.pause_run)
	compact_notice.theme = banner.theme
	compact_notice.position = Vector2(16, 88)
	exit_dialog = ConfirmationDialog.new()
	exit_dialog.theme = banner.theme
	exit_dialog.get_label().autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	exit_dialog.get_label().custom_minimum_size.x = 600
	exit_dialog.title = "Progresso ainda não salvo"
	exit_dialog.ok_button_text = "CONTINUAR JOGANDO"
	exit_dialog.get_cancel_button().hide()
	exit_dialog.confirmed.connect(resume_game)
	exit_dialog.canceled.connect(resume_game)
	exit_dialog.add_button("SAIR MESMO ASSIM", true, "discard")
	exit_dialog.custom_action.connect(func(action: StringName):
		if action == &"discard": game.force_quit())
	add_child(exit_dialog)
	if game.progression.store.temporary: call_deferred("offer_temporary_session")

func add_button(parent: Node, text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 40
	button.add_theme_font_size_override("font_size", 18)
	button.pressed.connect(action)
	parent.add_child(button)
	return button

func message() -> String:
	if game.progression.store.temporary:
		return "SESSÃO TEMPORÁRIA / progresso não será salvo. Arquivos anteriores preservados."
	if game.has_pending_rewards(): return "RECOMPENSAS PENDENTES / o jogo tentará salvar novamente."
	if game.progression.last_save_error != OK: return "FALHA AO SALVAR / compras não confirmadas foram revertidas."
	return game.progression.store.notice

func _process(delta: float) -> void:
	if not is_instance_valid(game): return
	if indicator_time > 0.0:
		indicator_time = maxf(0.0,indicator_time-delta)
		var step := clampi(int((1.0-indicator_time/INDICATOR_TIME)*5.0),0,4)
		helmet_frame.region = Rect2((step%4)*16,0,16,16)
		if indicator_time == 0.0: indicator.hide()
	status.text = message()
	var active: bool = game.state in ["playing", "cleared", "exit", "station"]
	banner.visible = not status.text.is_empty() and not active and game.state != "paused"
	compact_notice.visible = not status.text.is_empty() and active
	compact_notice.text = "SESSÃO TEMPORÁRIA / ESC" if game.progression.store.temporary else ("PERFIL RECUPERADO / ESC" if game.progression.last_save_error == OK and not game.has_pending_rewards() else "PROGRESSO NÃO SALVO / ESC")
	retry_clock -= delta
	if not game.smoke_mode and not game.progression.store.temporary and retry_clock <= 0 and game.has_pending_rewards():
		retry_clock = 2.0
		game.retry_profile_save()

func add_pause_status(box: Node) -> void:
	var text := message()
	if game.run_active: text = "O progresso desta run será gravado ao encerrá-la."
	if text.is_empty(): return
	var label := Label.new()
	label.name = "SaveStatus"
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 18)
	box.add_child(label)

func show_save_indicator() -> void:
	indicator_time = INDICATOR_TIME
	helmet_frame.region = Rect2(0,0,16,16)
	indicator.show()

func resume_game() -> void:
	if resume_after_exit and game.state == "paused" and is_instance_valid(game.panel):
		game.panel.find_child("ResumeButton",true,false).pressed.emit()
	resume_after_exit = false

func confirm_exit() -> void:
	exit_dialog.dialog_text = "A gravação automática não foi concluída. Sair agora pode perder alterações desta sessão."
	exit_dialog.popup_centered(Vector2i(650, 180))

func offer_temporary_session() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.theme = banner.theme
	dialog.get_label().autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog.get_label().custom_minimum_size.x = 600
	dialog.title = "Perfil preservado / sessão temporária"
	dialog.dialog_text = game.progression.store.notice + "\nVocê pode jogar sem salvar. Compras permanentes não serão confirmadas."
	dialog.ok_button_text = "JOGAR SEM SALVAR"
	dialog.cancel_button_text = "SAIR"
	dialog.canceled.connect(game.force_quit)
	dialog.confirmed.connect(dialog.queue_free)
	add_child(dialog)
	dialog.popup_centered(Vector2i(650, 200))
