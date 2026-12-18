class_name Arena
extends Node2D
## The static playfield. The whole screen is the level, there is no camera movement.
## The top strip is reserved for the HUD.

const RECT := Rect2(8, 20, 624, 332)


## Keeps a circle of the given radius inside the arena.
static func clamp_point(point: Vector2, radius := 0.0) -> Vector2:
	return Vector2(
		clampf(point.x, RECT.position.x + radius, RECT.end.x - radius),
		clampf(point.y, RECT.position.y + radius, RECT.end.y - radius))


static func random_point(margin := 0.0) -> Vector2:
	return Vector2(
		randf_range(RECT.position.x + margin, RECT.end.x - margin),
		randf_range(RECT.position.y + margin, RECT.end.y - margin))


func _draw() -> void:
	draw_rect(RECT, Color(0.33, 0.47, 0.32))
	# Placeholder checker pattern so movement is readable.
	var tile := 16.0
	for x in range(int(RECT.size.x / tile)):
		for y in range(int(RECT.size.y / tile) + 1):
			if (x + y) % 2 == 0:
				var r := Rect2(RECT.position + Vector2(x, y) * tile, Vector2(tile, tile)).intersection(RECT)
				draw_rect(r, Color(0.36, 0.51, 0.34))
	draw_rect(RECT, Color(0.2, 0.28, 0.2), false, 2.0)
