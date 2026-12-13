extends CanvasLayer

const Catalog = preload("res://scripts/narrative/cutscene_catalog.gd")
const I18n = preload("res://scripts/core/i18n.gd")
const Profile = preload("res://scripts/core/progression.gd")
const DestinationArt = preload("res://scripts/world/destination_art.gd")
const CUTSCENES_ENABLED := false
const MIDPOINT := {
	"MARTE": Catalog.TRIGGER_MARS_MID,
	"JÚPITER": Catalog.TRIGGER_JUPITER_MID,
	"NETUNO": Catalog.TRIGGER_NEPTUNE_MID,
}
const EXTRACTION := {
	"MARTE": Catalog.TRIGGER_MARS_TO_JUPITER,
	"JÚPITER": Catalog.TRIGGER_JUPITER_TO_NEPTUNE,
}

var pending: Array[String] = []
var current_id := ""
var page_index := 0
var profile: Profile
var previously_paused := false
var hold_source := ""
var _replaying := false

func is_campaign(game: Node) -> bool:
	return game.run_mode == "campaign" and not game.practice_mode and not game.smoke_mode and not game.experimental_mode and not is_instance_valid(game.training)

func embarked(game: Node) -> void:
	if not CUTSCENES_ENABLED or not is_campaign(game):
		return
	play_trigger(game, Catalog.TRIGGER_NEW_SAVE)
	if game.planet().name == "NEXO":
		play_trigger(game, Catalog.TRIGGER_NEXO_EMBARK)

func arena_cleared(game: Node) -> void:
	if not CUTSCENES_ENABLED or not is_campaign(game):
		return
	var local_room: int = game.room % game.ARENAS_PER_PLANET + 1
	var planet: String = game.planet().name
	if local_room == 2 and MIDPOINT.has(planet):
		play_trigger(game, MIDPOINT[planet])
	elif local_room == game.ARENAS_PER_PLANET and planet == "NETUNO":
		play_trigger(game, Catalog.TRIGGER_NEPTUNE_VICTORY)

func transferring(game: Node) -> void:
	if not CUTSCENES_ENABLED:
		return
	var next_room: int = game.room + 1
	if not is_campaign(game) or next_room % game.ARENAS_PER_PLANET != 0:
		return
	var planet: String = game.planet().name
	if EXTRACTION.has(planet):
		play_trigger(game, EXTRACTION[planet])
	if not game.station_expedition and next_room < game.total_rooms():
		var destination: Dictionary = game.Planets.DATA[next_room / game.ARENAS_PER_PLANET]
		if destination.name == "NEXO":
			play_trigger(game, Catalog.TRIGGER_NEXO_EMBARK)

func play_trigger(game: Node, trigger: String) -> void:
	if not CUTSCENES_ENABLED:
		return
	profile = game.progression
	for entry in Catalog.get_by_trigger(trigger):
		var id: String = entry.id
		# Follow even a seen link: the player may have quit between cs01 and cs02.
		while not id.is_empty():
			if id != current_id and id not in pending and id not in profile.seen_cutscenes:
				pending.append(id)
			id = Catalog.get_cutscene(id).chain_next
	if visible or pending.is_empty():
		return
	game.touch_controls.release_all()
	previously_paused = get_tree().paused
	get_tree().paused = true
	show()
	open_next()

func open_next() -> void:
	current_id = pending.pop_front()
	page_index = 0
	var entry := Catalog.get_cutscene(current_id)
	%Title.text = I18n.t(entry.title)
	%Act.text = I18n.t(entry.act)
	%Back.text = I18n.t("Voltar")
	var accent: Color = entry.accent
	%Frame.get_theme_stylebox("panel").border_color = accent
	%Heading.modulate = accent
	%Badge.modulate = accent
	render_page()
	%Next.grab_focus()

func render_page() -> void:
	var entry := Catalog.get_cutscene(current_id)
	var page: Dictionary = entry.pages[page_index]
	%Badge.text = "%s %d/%d — %s" % [I18n.t("PÁGINA"), page.page, entry.pages.size(), I18n.t(page.side)]
	%Back.disabled = page_index == 0
	%Next.text = I18n.t("Avançar" if page_index == 0 else "Continuar")
	show_page_content(page, entry.planet)

func show_page_content(page: Dictionary, planet: String) -> void:
	%Art.texture = load(page.path) if Catalog.has_art(page.path) else null
	%Art.visible = %Art.texture != null
	%Storyboard.visible = not %Art.visible
	if %Storyboard.visible:
		%Heading.text = I18n.t(page.heading)
		%Body.text = I18n.t(page.placeholder_text)
		if DestinationArt.COLORS.has(planet):
			%Portrait.texture = DestinationArt.portrait(planet)
		else:
			%Portrait.texture = preload("res://assets/optimized/rocket.png")

func previous_page() -> void:
	if not current_id.is_empty() and page_index > 0:
		page_index -= 1
		render_page()

func advance() -> void:
	if current_id.is_empty():
		return
	if page_index + 1 == Catalog.get_cutscene(current_id).pages.size():
		finish_cutscene()
	else:
		page_index += 1
		render_page()

func replay(game: Node, id: String) -> bool:
	if not CUTSCENES_ENABLED or id.is_empty() or not Catalog.DATA.has(id) or visible:
		return false
	profile = game.progression
	_replaying = true
	pending.clear()
	pending.append(id)
	game.touch_controls.release_all()
	previously_paused = get_tree().paused
	get_tree().paused = true
	show()
	open_next()
	return true

func finish_cutscene() -> void:
	if current_id.is_empty():
		return
	cancel_hold()
	if not _replaying and not profile.mark_cutscene_seen(current_id):
		push_warning("Falha ao salvar a cutscene %s: %s" % [current_id, error_string(profile.last_save_error)])
	current_id = ""
	if not pending.is_empty():
		open_next()
		return
	_replaying = false
	%Art.texture = null
	%Portrait.texture = null
	# Gameplay polls Input in physics. Let the closing press expire before resuming.
	await get_tree().create_timer(0.0, true, true).timeout
	if not pending.is_empty():
		open_next()
	else:
		get_tree().paused = previously_paused
		hide()

func cancel_hold() -> void:
	$Hold.stop()
	hold_source = ""

func hold_or_advance(source: String, pressed: bool) -> void:
	if pressed and hold_source.is_empty():
		hold_source = source
		$Hold.start()
	elif not pressed and source == hold_source:
		cancel_hold()
		advance()

func _input(event: InputEvent) -> void:
	if not visible or current_id.is_empty():
		return
	if event is InputEventKey:
		if not event.echo:
			match event.keycode:
				KEY_SPACE:
					hold_or_advance("space", event.pressed)
				KEY_ENTER, KEY_KP_ENTER, KEY_RIGHT, KEY_E:
					if event.pressed: advance()
				KEY_LEFT:
					if event.pressed: previous_page()
				KEY_ESCAPE:
					if event.pressed: finish_cutscene()
	elif event is InputEventJoypadButton:
		match event.button_index:
			JOY_BUTTON_A:
				hold_or_advance("joy_a", event.pressed)
			JOY_BUTTON_DPAD_RIGHT:
				if event.pressed: advance()
			JOY_BUTTON_DPAD_LEFT:
				if event.pressed: previous_page()
			JOY_BUTTON_B:
				if event.pressed: finish_cutscene()
	elif not event is InputEventJoypadMotion:
		return # Let the GUI deliver mouse clicks and emulated touch clicks to buttons.
	get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and visible:
		cancel_hold()

func _exit_tree() -> void:
	if visible:
		get_tree().paused = previously_paused
