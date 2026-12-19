extends Node2D
## Game scene: wires player, waves, pickups and UI together and owns the game flow.
##
## Flow: CLASS_SELECT -> WAVE -> (level-ups pause the game) -> wave timer ends -> enemies
## vanish, remaining XP is collected -> open level-ups -> WAVE_END (shop later) -> next WAVE.

enum Phase { CLASS_SELECT, WAVE, LEVEL_UP, WAVE_END, PAUSED, OVER }

## Playable classes in menu order. Add a new class here after creating its .tres.
var classes: Array[ClassData] = [
	preload("res://data/classes/monk.tres"),
	preload("res://data/classes/elementalist.tres"),
]

var phase := Phase.CLASS_SELECT
var _wave_over := false
var _level_up_options: Array[Dictionary] = []

@onready var player: Player = $Player
@onready var enemies: Node2D = $Enemies
@onready var pickups: Node2D = $Pickups
@onready var projectiles: Node2D = $Projectiles
@onready var wave_director: WaveDirector = $WaveDirector
@onready var ui_root: Control = $UI/Root
@onready var hud: Hud = $UI/Root/Hud
@onready var screen: ChoiceScreen = $UI/Root/ChoiceScreen


func _ready() -> void:
	var theme := Theme.new()
	theme.default_font_size = 8
	ui_root.theme = theme

	Run.reset()
	Run.xp_changed.connect(hud.set_xp)
	Run.level_gained.connect(_on_level_gained)
	player.health_changed.connect(hud.set_health)
	player.aim_mode_changed.connect(hud.set_aim_mode)
	player.died.connect(_on_player_died)
	enemies.child_entered_tree.connect(_on_enemies_child_added)
	wave_director.wave_finished.connect(_on_wave_finished)
	screen.chosen.connect(_on_choice)

	hud.set_health(player.health, player.max_health)
	hud.set_xp(Run.xp, Run.xp_to_next())
	hud.set_aim_mode(player.aim_mode)

	player.global_position = Arena.RECT.get_center()
	_open_class_select()


func _open_class_select() -> void:
	phase = Phase.CLASS_SELECT
	var labels: PackedStringArray = []
	for c in classes:
		labels.append("%s (%s)\n%s" % [c.display_name, c.animal, c.description])
	screen.open("Choose your hero", "", labels)


func _start_run(c: ClassData) -> void:
	player.apply_class(c)
	_start_wave(1)


func _process(_delta: float) -> void:
	hud.set_wave(Run.wave, wave_director.time_left)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and phase == Phase.WAVE:
		phase = Phase.PAUSED
		screen.open("Paused", "", ["Resume"])


func _start_wave(wave: int) -> void:
	phase = Phase.WAVE
	wave_director.start_wave(wave)


# --- Enemies & XP -------------------------------------------------------------

func _on_enemies_child_added(node: Node) -> void:
	if node is Enemy:
		node.died.connect(_on_enemy_died)


func _on_enemy_died(enemy: Enemy) -> void:
	var gem := XpGem.new()
	gem.value = enemy.xp_value
	gem.position = enemy.global_position
	pickups.add_child.call_deferred(gem)


func _on_wave_finished(_wave: int) -> void:
	_wave_over = true
	phase = Phase.WAVE_END
	for child in enemies.get_children():
		if child is Enemy:
			child.despawn()
		else:
			child.queue_free()
	for child in projectiles.get_children():
		child.queue_free()
	for gem in get_tree().get_nodes_in_group("xp_gems"):
		gem.collect()
	_continue()


# --- Level-ups & screens ------------------------------------------------------

func _on_level_gained(_level: int) -> void:
	if phase == Phase.WAVE:
		_open_level_up()


func _open_level_up() -> void:
	phase = Phase.LEVEL_UP
	_level_up_options = UpgradePool.roll(player, player.player_class.skill_pool, 3)
	Sfx.play("level_up", 0.0)
	var labels: PackedStringArray = []
	for option in _level_up_options:
		labels.append("%s\n%s" % [option["title"], option["text"]])
	screen.open("Level %d!" % (Run.level - Run.pending_level_ups + 1), "Choose a blessing", labels)


## Decides what comes next after a level-up choice or the end of a wave.
func _continue() -> void:
	if Run.pending_level_ups > 0:
		_open_level_up()
	elif _wave_over:
		_wave_over = false
		_show_wave_end()
	else:
		phase = Phase.WAVE


func _show_wave_end() -> void:
	if Run.wave >= Run.WAVE_COUNT:
		phase = Phase.OVER
		Sfx.play("victory", 0.0)
		screen.open("Victory!", _run_summary(), ["Play again"])
		return
	phase = Phase.WAVE_END
	Sfx.play("wave_clear", 0.0)
	if Run.wave % Run.SHOP_EVERY_N_WAVES == 0:
		screen.open("Wave %d cleared" % Run.wave, "The shop will appear here (milestone 2).",
				["Start wave %d" % (Run.wave + 1)])
	else:
		hud.show_banner("Wave %d cleared!" % Run.wave, Run.BREAK_BETWEEN_WAVES)
		await get_tree().create_timer(Run.BREAK_BETWEEN_WAVES, false).timeout
		if phase == Phase.WAVE_END:
			_start_wave(Run.wave + 1)


func _on_player_died() -> void:
	phase = Phase.OVER
	wave_director.stop()
	Sfx.play("defeat", 0.0)
	screen.open("Defeated", _run_summary(), ["Try again"])


func _on_choice(index: int) -> void:
	match phase:
		Phase.CLASS_SELECT:
			_start_run(classes[index])
		Phase.LEVEL_UP:
			UpgradePool.apply(player, _level_up_options[index])
			Run.pending_level_ups -= 1
			_continue()
		Phase.PAUSED:
			phase = Phase.WAVE
		Phase.WAVE_END:
			_start_wave(Run.wave + 1)
		Phase.OVER:
			get_tree().reload_current_scene()


func _run_summary() -> String:
	return "Wave %d - Level %d - %d enemies defeated" % [Run.wave, Run.level, Run.enemies_killed]
