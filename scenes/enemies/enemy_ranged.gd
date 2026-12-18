extends Enemy
## Keeps its distance and shoots slow magic orbs at the player.

const PROJECTILE := preload("res://scenes/combat/projectile.tscn")

@export var preferred_distance := 120.0
@export var fire_range := 220.0
@export var fire_interval := 2.4
@export var projectile_speed := 56.0
@export var projectile_damage := 4.0

var _cooldown := 1.2


func _desired_velocity(delta: float) -> Vector2:
	var to_player := player.global_position - global_position
	var dist := to_player.length()
	var dir := to_player.normalized()

	_cooldown -= delta
	if _cooldown <= 0.0 and dist <= fire_range:
		_cooldown = fire_interval
		var orb: Projectile = PROJECTILE.instantiate()
		orb.setup(global_position, dir * projectile_speed, projectile_damage, 0, Color("c77dff"), true)
		get_tree().get_first_node_in_group("projectiles").add_child(orb)

	if dist > preferred_distance + 20.0:
		return dir * move_speed
	if dist < preferred_distance - 20.0:
		return -dir * move_speed
	return Vector2.ZERO
