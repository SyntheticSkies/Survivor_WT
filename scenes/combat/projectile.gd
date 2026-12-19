class_name Projectile
extends Area2D
## Straight-flying projectile, used by both the player and enemies.
## setup() decides which side it belongs to (collision layers).

const LAYER_PLAYER := 2
const LAYER_ENEMIES := 4
const LAYER_PLAYER_PROJECTILES := 8
const LAYER_ENEMY_PROJECTILES := 16

var velocity := Vector2.ZERO
var damage := 0.0
var pierce := 0
var color := Color.WHITE
var radius := 3.0
var _life := 3.0
var _spent := false


func setup(from: Vector2, vel: Vector2, dmg: float, pierce_count: int, col: Color, from_enemy: bool) -> void:
	position = from
	velocity = vel
	damage = dmg
	pierce = pierce_count
	color = col
	collision_layer = LAYER_ENEMY_PROJECTILES if from_enemy else LAYER_PLAYER_PROJECTILES
	collision_mask = LAYER_PLAYER if from_enemy else LAYER_ENEMIES


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += velocity * delta
	_life -= delta
	if _life <= 0.0 or not Arena.RECT.grow(8.0).has_point(global_position):
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _spent or not body.has_method("take_damage"):
		return
	if body is Enemy and body.is_dying:
		return
	body.take_damage(damage, velocity.normalized() * 60.0)
	Sfx.play("hit")
	pierce -= 1
	if pierce < 0:
		_spent = true
		queue_free()


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)
	draw_circle(Vector2.ZERO, radius * 0.5, Color.WHITE)
