extends Power
## Fires bolts of chi in the aim direction (auto-aim or mouse).

const PROJECTILE := preload("res://scenes/combat/projectile.tscn")
const SPREAD := 0.21  # radians, ~12 degrees between bolts

var _cooldown := 0.0


func _physics_process(delta: float) -> void:
	_cooldown -= delta
	if _cooldown > 0.0 or player.is_dead:
		return
	var dir := player.get_aim_direction(stat("range"))
	if dir == Vector2.ZERO:
		return
	_cooldown = stat("cooldown")
	var count := int(stat("projectiles"))
	for i in count:
		var angle := (i - (count - 1) / 2.0) * SPREAD
		var bolt: Projectile = PROJECTILE.instantiate()
		bolt.setup(player.global_position, dir.rotated(angle) * stat("speed"), stat("damage"),
				int(stat("pierce")), data.color(), false)
		projectiles_layer().add_child(bolt)
	if data.cast_sound:
		Sfx.play(data.cast_sound)
