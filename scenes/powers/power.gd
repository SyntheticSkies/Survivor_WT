class_name Power
extends Node2D
## Base class for all powers. Lives as a child of the player and therefore moves with it.
## `data` and `player` are set before the node enters the tree.

var data: SkillData
var player: Player
var level := 1


func stat(name: String) -> float:
	return data.stat_at_level(name, level)


## Called after `level` changed. Override to react (e.g. resize an aura).
func on_level_changed() -> void:
	pass


func effects_layer() -> Node:
	return get_tree().get_first_node_in_group("effects")


func projectiles_layer() -> Node:
	return get_tree().get_first_node_in_group("projectiles")
