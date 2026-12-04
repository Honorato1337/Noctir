extends Node2D
const Progression = preload("res://scripts/core/progression.gd")
const Services = preload("res://scripts/station/station_services.gd")
const StationServices = Services
var progression := Progression.new()
var player: Node2D
var panel: Control
var state := "station"
var fail_saves := false
var smoke_mode := true
var developer_unlocked := false
func play_sfx(_key: String) -> void: pass

func _ready() -> void:
	var ui := CanvasLayer.new()
	ui.name = "UI"
	add_child(ui)
	var host := Control.new()
	host.name = "ScreenHost"
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(host)
	progression.space_coins = 20
	progression.coins = 300

func close_panel() -> void:
	if is_instance_valid(panel):
		panel.get_parent().remove_child(panel)
		panel.queue_free()
	panel = null

func show_station() -> void:
	close_panel()
	state = "station"

func station_equip_weapon(key: String) -> void:
	if state == "station_arsenal" and progression.equip_weapon(key,fail_saves): Services.arsenal(self)

func calibrate_weapon(key: String) -> void:
	if state == "station_workshop" and progression.upgrade_weapon(key,fail_saves): Services.arsenal(self,true)
