class_name XpGem
extends Node2D
## Dropped by enemies. Flies to the player once inside the player's pickup radius.

var value := 1
var _attracted := false
var _speed := 0.0
var _player: Player


func _ready() -> void:
	add_to_group("xp_gems")
	_player = get_tree().get_first_node_in_group("player")


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_player):
		return
	var to_player := _player.global_position - global_position
	if not _attracted and to_player.length() <= _player.pickup_radius:
		_attracted = true
	if _attracted:
		_speed = minf(_speed + 700.0 * delta, 400.0)
		global_position = global_position.move_toward(_player.global_position, _speed * delta)
		if global_position.distance_to(_player.global_position) < 4.0:
			collect()


func collect() -> void:
	if is_queued_for_deletion():
		return
	Run.add_xp(value)
	Sfx.play("xp_pickup", 0.15)
	queue_free()


func _draw() -> void:
	var s := 2.0 if value <= 1 else 3.0
	var c := Color("7cf0ff") if value <= 1 else Color("9dff7c")
	draw_colored_polygon(PackedVector2Array([Vector2(0, -s - 1), Vector2(s, 0), Vector2(0, s + 1), Vector2(-s, 0)]), c)
