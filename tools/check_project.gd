extends SceneTree
## Smoke test for the project configuration.
## Run: godot --headless --path . -s res://tools/check_project.gd
## Exit code 0 = all checks passed, 1 = at least one failed.

var _failures := 0


func _initialize() -> void:
	_expect_setting("display/window/size/viewport_width", 640)
	_expect_setting("display/window/size/viewport_height", 360)
	_expect_setting("display/window/stretch/mode", "viewport")
	_expect_setting("display/window/stretch/scale_mode", "integer")
	_expect_setting("rendering/textures/canvas_textures/default_texture_filter", 0)

	for action in ["move_left", "move_right", "move_up", "move_down", "pause", "cycle_aim_mode"]:
		_check(InputMap.has_action(action), "input action '%s' exists" % action)
		if InputMap.has_action(action):
			var n := InputMap.action_get_events(action).size()
			_check(n >= 2, "input action '%s' has %d events" % [action, n])

	var main_path: String = ProjectSettings.get_setting("application/run/main_scene")
	var main_scene := load(main_path) as PackedScene
	_check(main_scene != null and main_scene.can_instantiate(), "main scene '%s' loads" % main_path)

	for path in DirAccess.get_files_at("res://data/skills"):
		if path.ends_with(".tres"):
			var skill := load("res://data/skills/" + path) as SkillData
			_check(skill != null and skill.id != &"" and (skill.power_scene != null or skill.kind == SkillData.Kind.PASSIVE),
					"skill '%s' is valid" % path)

	for path in DirAccess.get_files_at("res://data/classes"):
		if path.ends_with(".tres"):
			var c := load("res://data/classes/" + path) as ClassData
			_check(c != null and c.starting_skill != null and c.skill_pool.has(c.starting_skill),
					"class '%s' is valid (starting skill in its pool)" % path)

	print("\n%s" % ("ALL CHECKS PASSED" if _failures == 0 else "%d CHECK(S) FAILED" % _failures))
	quit(1 if _failures > 0 else 0)


func _expect_setting(key: String, expected: Variant) -> void:
	var actual: Variant = ProjectSettings.get_setting(key)
	_check(actual == expected, "%s = %s (expected %s)" % [key, actual, expected])


func _check(ok: bool, label: String) -> void:
	print("[%s] %s" % ["OK" if ok else "FAIL", label])
	if not ok:
		_failures += 1
