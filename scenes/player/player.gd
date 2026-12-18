class_name Player
extends CharacterBody2D
## The playable hedgehog. Moves freely inside the arena; powers are child nodes of $Powers.

signal health_changed(current: float, maximum: float)
signal aim_mode_changed(mode: Targeting.Mode)
signal powers_changed
signal died

const MAX_POWERS := 6
const RADIUS := 6.0

@export var move_speed := 90.0
@export var max_health := 30.0
@export var pickup_radius := 28.0
@export var invulnerability_time := 0.6
## Used by tests to keep the player alive.
@export var god_mode := false

var health: float
var aim_mode := Targeting.Mode.NEAREST
var facing := Vector2.RIGHT
var is_dead := false
var _iframes := 0.0

@onready var _hurtbox: Area2D = $Hurtbox
@onready var _powers: Node2D = $Powers


func _ready() -> void:
	add_to_group("player")
	health = max_health


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if dir != Vector2.ZERO:
		facing = dir.normalized()
	velocity = dir * move_speed
	move_and_slide()
	global_position = Arena.clamp_point(global_position, RADIUS)

	_iframes = maxf(_iframes - delta, 0.0)
	if _iframes == 0.0:
		for body in _hurtbox.get_overlapping_bodies():
			if body is Enemy and not body.is_dying:
				take_damage(body.contact_damage)
				break
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cycle_aim_mode"):
		aim_mode = (aim_mode + 1) % Targeting.Mode.size() as Targeting.Mode
		aim_mode_changed.emit(aim_mode)


func take_damage(amount: float, _knockback := Vector2.ZERO) -> void:
	if is_dead or _iframes > 0.0 or god_mode:
		return
	health = maxf(health - amount, 0.0)
	_iframes = invulnerability_time
	health_changed.emit(health, max_health)
	if health == 0.0:
		is_dead = true
		died.emit()


func heal(amount: float) -> void:
	health = minf(health + amount, max_health)
	health_changed.emit(health, max_health)


## Direction a power should fire in, or ZERO if auto-aim finds nothing in range.
func get_aim_direction(max_range: float) -> Vector2:
	if aim_mode == Targeting.Mode.MANUAL:
		var to_mouse := get_global_mouse_position() - global_position
		return to_mouse.normalized() if to_mouse.length_squared() > 1.0 else facing
	var target := Targeting.find_target(get_tree(), global_position, aim_mode, max_range)
	if target == null:
		return Vector2.ZERO
	return global_position.direction_to(target.global_position)


# --- Powers -------------------------------------------------------------------

func get_powers() -> Array[Power]:
	var result: Array[Power] = []
	for child in _powers.get_children():
		if child is Power:
			result.append(child)
	return result


func get_power(id: StringName) -> Power:
	for p in get_powers():
		if p.data.id == id:
			return p
	return null


func add_power(data: SkillData) -> void:
	var power: Power = data.power_scene.instantiate()
	power.data = data
	power.player = self
	_powers.add_child(power)
	powers_changed.emit()


func level_up_power(id: StringName) -> void:
	var power := get_power(id)
	power.level = mini(power.level + 1, power.data.max_level)
	power.on_level_changed()
	powers_changed.emit()


func apply_stat_bonus(stat: String, amount: float) -> void:
	match stat:
		"max_health":
			max_health += amount
			heal(amount)
		"move_speed":
			move_speed *= 1.0 + amount
		"pickup_radius":
			pickup_radius *= 1.0 + amount


func _draw() -> void:
	# Placeholder hedgehog: spiky brown back, light face pointing in facing direction.
	if _iframes > 0.0 and int(_iframes * 20.0) % 2 == 0:
		return
	var spikes := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0
		spikes.append(Vector2.from_angle(a) * (RADIUS + (2.0 if i % 2 == 0 else 0.0)))
	draw_colored_polygon(spikes, Color("6b4a2f"))
	draw_circle(facing * 2.5, 3.5, Color("f2d3ab"))
	draw_circle(facing * 5.0, 1.0, Color("2b1d14"))
