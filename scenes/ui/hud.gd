class_name Hud
extends Control
## Top bar: health, XP/level, wave + timer, aim mode. Built in code for the prototype.

var _health_bar: ProgressBar
var _xp_bar: ProgressBar
var _level_label: Label
var _wave_label: Label
var _aim_label: Label


func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_health_bar = _bar(Vector2(8, 4), Vector2(90, 8), Color("e05050"))
	_level_label = _label(Vector2(104, 1), "Lv 1")
	_xp_bar = _bar(Vector2(140, 4), Vector2(120, 8), Color("7cf0ff"))
	_wave_label = _label(Vector2(270, 1), "")
	_aim_label = _label(Vector2(370, 1), "")


func _bar(pos: Vector2, size_: Vector2, color: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.position = pos
	bar.size = size_
	bar.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.5)
	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", bg)
	add_child(bar)
	return bar


func _label(pos: Vector2, text: String) -> Label:
	var label := Label.new()
	label.position = pos
	label.text = text
	add_child(label)
	return label


func set_health(current: float, maximum: float) -> void:
	_health_bar.max_value = maximum
	_health_bar.value = current


func set_xp(xp: int, xp_to_next: int) -> void:
	_xp_bar.max_value = xp_to_next
	_xp_bar.value = xp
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
