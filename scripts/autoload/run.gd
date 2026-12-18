extends Node
## State of the current run (XP, level, wave, stats). Autoloaded as `Run`.
## Reset at the start of every run via reset().

signal xp_changed(xp: int, xp_to_next: int)
signal level_gained(level: int)

const WAVE_COUNT := 5
## The shop opens after every N-th wave; other waves end with a short break.
const SHOP_EVERY_N_WAVES := 3
const BREAK_BETWEEN_WAVES := 2.0

var level := 1
var xp := 0
var wave := 0
var pending_level_ups := 0
var enemies_killed := 0


func reset() -> void:
	level = 1
	xp = 0
	wave = 0
	pending_level_ups = 0
	enemies_killed = 0
	xp_changed.emit(xp, xp_to_next())


## XP needed to go from the current level to the next one.
## Quadratic curve: cheap early level-ups, each further one costs noticeably more.
## Lv1->2: 3, ->3: 6, ->4: 11, ->5: 18, ->6: 27, ->7: 38, ->8: 51 ...
func xp_to_next() -> int:
	var n := level - 1
	return 3 + 2 * n + n * n


func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_to_next():
		xp -= xp_to_next()
		level += 1
		pending_level_ups += 1
		level_gained.emit(level)
	xp_changed.emit(xp, xp_to_next())
