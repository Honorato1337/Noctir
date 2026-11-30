extends RefCounted

const ATLAS = preload("res://assets/environment/menu_icons.svg")
const NAMES := ["play","back","wrench","settings","exit","scope","bolt","magnet","file","clock","restart","trophy","shield","bag"]
const ACTION_ICONS := {
	"StartButton":"play","ResumeButton":"play","ContinueButton":"play","LeaveButton":"play",
	"TrainingButton":"scope","SettingsButton":"settings","QuitButton":"exit","MenuButton":"back",
	"BackButton":"back","RestartButton":"restart","PermanentShopButton":"wrench","PrestigeButton":"trophy",
	"EasyButton":"shield","MediumButton":"scope","HardButton":"bolt","RerollButton":"restart",
	"FabricationButton":"file","CharacterWorkshop":"shield","EquipmentWorkshop":"wrench","ArchiveButton":"file",
	"ClassicMode":"scope","ExperimentalMode":"play","OpenEquipmentButton":"scope","OpenWorkbenchButton":"wrench",
	"TalkButton":"file","RumorButton":"scope"
}

static func icon(key: String) -> Texture2D:
	var index := NAMES.find(key)
	if index < 0: return null
	var texture := AtlasTexture.new()
	texture.atlas = ATLAS
	texture.region = Rect2(index*16,0,16,16)
	texture.filter_clip = true
	return texture

static func decorate(button: Button, key: String) -> void:
	button.icon = icon(key)
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width",24)

static func apply(screen: Control) -> void:
	for button: Button in screen.find_children("*","Button",true,false):
		var key := str(ACTION_ICONS.get(str(button.name),""))
		if str(button.name).begins_with("TestArena"): key = "scope"
		elif str(button.name).begins_with("TestBoss"): key = "bolt"
		if not key.is_empty(): decorate(button,key)
	var tabs := screen.find_child("Tabs",true,false)
	if tabs is TabContainer:
		for index in mini(4,tabs.get_tab_count()):
			tabs.set_tab_icon(index,icon(["bolt","scope","settings","wrench"][index]))
	var stats: Control = screen.find_child("Stats",true,false)
	if stats == null: return
	for stat in stats.get_children():
		var key := str({"Score":"scope","Best":"trophy","Kills":"bolt","Arena":"bag"}.get(str(stat.name),""))
		if key.is_empty(): continue
		var badge := TextureRect.new()
		badge.texture = icon(key)
		badge.custom_minimum_size = Vector2(26,26)
		badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		stat.add_child(badge)
		stat.move_child(badge,0)
