extends Power
## A ring of wind around the monk that periodically damages and pushes back nearby enemies.

var _area: Area2D
var _shape: CircleShape2D
var _tick := 0.0
var _pulse := 0.0


func _ready() -> void:
	_area = Area2D.new()
	_area.collision_layer = 0
	_area.collision_mask = Projectile.LAYER_ENEMIES
	_area.monitorable = false
	var collision := CollisionShape2D.new()
	_shape = CircleShape2D.new()
	collision.shape = _shape
	_area.add_child(collision)
	add_child(_area)
	on_level_changed()


func on_level_changed() -> void:
	_shape.radius = stat("radius")


func _physics_process(delta: float) -> void:
	_tick -= delta
	_pulse = maxf(_pulse - delta, 0.0)
	if _tick <= 0.0:
		_tick = stat("cooldown")
		_pulse = 0.15
		for body in _area.get_overlapping_bodies():
			if body is Enemy:
				var push: Vector2 = (body.global_position - global_position).normalized() * stat("knockback")
				body.take_damage(stat("damage"), push)
	queue_redraw()


func _draw() -> void:
	var r := stat("radius")
	var c := data.color()
	draw_circle(Vector2.ZERO, r, Color(c, 0.08 + _pulse))
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 32, Color(c, 0.35), 1.0)
