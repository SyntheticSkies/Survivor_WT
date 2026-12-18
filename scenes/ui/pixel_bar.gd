class_name PixelBar
extends Control
## Pixel-exact fill bar (health, XP). Unlike ProgressBar it has no font-based minimum height.

@export var max_value := 1.0:
	set(v):
		max_value = maxf(v, 0.001)
		queue_redraw()
@export var value := 0.0:
	set(v):
		value = v
		queue_redraw()
@export var fill_color := Color.WHITE
@export var back_color := Color(0, 0, 0, 0.5)
@export var border_color := Color(0, 0, 0, 0.8)


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	draw_rect(rect, back_color)
	var fill_width := roundf((size.x - 2.0) * clampf(value / max_value, 0.0, 1.0))
	if fill_width > 0.0:
		draw_rect(Rect2(1, 1, fill_width, size.y - 2.0), fill_color)
	draw_rect(rect, border_color, false, 1.0)
