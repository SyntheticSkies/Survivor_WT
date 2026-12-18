class_name SpawnMarker
extends Node2D
## Telegraphs an enemy spawn, then replaces itself with the enemy.

const WARNING_TIME := 1.0

var enemy_scene: PackedScene
var health_multiplier := 1.0
var _timer := WARNING_TIME


func _process(delta: float) -> void:
	_timer -= delta
	queue_redraw()
	if _timer <= 0.0:
		var enemy: Enemy = enemy_scene.instantiate()
		enemy.position = position
		enemy.max_health *= health_multiplier
		get_parent().add_child(enemy)
		queue_free()


func _draw() -> void:
	var t := 1.0 - _timer / WARNING_TIME
	var alpha := 0.35 + 0.35 * sin(t * TAU * 3.0)
	var s := 4.0 + 2.0 * t
	var c := Color(1, 0.25, 0.25, alpha)
	draw_line(Vector2(-s, -s), Vector2(s, s), c, 2.0)
	draw_line(Vector2(-s, s), Vector2(s, -s), c, 2.0)
