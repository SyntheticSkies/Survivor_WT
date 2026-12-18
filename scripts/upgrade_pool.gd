class_name UpgradePool
## Rolls the options offered on level-up. Pure logic, no UI, so it can be tested in isolation.
##
## An option is a Dictionary:
##   { "kind": "new_power",   "skill": SkillData, "title": ..., "text": ... }
##   { "kind": "power_level", "skill": SkillData, "title": ..., "text": ... }
##   { "kind": "stat",        "stat": String, "amount": float, "title": ..., "text": ... }

const STAT_UPGRADES := [
	{ "stat": "max_health", "amount": 5.0, "title": "Thick Quills", "text": "max health +5" },
	{ "stat": "move_speed", "amount": 0.08, "title": "Swift Paws", "text": "move speed +8%" },
	{ "stat": "pickup_radius", "amount": 0.25, "title": "Curious Nose", "text": "pickup radius +25%" },
]


static func roll(player: Player, skills: Array[SkillData], count: int) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	var owned := player.get_powers()
	for skill in skills:
		var power := player.get_power(skill.id)
		if power == null:
			if owned.size() < Player.MAX_POWERS:
				options.append({
					"kind": "new_power", "skill": skill,
					"title": "NEW: %s" % skill.display_name, "text": skill.description,
				})
		elif power.level < skill.max_level:
			options.append({
				"kind": "power_level", "skill": skill,
				"title": "%s Lv %d" % [skill.display_name, power.level + 1],
				"text": skill.level_up_summary(power.level),
			})
	for s in STAT_UPGRADES:
		var option: Dictionary = s.duplicate()
		option["kind"] = "stat"
		options.append(option)
	options.shuffle()
	return options.slice(0, count)


static func apply(player: Player, option: Dictionary) -> void:
	match option["kind"]:
		"new_power":
			player.add_power(option["skill"])
		"power_level":
			player.level_up_power(option["skill"].id)
		"stat":
			player.apply_stat_bonus(option["stat"], option["amount"])
