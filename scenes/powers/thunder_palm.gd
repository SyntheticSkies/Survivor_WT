extends Power
## Calls down lightning on random enemies within range.

var _cooldown := 0.5


func _physics_process(delta: float) -> void:
	_cooldown -= delta
	if _cooldown > 0.0 or player.is_dead:
		return
	var max_d2 := stat("range") * stat("range")
	var candidates: Array[Enemy] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		var e := node as Enemy
		if e and not e.is_dying and e.global_position.distance_squared_to(global_position) <= max_d2:
			candidates.append(e)
	if candidates.is_empty():
		return
	_cooldown = stat("cooldown")
	candidates.shuffle()
	for i in mini(int(stat("strikes")), candidates.size()):
		var target := candidates[i]
		effects_layer().add_child(StrikeEffect.create(target.global_position, data.color()))
		target.take_damage(stat("damage"))
	if data.cast_sound:
		Sfx.play(data.cast_sound)
