class_name Enemy
extends CharacterBody2D
## Base enemy: walks straight at the player. Subclasses override _desired_velocity().
## Enemies collide with each other (layer 3) but not with the player; contact damage
## is handled by the player's hurtbox.

signal died(enemy: Enemy)

@export var max_health := 10.0
@export var move_speed := 28.0
@export var contact_damage := 5.0
@export var xp_value := 1
@export var radius := 6.0
@export var color := Color("d9534f")

var health: float
var is_dying := false
var player: Player
var _knockback := Vector2.ZERO
var _flash := 0.0


func _ready() -> void:
	add_to_group("enemies")
	health = max_health
	player = get_tree().get_first_node_in_group("player")


func _physics_process(delta: float) -> void:
	if is_dying:
		return
	var desired := Vector2.ZERO
	if is_instance_valid(player) and not player.is_dead:
		desired = _desired_velocity(delta)
	velocity = desired + _knockback
	_knockback = _knockback.move_toward(Vector2.ZERO, 500.0 * delta)
	move_and_slide()
	global_position = Arena.clamp_point(global_position, radius)
	_flash = maxf(_flash - delta, 0.0)
	queue_redraw()


## Override in subclasses. Called once per physics frame while the player is alive.
func _desired_velocity(_delta: float) -> Vector2:
	return global_position.direction_to(player.global_position) * move_speed


func take_damage(amount: float, knockback := Vector2.ZERO) -> void:
	if is_dying:
		return
	health -= amount
	_knockback += knockback
	_flash = 0.08
	if health <= 0.0:
		die()


func die() -> void:
	if is_dying:
		return
	is_dying = true
	Run.enemies_killed += 1
	Sfx.play("enemy_die")
	died.emit(self)
	queue_free()


## Removes the enemy without rewards (e.g. at the end of a wave).
func despawn() -> void:
	is_dying = true
	queue_free()


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color.WHITE if _flash > 0.0 else color)
	draw_circle(Vector2(-2, -1), 1.0, Color.BLACK)
	draw_circle(Vector2(2, -1), 1.0, Color.BLACK)
