extends Node
## Plays sound effects by name. Autoloaded as `Sfx`.  Usage: Sfx.play("punch")
##
## A name maps to one or more files in assets/audio/sfx/ (a random one is picked).
## Each play gets a slight random pitch so repeated sounds don't feel mechanical.
## Frequent sounds are throttled (MIN_INTERVAL) so 50 hits in one frame stay one sound.

const DIR := "res://assets/audio/sfx/"
const VOICES := 16

## name -> [files, volume_db, min_interval_s]
const SOUNDS := {
	"punch": [["punch_1.wav", "punch_2.wav", "punch_3.wav"], -4.0, 0.05],
	"swing": [["swing.wav"], -14.0, 0.08],
	"hit": [["hit_1.ogg", "hit_2.ogg", "hit_3.ogg"], -8.0, 0.05],
	"enemy_die": [["enemy_die_1.wav", "enemy_die_2.wav", "enemy_die_3.wav"], -10.0, 0.06],
	"xp_pickup": [["xp_pickup.wav"], -16.0, 0.05],
	"level_up": [["level_up.wav"], -4.0, 0.0],
	"player_hurt": [["player_hurt.wav"], -2.0, 0.1],
	"cast_bolt": [["cast_bolt.wav"], -14.0, 0.1],
	"cast_fire": [["cast_fire.wav"], -14.0, 0.15],
	"thunder": [["thunder.wav"], -8.0, 0.08],
	"wave_clear": [["wave_clear.wav"], -4.0, 0.0],
	"victory": [["victory.wav"], -2.0, 0.0],
	"defeat": [["defeat.wav"], -2.0, 0.0],
	"ui_select": [["ui_select.ogg"], -6.0, 0.03],
	"ui_confirm": [["ui_confirm.ogg"], -6.0, 0.0],
}

## Set to false to silence all sounds (used by headless tests).
var enabled := true

var _streams := {}
var _last_played := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS  # UI sounds while paused
	for i in VOICES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	for sound in SOUNDS:
		var streams: Array[AudioStream] = []
		for file in SOUNDS[sound][0]:
			streams.append(load(DIR + file))
		_streams[sound] = streams


func play(sound: String, pitch_variation := 0.08) -> void:
	if not enabled:
		return
	if not SOUNDS.has(sound):
		push_warning("Unknown sound: " + sound)
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_played.get(sound, -1.0) < SOUNDS[sound][2]:
		return
	_last_played[sound] = now
	var p := _players[_next]
	_next = (_next + 1) % VOICES
	p.stream = _streams[sound].pick_random()
	p.volume_db = SOUNDS[sound][1]
	p.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	p.play()


func _exit_tree() -> void:
	for p in _players:
		p.stop()
