extends Node2D

const HUB_ART := preload("res://assets/station/station_hub_art.png")

# Recorta os balcões diretamente da arte da estação (escala 2x de 576x368)
# para que ANDR-É, M-8 (irmãos na mesma bancada) e ZÉ-K fiquem atrás deles em 2.5D.
const COUNTER_RECTS := [
	Rect2(144, 320, 204, 42),  # Bancada Unificada dos Irmãos (ANDR-É & M-8)
	Rect2(844, 396, 152, 40),  # Balcão do Bar Último Turno (ZÉ-K)
]

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _draw() -> void:
	for rect: Rect2 in COUNTER_RECTS:
		var src := Rect2(rect.position * 0.5, rect.size * 0.5)
		draw_texture_rect_region(HUB_ART, rect, src, Color.WHITE, false, true)
