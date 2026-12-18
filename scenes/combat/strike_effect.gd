class_name StrikeEffect
extends Node2D
## Short-lived lightning bolt visual.

const DURATION := 0.18

var color := Color.WHITE
var _timer := DURATION
var _points := PackedVector2Array()


static func create(at: Vector2, col: Color) -> StrikeEffect:
	var fx := StrikeEffect.new()
	fx.position = at
	fx.color = col
	return fx


func _ready() -> void:
	var y := -60.0
	_points.append(Vector2(randf_range(-6, 6), y))
	while y < 0.0:
		y = minf(y + randf_range(8, 14), 0.0)
		_points.append(Vector2(randf_range(-4, 4) if y < 0.0 else 0.0, y))


func _process(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var a := clampf(_timer / DURATION, 0.0, 1.0)
	draw_polyline(_points, Color(color, a), 2.0)
	draw_circle(Vector2.ZERO, 5.0 * a, Color(color, a * 0.6))
