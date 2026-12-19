class_name SwipeEffect
extends Node2D
## Short arc + fist flash for melee strikes. `side` alternates left/right punches.

const DURATION := 0.14

var dir := Vector2.RIGHT
var reach := 24.0
var arc := PI / 2.0
var color := Color.WHITE
var side := 1.0
var _timer := DURATION


static func create(at: Vector2, direction: Vector2, reach_: float, arc_: float, col: Color, side_: float) -> SwipeEffect:
	var fx := SwipeEffect.new()
	fx.position = at
	fx.dir = direction
	fx.reach = reach_
	fx.arc = arc_
	fx.color = col
	fx.side = side_
	return fx


func _process(delta: float) -> void:
	_timer -= delta
	if _timer <= 0.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var t := 1.0 - _timer / DURATION          # 0 -> 1
	var a := clampf(_timer / DURATION, 0.0, 1.0)
	var base := dir.angle()
	# Swept arc, growing in the punch direction.
	var start := base - arc / 2.0 * side
	var sweep := arc * side * minf(t * 1.6, 1.0)
	draw_arc(Vector2.ZERO, reach * 0.85, start, start + sweep, 12, Color(color, a * 0.8), 3.0)
	# Fist at the tip, slightly offset to the punching side.
	var fist := dir * reach * (0.5 + 0.4 * minf(t * 2.0, 1.0)) + dir.orthogonal() * 3.0 * side
	draw_circle(fist, 3.0, Color(1, 0.95, 0.85, a))
