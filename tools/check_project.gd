extends SceneTree
## Smoke-Test fuer die Projektkonfiguration.
## Aufruf: godot --headless --path . -s res://tools/check_project.gd
## Exit-Code 0 = alles ok, 1 = mindestens ein Check fehlgeschlagen.

var _failures := 0


func _init() -> void:
	_expect_setting("display/window/size/viewport_width", 384)
	_expect_setting("display/window/size/viewport_height", 216)
	_expect_setting("display/window/stretch/mode", "viewport")
	_expect_setting("display/window/stretch/scale_mode", "integer")
	_expect_setting("rendering/textures/canvas_textures/default_texture_filter", 0)

	for action in ["move_left", "move_right", "move_up", "move_down", "pause"]:
		_check(InputMap.has_action(action), "Input-Action '%s' existiert" % action)
		if InputMap.has_action(action):
			var n := InputMap.action_get_events(action).size()
			_check(n >= 2, "Input-Action '%s' hat %d Events" % [action, n])

	var main_path: String = ProjectSettings.get_setting("application/run/main_scene")
	var main_scene := load(main_path) as PackedScene
	_check(main_scene != null and main_scene.can_instantiate(), "Hauptszene '%s' ladbar" % main_path)

	print("\n%s" % ("ALLE CHECKS OK" if _failures == 0 else "%d CHECK(S) FEHLGESCHLAGEN" % _failures))
	quit(1 if _failures > 0 else 0)


func _expect_setting(key: String, expected: Variant) -> void:
	var actual: Variant = ProjectSettings.get_setting(key)
	_check(actual == expected, "%s = %s (erwartet %s)" % [key, actual, expected])


func _check(ok: bool, label: String) -> void:
	print("[%s] %s" % ["OK" if ok else "FAIL", label])
	if not ok:
		_failures += 1
