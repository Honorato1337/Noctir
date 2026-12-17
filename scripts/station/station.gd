extends Node2D

const I18n = preload("res://scripts/core/i18n.gd")
const ServicePoint = preload("res://scripts/station/station_service_point.gd")

var game: Node2D
var _last_lang := ""
var _deck_outline: PackedVector2Array
var _badge_clock := 0.0
var _badge_color := Color("78fae6")

@onready var spawn: Marker2D = $Spawn
@onready var service_points: Node2D = $ServicePoints
@onready var ui: Control = $HUD/Interface
@onready var title_label: Label = $HUD/Interface/Top/Title
@onready var wallet: Label = $HUD/Interface/Top/Wallet
@onready var menu_button: Button = $HUD/Interface/Top/Menu
@onready var prompt: Label = $HUD/Interface/Footer/Prompt
@onready var use_button: Button = $HUD/Interface/Footer/Interact
@onready var _deck: Sprite2D = $Deck
@onready var _workbench_badge: Node2D = $Badges/Workbench
@onready var _archive_badge: Node2D = $Badges/Archive

func _ready() -> void:
	var boundary: CollisionPolygon2D = $WalkableDeck/Outline
	_deck_outline = $WalkableDeck.transform * (boundary.transform * boundary.polygon)
	get_viewport().size_changed.connect(queue_redraw)
	if not is_instance_valid(game):
		$HUD.hide()
		set_process(false)
		return
	$Lighting.setup_station(game)
	menu_button.pressed.connect(game.show_menu)
	use_button.pressed.connect(interact)
	_update_language()

func bounds() -> Rect2:
	return _deck.transform * _deck.get_rect()

func obstacle_rects() -> Array[Rect2]:
	# The player uses the same custom movement and collision checks as in the arenas.
	var rects: Array[Rect2] = []
	for collider: CollisionShape2D in $Obstacles.get_children():
		if not collider.disabled:
			rects.append($Obstacles.transform * (collider.transform * collider.shape.get_rect()))
	return rects

func nearest_service() -> ServicePoint:
	if not is_instance_valid(game) or not is_instance_valid(game.player):
		return null
	var closest: ServicePoint
	var min_distance := INF
	for service: ServicePoint in service_points.get_children():
		var distance := service.distance_to_player(game.player.global_position)
		if distance < min_distance:
			min_distance = distance
			closest = service
	return closest

func interact() -> void:
	if game.state != "station":
		return
	var service := nearest_service()
	if service == null:
		return
	if service.service_id == "shop":
		game.StationServices.armorer(game)
	else:
		game.open_station_service(service.service_id)

func blocked(point: Vector2, radius: float) -> bool:
	for offset in [Vector2.ZERO, Vector2.LEFT * radius, Vector2.RIGHT * radius, Vector2.UP * radius, Vector2.DOWN * radius]:
		if not Geometry2D.is_point_in_polygon(point + offset, _deck_outline):
			return true
	return false

func _process(delta: float) -> void:
	ui.visible = game.state == "station"
	if not ui.visible:
		return
	_update_badges(delta)
	if _last_lang != I18n.current():
		_update_language()
	wallet.text = "%s COINS / %s SC" % [game.progression.currency_text("coins"), game.progression.currency_text("space_coins")]
	var service := nearest_service()
	prompt.visible = service != null
	use_button.visible = service != null
	use_button.disabled = service == null
	if service != null:
		prompt.text = "[%s]" % game.controls.hint("interact")
		prompt.tooltip_text = I18n.t(service.hint)
		use_button.text = I18n.t("ABRIR" if service.service_id in ["launch", "archive"] else "CONVERSAR")

func _update_language() -> void:
	_last_lang = I18n.current()
	title_label.text = I18n.t("ESTAÇÃO / ÚLTIMA ÓRBITA")
	menu_button.text = I18n.t("MENU")

func _update_badges(delta: float) -> void:
	_workbench_badge.visible = game.run_rewards.unseen_workbench
	_archive_badge.visible = game.run_rewards.unseen_archive
	if not _workbench_badge.visible and not _archive_badge.visible:
		return
	_badge_clock += delta
	if _badge_clock >= 0.45:
		_badge_clock = 0.0
		_badge_color = Color("ffe58a") if _badge_color == Color("78fae6") else Color("78fae6")
		_workbench_badge.get_node("Highlight").modulate = _badge_color
		_archive_badge.get_node("Highlight").modulate = _badge_color

func _draw() -> void:
	# Expand the star field beyond the visible deck when the viewport grows.
	var view := get_viewport_rect().size
	var deck_bounds := bounds()
	var sky := deck_bounds.grow_individual(view.x, view.y, view.x, view.y)
	draw_rect(sky, Color("0e0d1c"))
	for y in range(floori(sky.position.y / 96), ceili(sky.end.y / 96)):
		for x in range(floori(sky.position.x / 96), ceili(sky.end.x / 96)):
			var seed_value := hash(Vector2i(x, y))
			var star := Vector2(x * 96 + seed_value % 47 * 2, y * 96 + (seed_value >> 8) % 47 * 2)
			if not deck_bounds.has_point(star):
				draw_rect(Rect2(star, Vector2(2, 2)), Color("526690") if seed_value % 4 else Color("8ea8ce"))
