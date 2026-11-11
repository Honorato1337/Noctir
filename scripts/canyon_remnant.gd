extends Node2D

# Small, weathered human traces on the mesa above the canyon floor.
# All marks use the same 4-unit pixel grid and Mars palette as the world art.
var kind := 0

const INK := Color("12173d")
const SHADOW := Color("2b1829")
const ROCK := Color("4b2535")
const RUST := Color("721c2f")
const METAL := Color("b23c40")
const GLOW := Color("53a1ad")
const PALE := Color("ffaa6e")

func _draw() -> void:
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
	match kind:
		0: draw_rover_wreck()
		1: draw_relay()
		2: draw_habitat_scrap()
		_: draw_supply_debris()
	draw_set_transform(Vector2.ZERO)

func draw_rover_wreck() -> void:
	# Broken scout rover, half covered by sediment.
	draw_colored_polygon(PackedVector2Array([Vector2(-48,12),Vector2(-40,0),Vector2(-20,-12),Vector2(20,-12),Vector2(44,0),Vector2(52,12),Vector2(40,24),Vector2(-36,24)]),INK)
	draw_colored_polygon(PackedVector2Array([Vector2(-36,8),Vector2(-24,-4),Vector2(16,-4),Vector2(36,8),Vector2(32,16),Vector2(-32,16)]),METAL)
	draw_colored_polygon(PackedVector2Array([Vector2(-12,0),Vector2(8,0),Vector2(16,8),Vector2(-16,8)]),GLOW)
	draw_rect(Rect2(-44,16,16,8),INK)
	draw_rect(Rect2(20,16,20,8),INK)
	draw_rect(Rect2(-36,16,8,4),PALE)
	draw_rect(Rect2(28,16,8,4),PALE)
	draw_line(Vector2(32,-4),Vector2(44,-20),INK,8,true)
	draw_line(Vector2(32,-4),Vector2(44,-20),METAL,4,true)
	draw_line(Vector2(44,-20),Vector2(54,-24),INK,6,true)
	draw_rect(Rect2(-4,12,12,4),RUST)

func draw_relay() -> void:
	# A collapsed survey mast with a cracked receiver dish.
	draw_colored_polygon(PackedVector2Array([Vector2(-36,16),Vector2(-24,4),Vector2(24,4),Vector2(40,16),Vector2(28,24),Vector2(-28,24)]),INK)
	draw_colored_polygon(PackedVector2Array([Vector2(-28,12),Vector2(-20,8),Vector2(24,8),Vector2(32,16),Vector2(24,20),Vector2(-24,20)]),RUST)
	draw_line(Vector2(0,8),Vector2(-4,-16),INK,8,true)
	draw_line(Vector2(0,8),Vector2(-4,-16),METAL,4,true)
	draw_line(Vector2(-4,-16),Vector2(12,-32),INK,8,true)
	draw_line(Vector2(-4,-16),Vector2(12,-32),METAL,4,true)
	draw_colored_polygon(PackedVector2Array([Vector2(8,-36),Vector2(24,-32),Vector2(28,-24),Vector2(20,-20),Vector2(12,-24)]),INK)
	draw_colored_polygon(PackedVector2Array([Vector2(12,-32),Vector2(20,-28),Vector2(20,-24),Vector2(16,-28)]),PALE)
	draw_rect(Rect2(-16,12,8,4),GLOW)

func draw_habitat_scrap() -> void:
	# Torn solar sheet and a piece of a pressurized habitat shell.
	draw_colored_polygon(PackedVector2Array([Vector2(-40,16),Vector2(-28,0),Vector2(-8,-8),Vector2(8,-4),Vector2(24,8),Vector2(40,20),Vector2(32,24),Vector2(-32,24)]),INK)
	draw_colored_polygon(PackedVector2Array([Vector2(-28,12),Vector2(-20,4),Vector2(-8,0),Vector2(4,4),Vector2(16,16),Vector2(-24,20)]),METAL)
	draw_colored_polygon(PackedVector2Array([Vector2(8,12),Vector2(20,8),Vector2(32,16),Vector2(28,20),Vector2(12,20)]),GLOW)
	draw_line(Vector2(-24,4),Vector2(-32,-16),INK,8,true)
	draw_line(Vector2(-24,4),Vector2(-32,-16),RUST,4,true)
	draw_line(Vector2(-32,-16),Vector2(-44,-24),INK,8,true)
	draw_rect(Rect2(-40,20,16,4),PALE)

func draw_supply_debris() -> void:
	# A split transport case, faded crew markings and loose equipment.
	draw_colored_polygon(PackedVector2Array([Vector2(-36,8),Vector2(-24,-8),Vector2(20,-8),Vector2(36,4),Vector2(28,24),Vector2(-28,24)]),INK)
	draw_colored_polygon(PackedVector2Array([Vector2(-28,4),Vector2(-20,-4),Vector2(16,-4),Vector2(28,4),Vector2(20,16),Vector2(-24,16)]),RUST)
	draw_line(Vector2(-12,-4),Vector2(-4,16),INK,6,true)
	draw_line(Vector2(8,-4),Vector2(16,8),INK,6,true)
	draw_rect(Rect2(-20,0,12,4),PALE)
	draw_rect(Rect2(4,12,8,4),GLOW)
	draw_colored_polygon(PackedVector2Array([Vector2(40,16),Vector2(48,8),Vector2(56,16),Vector2(52,24),Vector2(40,24)]),INK)
	draw_rect(Rect2(44,12,8,8),METAL)
