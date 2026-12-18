extends SceneTree
## Headless gameplay simulation: plays the first two waves with an invulnerable,
## standing player, auto-picks level-ups and checks that the core loop works.
## Run: godot --headless --path . --fixed-fps 60 -s res://tools/sim_test.gd
## Exit code 0 = all checks passed, 1 = at least one failed.

const MAX_SIM_TIME := 60.0

var _main: Node
var _run: Node  # autoload; looked up at runtime because -s scripts compile before autoloads exist
var _time := 0.0
var _failures := 0
var _max_enemies := 0
var _level_ups_taken := 0
var _wave_end_seen := false
var _seen_types := {}


func _initialize() -> void:
	seed(12345)
	_run = root.get_node("Run")
	_main = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(_main)


func _process(delta: float) -> bool:
	_time += delta
	_main.player.god_mode = true  # set here: player is only ready after the first frame
	var screen: ChoiceScreen = _main.screen

	if screen.visible:
		match _main.phase:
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
	print("sim time %.1fs, wave %d, level %d, kills %d, max enemies %d, powers %d"
			% [_time, _run.wave, _run.level, _run.enemies_killed, _max_enemies, _main.player.get_powers().size()])
	_check(_max_enemies > 0, "enemies spawned")
	_check(_seen_types.has("enemy_ranged.tscn"), "ranged enemies appear in wave 2")
	_check(_run.enemies_killed > 0, "powers killed enemies")
	_check(_run.level > 1, "player gained levels from XP")
	_check(_level_ups_taken > 0, "level-up screen offered choices")
	_check(not _wave_end_seen, "no shop screen after wave 1 (shop every %d waves)" % _run.SHOP_EVERY_N_WAVES)
	_check(_run.wave == 2, "second wave started automatically after the break")
	# Tuning curves (script looked up at runtime: referencing WaveDirector directly would
	# pull the Run autoload into this script's compilation, which fails for -s scripts)
	var _wd: Script = _main.wave_director.get_script()
	_check(is_equal_approx(_wd.pressure(1), 0.8), "wave 1 pressure is 80 percent")
	_check(is_equal_approx(_wd.pressure(_wd.FULL_PRESSURE_WAVE), 1.0), "full pressure from wave %d" % _wd.FULL_PRESSURE_WAVE)
	_check(_wd.spawn_interval(1) > _wd.spawn_interval(2), "spawns get faster each wave")
	# Passive skill: Hog Wild raises move speed (+12% at Lv1, +8% per level)
	var p = _main.player
	var hog = load("res://data/skills/hog_wild.tres")
	if p.get_power(hog.id) == null:
		p.add_power(hog)
	var lvl: int = p.get_power(hog.id).level
	var expected: float = p.base_move_speed * (1.0 + 0.12 + 0.08 * (lvl - 1))
	_check(is_equal_approx(p.move_speed, expected), "Hog Wild Lv%d: speed %.1f (expected %.1f)" % [lvl, p.move_speed, expected])
	_check(hog.level_up_summary(1) == "move speed +8%", "level-up text: %s" % hog.level_up_summary(1))
	print("\n%s" % ("ALL CHECKS PASSED" if _failures == 0 else "%d CHECK(S) FAILED" % _failures))
	# Exit code is set via quit(); returning true from _process ends the loop.
	quit(1 if _failures > 0 else 0)


func _check(ok: bool, label: String) -> void:
	print("[%s] %s" % ["OK" if ok else "FAIL", label])
	if not ok:
		_failures += 1
