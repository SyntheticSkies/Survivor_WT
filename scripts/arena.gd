class_name Arena
extends Node2D
## The static playfield. The whole screen is the level, there is no camera movement.
##
## Screen layout (640x360, see docs/vision.md):
##   y 0..20    HUD strip, drawn on top of the upper wall
##   walls      top 40 px (HUD + 20 px wall face, 3/4 view), left/right/bottom 16 px
##   floor      RECT = 608x304 = 38x19 tiles of 16 px - the walkable area
##
## `background` (full-screen 640x360 art, set in main.tscn) is drawn behind everything;
## without it a placeholder with walls and a tile grid is drawn.

const SCREEN := Vector2(640, 360)
const HUD_HEIGHT := 20.0
const RECT := Rect2(16, 40, 608, 304)

## Full-screen stage art (640x360). Empty = placeholder.
@export var background: Texture2D


## Keeps a circle of the given radius inside the arena.
static func clamp_point(point: Vector2, radius := 0.0) -> Vector2:
	return Vector2(
		clampf(point.x, RECT.position.x + radius, RECT.end.x - radius),
		clampf(point.y, RECT.position.y + radius, RECT.end.y - radius))


static func random_point(margin := 0.0) -> Vector2:
	return Vector2(
		randf_range(RECT.position.x + margin, RECT.end.x - margin),
		randf_range(RECT.position.y + margin, RECT.end.y - margin))


func _ready() -> void:
	if background:
		var art := Sprite2D.new()
		art.texture = background
		art.centered = false
		add_child(art)


func _draw() -> void:
	if background:
		return
	# Placeholder: walls around a checkered 16 px floor.
	draw_rect(Rect2(Vector2.ZERO, SCREEN), Color(0.24, 0.2, 0.18))
	draw_rect(Rect2(RECT.position.x, HUD_HEIGHT, RECT.size.x, RECT.position.y - HUD_HEIGHT), Color(0.36, 0.3, 0.26))
	draw_rect(RECT, Color(0.33, 0.47, 0.32))
	var tile := 16.0
	for x in range(int(RECT.size.x / tile)):
		for y in range(int(RECT.size.y / tile)):
			if (x + y) % 2 == 0:
				draw_rect(Rect2(RECT.position + Vector2(x, y) * tile, Vector2(tile, tile)), Color(0.36, 0.51, 0.34))
