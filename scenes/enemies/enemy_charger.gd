extends Enemy
## Approaches, stops and telegraphs, then dashes in a straight line.

enum State { APPROACH, WINDUP, DASH, RECOVER }

@export var trigger_distance := 90.0
@export var windup_time := 0.7
@export var dash_speed := 185.0
@export var dash_time := 0.45
@export var recover_time := 0.9

var _state := State.APPROACH
var _timer := 0.0
var _dash_dir := Vector2.RIGHT


func _desired_velocity(delta: float) -> Vector2:
	_timer -= delta
	match _state:
		State.APPROACH:
			var to_player := player.global_position - global_position
			if to_player.length() < trigger_distance:
				_enter(State.WINDUP, windup_time)
				_dash_dir = to_player.normalized()
				return Vector2.ZERO
			return to_player.normalized() * move_speed
		State.WINDUP:
			# Tracks the player during the first half, then locks the direction.
			if _timer > windup_time * 0.5:
				_dash_dir = global_position.direction_to(player.global_position)
			if _timer <= 0.0:
				_enter(State.DASH, dash_time)
			return Vector2.ZERO
		State.DASH:
			if _timer <= 0.0:
				_enter(State.RECOVER, recover_time)
			return _dash_dir * dash_speed
		State.RECOVER:
			if _timer <= 0.0:
				_enter(State.APPROACH, 0.0)
	return Vector2.ZERO


func _enter(state: State, duration: float) -> void:
	_state = state
	_timer = duration


func _draw() -> void:
	if _state == State.WINDUP:
		draw_line(Vector2.ZERO, _dash_dir * dash_speed * dash_time, Color(1, 0.3, 0.3, 0.45), 2.0)
	super()
