class_name WaveDirector
extends Node
## Runs one wave at a time: spawns enemies (with a warning marker) until the timer ends.
## Melee enemies spawn close to the player, ranged ones far away.

signal wave_finished(wave: int)

const ENEMIES := {
	"melee": preload("res://scenes/enemies/enemy_melee.tscn"),
	"ranged": preload("res://scenes/enemies/enemy_ranged.tscn"),
	"charger": preload("res://scenes/enemies/enemy_charger.tscn"),
}
## Spawn distance from the player (min, max) per enemy type.
const SPAWN_DISTANCE := {
	"melee": Vector2(50, 110),
	"ranged": Vector2(150, 260),
	"charger": Vector2(110, 180),
}

@export var enemies_parent: Node2D

var time_left := 0.0
var running := false
var _spawn_timer := 0.0


func start_wave(wave: int) -> void:
	Run.wave = wave
	time_left = wave_duration(wave)
	_spawn_timer = 0.5
	running = true


func stop() -> void:
	running = false


## Enemy pressure in the first wave, relative to the base curve (0.8 = 20% fewer spawns).
const EARLY_PRESSURE := 0.8
## Wave from which the full pressure applies; in between it ramps up linearly.
const FULL_PRESSURE_WAVE := 5


static func wave_duration(wave: int) -> float:
	return 20.0 + 5.0 * (wave - 1)


## Multiplier on the spawn rate: EARLY_PRESSURE in wave 1, 1.0 from FULL_PRESSURE_WAVE on.
static func pressure(wave: int) -> float:
	var t := clampf(float(wave - 1) / (FULL_PRESSURE_WAVE - 1), 0.0, 1.0)
	return lerpf(EARLY_PRESSURE, 1.0, t)


## Seconds between spawn groups. Base curve shrinks each wave; lower pressure = longer gaps.
static func spawn_interval(wave: int) -> float:
	var base := maxf(1.4 - 0.18 * (wave - 1), 0.45)
	return base / pressure(wave)


static func health_multiplier(wave: int) -> float:
	return 1.0 + 0.3 * (wave - 1)


## Relative spawn chances per wave: wave 1 melee only, ranged from 2, chargers from 3.
static func type_weights(wave: int) -> Dictionary:
	return {
		"melee": 6.0,
		"ranged": 0.0 if wave < 2 else 2.0,
		"charger": 0.0 if wave < 3 else 1.5,
	}


func _physics_process(delta: float) -> void:
	if not running:
		return
	time_left -= delta
	if time_left <= 0.0:
		time_left = 0.0
		running = false
		wave_finished.emit(Run.wave)
		return
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = spawn_interval(Run.wave)
		var group_size := randi_range(1, 1 + Run.wave / 2)
		for i in group_size:
			_spawn(_pick_type())


func _pick_type() -> String:
	var weights := type_weights(Run.wave)
	var total := 0.0
	for w in weights.values():
		total += w
	var roll := randf() * total
	for type in weights:
		roll -= weights[type]
		if roll <= 0.0:
			return type
	return "melee"


func _spawn(type: String) -> void:
	var player: Player = get_tree().get_first_node_in_group("player")
	var center := player.global_position if player else Arena.RECT.get_center()
	var range_: Vector2 = SPAWN_DISTANCE[type]
	var pos := Arena.random_point(10.0)
	for attempt in 12:
		var candidate := center + Vector2.from_angle(randf() * TAU) * randf_range(range_.x, range_.y)
		if Arena.RECT.grow(-10.0).has_point(candidate):
			pos = candidate
			break
	var marker := SpawnMarker.new()
	marker.position = pos
	marker.enemy_scene = ENEMIES[type]
	marker.health_multiplier = health_multiplier(Run.wave)
	enemies_parent.add_child(marker)
