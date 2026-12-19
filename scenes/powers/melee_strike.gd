extends Power
## Close-range punch in an arc in front of the player. Hits every enemy inside the arc,
## but nothing beyond `range` - this is what makes it a melee attack.
## Aims like other powers (auto-aim target or mouse) and only swings if something is in reach.
##
## Stats: damage, cooldown, range (px from the body centre), arc (degrees), knockback

var _cooldown := 0.0
var _side := 1.0


func _physics_process(delta: float) -> void:
	_cooldown -= delta
	if _cooldown > 0.0 or player.is_dead:
		return
	var reach := stat("range")
	var dir := player.get_aim_direction(reach + 8.0)  # +8: enemies' body radius
	if dir == Vector2.ZERO:
		return
	var hits := enemies_in_arc(player.global_position, dir, reach, deg_to_rad(stat("arc")))
	if hits.is_empty():
		return
	_cooldown = stat("cooldown")
	for enemy in hits:
		var push := player.global_position.direction_to(enemy.global_position) * stat("knockback")
		enemy.take_damage(stat("damage"), push)
	effects_layer().add_child(SwipeEffect.create(player.global_position, dir, reach, deg_to_rad(stat("arc")), data.color(), _side))
	_side = -_side
	if data.cast_sound:
		Sfx.play(data.cast_sound)


## Enemies whose body overlaps the arc (circle sector) of the given radius and total angle.
func enemies_in_arc(origin: Vector2, dir: Vector2, reach: float, arc: float) -> Array[Enemy]:
	var result: Array[Enemy] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		var e := node as Enemy
		if e == null or e.is_dying:
			continue
		var to_enemy := e.global_position - origin
		if to_enemy.length() > reach + e.radius:
			continue
		# Enemies touching the player always count, even if slightly behind the arc edge.
		if to_enemy.length() <= e.radius + Player.RADIUS or absf(dir.angle_to(to_enemy)) <= arc / 2.0:
			result.append(e)
	return result
