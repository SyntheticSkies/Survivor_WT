extends SceneTree
## Headless gameplay simulation: picks a class, plays the first two waves with an
## invulnerable, standing player, auto-picks level-ups and checks that the core loop works.
## Run: godot --headless --path . --fixed-fps 60 -s res://tools/sim_test.gd -- --class=0
##   --class=N  index into Main.classes (0 = Monk, 1 = Elementalist), default 0
## Exit code 0 = all checks passed, 1 = at least one failed.

const MAX_SIM_TIME := 60.0

var _main: Node
var _run: Node  # autoload; looked up at runtime because -s scripts compile before autoloads exist
var _class_index := 0
var _time := 0.0
var _failures := 0
var _max_enemies := 0
var _level_ups_taken := 0
var _wave_end_seen := false
var _seen_types := {}


func _initialize() -> void:
	seed(12345)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--class="):
			_class_index = int(arg.trim_prefix("--class="))
	_run = root.get_node("Run")
	root.get_node("Sfx").enabled = false  # silent: playing sounds at exit show up as leaks
	_main = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(_main)


func _process(delta: float) -> bool:
	_time += delta
	_main.player.god_mode = true  # set here: player is only ready after the first frame
	var screen = _main.screen  # untyped: naming ChoiceScreen would compile the Sfx autoload reference too early

	if screen.visible:
		match _main.phase:
			_main.Phase.CLASS_SELECT:
				screen.choose(_class_index)
			_main.Phase.LEVEL_UP:
				_level_ups_taken += 1
				screen.choose(0)
			_main.Phase.WAVE_END:
				_wave_end_seen = true
				screen.choose(0)

	var enemies := get_nodes_in_group("enemies")
	_max_enemies = maxi(_max_enemies, enemies.size())
	for e in enemies:
		_seen_types[e.scene_file_path.get_file()] = true

	if _run.wave >= 2 and _main.phase == _main.Phase.WAVE and _main.wave_director.time_left < 5.0:
		_finish()
		return true
	if _time > MAX_SIM_TIME:
		_check(false, "reached wave 2 within %d s (stuck in wave %d)" % [MAX_SIM_TIME, _run.wave])
		_finish()
		return true
	return false


func _finish() -> void:
	var p = _main.player
	var cls = p.player_class
	print("class %s, sim time %.1fs, wave %d, level %d, kills %d, max enemies %d, skills %s"
			% [cls.id if cls else "-", _time, _run.wave, _run.level, _run.enemies_killed, _max_enemies,
			p.get_powers().map(func(pw): return "%s Lv%d" % [pw.data.id, pw.level])])

	# Class setup
	var expected_class = _main.classes[_class_index]
	_check(cls == expected_class, "class '%s' was applied" % expected_class.id)
	_check(p.get_power(expected_class.starting_skill.id) != null, "starts with %s" % expected_class.starting_skill.id)
	_check(is_equal_approx(p.base_move_speed, expected_class.base_move_speed), "class base speed applied")

	# Core loop
	_check(_max_enemies > 0, "enemies spawned")
	_check(_seen_types.has("enemy_ranged.tscn"), "ranged enemies appear in wave 2")
	_check(_run.enemies_killed > 0, "powers killed enemies")
	_check(_run.level > 1, "player gained levels from XP")
	_check(_level_ups_taken > 0, "level-up screen offered choices")
	_check(not _wave_end_seen, "no shop screen after wave 1 (shop every %d waves)" % _run.SHOP_EVERY_N_WAVES)
	_check(_run.wave == 2, "second wave started automatically after the break")
	for pw in p.get_powers():
		_check(cls.skill_pool.has(pw.data), "owned skill %s belongs to the class pool" % pw.data.id)

	# Tuning curves (script looked up at runtime: referencing WaveDirector directly would
	# pull the Run autoload into this script's compilation, which fails for -s scripts)
	var _wd: Script = _main.wave_director.get_script()
	_check(is_equal_approx(_wd.pressure(1), 0.8), "wave 1 pressure is 80 percent")
	_check(is_equal_approx(_wd.pressure(_wd.FULL_PRESSURE_WAVE), 1.0), "full pressure from wave %d" % _wd.FULL_PRESSURE_WAVE)
	_check(_wd.spawn_interval(1) > _wd.spawn_interval(2), "spawns get faster each wave")

	# Passive skills: speed = base * (1 + sum of passive bonuses)
	var hog = load("res://data/skills/hog_wild.tres")
	_check(is_equal_approx(p.move_speed, p.base_move_speed * (1.0 + p.passive_bonus("move_speed"))),
			"move speed %.1f matches passive bonuses" % p.move_speed)
	_check(hog.level_up_summary(1) == "move speed +8%", "level-up text: %s" % hog.level_up_summary(1))

	_check_melee_reach()
	_check_views(p)
	print("\n%s" % ("ALL CHECKS PASSED" if _failures == 0 else "%d CHECK(S) FAILED" % _failures))
	# Free the game scene now so nothing is still alive at exit (avoids leak warnings).
	root.remove_child(_main)
	_main.free()
	# Exit code is set via quit(); returning true from _process ends the loop.
	quit(1 if _failures > 0 else 0)


## The monk's melee punch must hit enemies in reach and in front, but nothing beyond reach.
func _check_melee_reach() -> void:
	for e in get_nodes_in_group("enemies"):
		e.despawn()
	var pawnch = load("res://data/skills/pawnch.tres")
	var strike = pawnch.power_scene.instantiate()
	strike.data = pawnch
	strike.player = _main.player
	var origin: Vector2 = _main.player.global_position
	var reach: float = pawnch.base_stats["range"]
	var near = _spawn_enemy(origin + Vector2(reach * 0.8, 0))
	var far = _spawn_enemy(origin + Vector2(reach + 30.0, 0))
	var behind = _spawn_enemy(origin + Vector2(-reach * 0.8, 0))
	root.add_child(strike)
	var hits: Array = strike.enemies_in_arc(origin, Vector2.RIGHT, reach, deg_to_rad(pawnch.base_stats["arc"]))
	_check(hits.has(near), "melee hits enemy in reach")
	_check(not hits.has(far), "melee does NOT hit enemy beyond reach")
	_check(not hits.has(behind), "melee does NOT hit enemy behind")
	strike.free()


func _spawn_enemy(at: Vector2) -> Node:
	var e = load("res://scenes/enemies/enemy_melee.tscn").instantiate()
	_main.enemies.add_child(e)
	e.global_position = at
	e.set_physics_process(false)
	return e


func _check(ok: bool, label: String) -> void:
	print("[%s] %s" % ["OK" if ok else "FAIL", label])
	if not ok:
		_failures += 1


## Walking up shows the back, down the front, sideways/diagonal the side view (flipped right).
func _check_views(p) -> void:
	var cases := [[Vector2.UP, 2, false], [Vector2.DOWN, 1, false],
			[Vector2.RIGHT, 0, true], [Vector2.LEFT, 0, false], [Vector2(0.7, 0.7), 0, true]]
	for c in cases:
		p._update_sprite(c[0], 0.016)
		var sprite: Sprite2D = p.get_node("Sprite")
		_check(p.view == c[1] and sprite.flip_h == c[2],
				"walking %s -> view %d, flipped %s" % [c[0], p.view, sprite.flip_h])
