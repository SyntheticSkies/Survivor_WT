class_name ClassData
extends Resource
## A playable class (archetype). One .tres per class under data/classes/.
## Defines the animal's look, base stats, the default attack and which skills can be offered.

@export var id: StringName
@export var display_name := ""
## Animal shown in menus, e.g. "Hedgehog".
@export var animal := ""
@export_multiline var description := ""

@export_group("Look")
## Sprite facing left, feet at the bottom centre. Empty = placeholder drawing.
@export var sprite: Texture2D
## Optional views; the side sprite is used while one is missing.
## Front = walking down (towards the camera), back = walking up. Not flipped.
@export var sprite_front: Texture2D
@export var sprite_back: Texture2D
@export var sprite_offset := Vector2(0, -9)
@export var placeholder_color := Color.WHITE

@export_group("Base stats")
@export var max_health := 30.0
@export var base_move_speed := 70.0
@export var pickup_radius := 28.0

@export_group("Skills")
## The default attack the class starts with.
@export var starting_skill: SkillData
## Skills that level-ups may offer (the starting skill should be part of it).
@export var skill_pool: Array[SkillData] = []
