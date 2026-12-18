class_name Hud
extends Control
## Top bar: health, XP/level, wave + timer, aim mode. Built in code for the prototype.

const SPRITES := "res://assets/sprites/bars/"

var _health_bar: SpriteBar
var _xp_bar: SpriteBar
var _level_label: Label
var _wave_label: Label
var _aim_label: Label


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_icon(Vector2(6, 5), "HP_Symbol")
	_health_bar = _bar(Vector2(18, 5), "HP_bar")
	_level_label = _label(Vector2(120, 3), "Lv 1")
	_icon(Vector2(148, 5), "XP_Symbol")
	_xp_bar = _bar(Vector2(159, 7), "XP_Bar")
	_wave_label = _label(Vector2(300, 3), "")
	_aim_label = _label(Vector2(510, 3), "")


func _bar(pos: Vector2, sprite: String) -> SpriteBar:
	var bar := SpriteBar.new()
	add_child(bar)
	bar.setup(SPRITES + sprite)
	bar.position = pos
	return bar


func _icon(pos: Vector2, sprite: String) -> void:
	var icon := TextureRect.new()
	icon.texture = load(SPRITES + sprite + ".png")
	icon.position = pos
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(icon)


func _label(pos: Vector2, text: String) -> Label:
	var label := Label.new()
	label.position = pos
	label.text = text
	add_child(label)
	return label


func set_health(current: float, maximum: float) -> void:
	_health_bar.set_values(current, maximum)


func set_xp(xp: int, xp_to_next: int) -> void:
	_xp_bar.set_values(xp, xp_to_next)
	_level_label.text = "Lv %d" % Run.level


func set_wave(wave: int, time_left: float) -> void:
	_wave_label.text = "Wave %d/%d  %ds" % [wave, Run.WAVE_COUNT, ceili(time_left)]


## Big centered text that fades out after `duration` seconds.
func show_banner(text: String, duration: float) -> void:
	var banner := Label.new()
	banner.text = text
	banner.add_theme_font_size_override("font_size", 16)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner.set_anchors_preset(PRESET_FULL_RECT)
	add_child(banner)
	var tween := banner.create_tween()
	tween.tween_interval(duration * 0.7)
	tween.tween_property(banner, "modulate:a", 0.0, duration * 0.3)
	tween.tween_callback(banner.queue_free)


func set_aim_mode(mode: Targeting.Mode) -> void:
	_aim_label.text = "[Q] " + Targeting.MODE_NAMES[mode]
