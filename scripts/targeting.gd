class_name Targeting
## How auto-aim picks a target.

enum Mode {
	NEAREST,    ## closest enemy
	STRONGEST,  ## highest current health within range, ties go to the closer one
	MANUAL,     ## aim with the mouse, no auto-aim
}

const MODE_NAMES := {
	Mode.NEAREST: "AUTO: nearest",
	Mode.STRONGEST: "AUTO: strongest",
	Mode.MANUAL: "MANUAL: mouse",
}


static func find_target(tree: SceneTree, from: Vector2, mode: Mode, max_range: float) -> Enemy:
	var best: Enemy = null
	var best_d2 := INF
	var max_d2 := max_range * max_range
	for node in tree.get_nodes_in_group("enemies"):
		var e := node as Enemy
		if e == null or e.is_dying:
			continue
		var d2 := from.distance_squared_to(e.global_position)
		if d2 > max_d2:
			continue
		var better := false
		if best == null:
			better = true
		elif mode == Mode.STRONGEST and not is_equal_approx(e.health, best.health):
			better = e.health > best.health
		else:
			better = d2 < best_d2
		if better:
			best = e
			best_d2 = d2
	return best
