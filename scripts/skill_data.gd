class_name SkillData
extends Resource
## Definition of a power (skill). One .tres file per power under data/skills/.
## Edit values in the Godot inspector; the behaviour lives in power_scene.
##
## A stat at level L = base_stats[stat] + per_level[stat] * (L - 1).
## Integer stats (e.g. projectiles) are floored, so +0.5 per level = +1 every 2 levels.

enum Element { FIRE, ICE, WIND, LIGHTNING, NATURE, SHADOW, LIGHT, POISON, METAL }

const ELEMENT_COLORS := {
	Element.FIRE: Color("ff7a3d"),
	Element.ICE: Color("8fd8ff"),
	Element.WIND: Color("b8f5d0"),
	Element.LIGHTNING: Color("fff27a"),
	Element.NATURE: Color("6fcf57"),
	Element.SHADOW: Color("8a5cc2"),
	Element.LIGHT: Color("fff6d6"),
	Element.POISON: Color("a6e04a"),
	Element.METAL: Color("c9ccd6"),
}

## ACTIVE skills have a behaviour scene and use one of the power slots.
## PASSIVE skills only modify player stats (see Player.PASSIVE_STATS) and use separate slots.
enum Kind { ACTIVE, PASSIVE }

## Stats shown as percentages in level-up texts (stored as fractions, 0.08 = +8%).
const PERCENT_STATS := ["move_speed"]

@export var id: StringName
@export var display_name := ""
@export_multiline var description := ""
@export var kind := Kind.ACTIVE
@export var element := Element.LIGHT
## Behaviour of an ACTIVE skill. Leave empty for PASSIVE skills.
@export var power_scene: PackedScene
## Sound name from the Sfx autoload played when the skill triggers (empty = none).
@export var cast_sound := ""
@export var max_level := 5
@export var base_stats: Dictionary = {}
@export var per_level: Dictionary = {}


func stat_at_level(stat: String, level: int) -> float:
	return float(base_stats.get(stat, 0.0)) + float(per_level.get(stat, 0.0)) * (level - 1)


func color() -> Color:
	return ELEMENT_COLORS[element]


## Human-readable change from `level` to `level + 1`, e.g. "damage +3, cooldown -0.1".
func level_up_summary(level: int) -> String:
	var parts: PackedStringArray = []
	for stat in per_level:
		var before := stat_at_level(stat, level)
		var after := stat_at_level(stat, level + 1)
		if stat in ["projectiles", "pierce", "strikes"]:
			before = floorf(before)
			after = floorf(after)
		var diff := after - before
		if is_zero_approx(diff):
			continue
		var prefix := "+" if diff > 0 else ""
		var label := String(stat).replace("_", " ")
		if stat in PERCENT_STATS:
			parts.append("%s %s%d%%" % [label, prefix, roundi(diff * 100.0)])
		else:
			parts.append("%s %s%s" % [label, prefix, str(snappedf(diff, 0.01))])
	return ", ".join(parts)
