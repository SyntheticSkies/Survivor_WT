class_name Player
extends CharacterBody2D
## The playable hedgehog. Moves freely inside the arena; powers are child nodes of $Powers.

signal health_changed(current: float, maximum: float)
signal aim_mode_changed(mode: Targeting.Mode)
signal powers_changed
signal died

const MAX_POWERS := 6
const MAX_PASSIVES := 6
const RADIUS := 6.0
## How far the sprite reaches above the body origin; keeps the head out of the HUD strip
## (the head may overlap the upper wall, as in a 3/4 view).
const SPRITE_TOP := 23.0
const BOB_HEIGHT := 1.0
const BOB_SPEED := 14.0

## Speed without bonuses. Deliberately slow; the "Hog Wild" passive raises it.
@export var base_move_speed := 70.0
@export var max_health := 30.0
@export var pickup_radius := 28.0
@export var invulnerability_time := 0.6
## Used by tests to keep the player alive.
@export var god_mode := false

var health: float
## Effective speed = base_move_speed * (1 + passive bonuses). Updated by _recalculate_stats().
var move_speed: float
var aim_mode := Targeting.Mode.NEAREST
var facing := Vector2.RIGHT
var is_dead := false
var player_class: ClassData
## Which way the sprite looks; changes only while moving.
enum View { SIDE, FRONT, BACK }
var view := View.SIDE
var _iframes := 0.0
var _walk_time := 0.0

@onready var _hurtbox: Area2D = $Hurtbox
@onready var _powers: Node2D = $Powers
@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group("player")
	health = max_health
	_recalculate_stats()


## Sets look, base stats and the default attack from a class. Call once before the run starts.
func apply_class(c: ClassData) -> void:
	player_class = c
	max_health = c.max_health
	health = max_health
	base_move_speed = c.base_move_speed
	pickup_radius = c.pickup_radius
	_sprite.offset = c.sprite_offset
	_apply_view(View.SIDE)  # no side sprite -> texture null -> _draw() paints a placeholder
	add_power(c.starting_skill)
	_recalculate_stats()
	health_changed.emit(health, max_health)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if dir != Vector2.ZERO:
		facing = dir.normalized()
	velocity = dir * move_speed
	move_and_slide()
	global_position = Arena.clamp_point(global_position, RADIUS)
	global_position.y = maxf(global_position.y, Arena.HUD_HEIGHT + SPRITE_TOP)

	_iframes = maxf(_iframes - delta, 0.0)
	if _iframes == 0.0:
		for body in _hurtbox.get_overlapping_bodies():
			if body is Enemy and not body.is_dying:
				take_damage(body.contact_damage)
				break
	_update_sprite(dir, delta)


func _update_sprite(dir: Vector2, delta: float) -> void:
	# Mostly vertical movement shows back (up) or front (down); diagonals and
	# horizontal movement show the side view, which is drawn facing left.
	if dir != Vector2.ZERO:
		if absf(dir.y) > absf(dir.x):
			_apply_view(View.BACK if dir.y < 0.0 else View.FRONT)
		else:
			_apply_view(View.SIDE)
			_sprite.flip_h = dir.x > 0.0
	# Small hop while walking, rounded to whole pixels to stay crisp.
	_walk_time = _walk_time + delta if dir != Vector2.ZERO else 0.0
	_sprite.position.y = -roundf(absf(sin(_walk_time * BOB_SPEED)) * BOB_HEIGHT)
	# Blink while invulnerable.
	_sprite.visible = not (_iframes > 0.0 and int(_iframes * 20.0) % 2 == 0)
	if _sprite.texture == null:
		queue_redraw()  # placeholder is drawn in _draw()


func _apply_view(v: View) -> void:
	view = v
	if player_class == null:
		return
	var tex: Texture2D = player_class.sprite
	match v:
		View.FRONT:
			if player_class.sprite_front:
				tex = player_class.sprite_front
		View.BACK:
			if player_class.sprite_back:
				tex = player_class.sprite_back
	_sprite.texture = tex
	if v != View.SIDE:
		_sprite.flip_h = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cycle_aim_mode"):
		aim_mode = (aim_mode + 1) % Targeting.Mode.size() as Targeting.Mode
		aim_mode_changed.emit(aim_mode)


func take_damage(amount: float, _knockback := Vector2.ZERO) -> void:
	if is_dead or _iframes > 0.0 or god_mode:
		return
	health = maxf(health - amount, 0.0)
	_iframes = invulnerability_time
	Sfx.play("player_hurt")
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

## All skills the player owns (active and passive).
func get_powers() -> Array[Power]:
	var result: Array[Power] = []
	for child in _powers.get_children():
		if child is Power and not child.is_queued_for_deletion():
			result.append(child)
	return result


func count_powers(kind: SkillData.Kind) -> int:
	return get_powers().filter(func(p: Power) -> bool: return p.data.kind == kind).size()


func has_free_slot(kind: SkillData.Kind) -> bool:
	var limit := MAX_POWERS if kind == SkillData.Kind.ACTIVE else MAX_PASSIVES
	return count_powers(kind) < limit


func get_power(id: StringName) -> Power:
	for p in get_powers():
		if p.data.id == id:
			return p
	return null


func add_power(data: SkillData) -> void:
	# Passive skills have no behaviour scene; a plain Power node just holds data + level.
	var power: Power = data.power_scene.instantiate() if data.power_scene else Power.new()
	power.data = data
	power.player = self
	_powers.add_child(power)
	_recalculate_stats()
	powers_changed.emit()


func level_up_power(id: StringName) -> void:
	var power := get_power(id)
	power.level = mini(power.level + 1, power.data.max_level)
	power.on_level_changed()
	_recalculate_stats()
	powers_changed.emit()


## Sum of one stat over all passive skills, e.g. 0.28 for +28% move speed.
func passive_bonus(stat: String) -> float:
	var total := 0.0
	for p in get_powers():
		if p.data.kind == SkillData.Kind.PASSIVE:
			total += p.stat(stat)
	return total


func _recalculate_stats() -> void:
	move_speed = base_move_speed * (1.0 + passive_bonus("move_speed"))


## One-off bonuses from level-up stat cards (not skills).
func apply_stat_bonus(stat: String, amount: float) -> void:
	match stat:
		"max_health":
			max_health += amount
			heal(amount)
		"pickup_radius":
			pickup_radius *= 1.0 + amount


func _draw() -> void:
	# Soft shadow under the feet (drawn behind the sprite, which is a child node).
	draw_set_transform(Vector2(0, 6), 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 9.0, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO)
	if _sprite.texture == null and player_class and _sprite.visible:
		_draw_placeholder(player_class.placeholder_color)


## Stand-in until the class has a sprite: round body, big eyes, wizard hat.
func _draw_placeholder(color: Color) -> void:
	var bob := _sprite.position.y
	var look := 1.0 if _sprite.flip_h else -1.0  # sprites face left by convention
	draw_circle(Vector2(0, -5 + bob), 8.0, color)
	draw_circle(Vector2(0, -2 + bob), 5.0, color.lightened(0.35))
	for ex in [-3.0, 3.0]:
		draw_circle(Vector2(ex + look, -8 + bob), 2.2, Color.WHITE)
		draw_circle(Vector2(ex + look * 1.6, -8 + bob), 1.0, Color.BLACK)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, -11 + bob), Vector2(8, -11 + bob), Vector2(2 + look * 4, -24 + bob)]),
		Color("3b3b8f"))
