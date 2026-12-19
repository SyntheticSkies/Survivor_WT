class_name ChoiceScreen
extends Control
## Generic modal panel: title, text and a column of buttons. Pauses the game while open.
## Used for level-up choices, wave end, pause, game over and victory.

signal chosen(index: int)

var _title: Label
var _body: Label
var _buttons: VBoxContainer


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_preset(PRESET_FULL_RECT)
	visible = false

	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(PRESET_FULL_RECT)
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(260, 0)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	_body = Label.new()
	_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_body)
	_buttons = VBoxContainer.new()
	box.add_child(_buttons)


## Shows the panel. Each entry of `options` becomes a button; pressing it emits chosen(index).
func open(title: String, body: String, options: PackedStringArray) -> void:
	_title.text = title
	_body.text = body
	_body.visible = not body.is_empty()
	for child in _buttons.get_children():
		child.queue_free()
	for i in options.size():
		var button := Button.new()
		button.text = options[i]
		button.pressed.connect(choose.bind(i))
		button.focus_entered.connect(Sfx.play.bind("ui_select"))
		_buttons.add_child(button)
	visible = true
	get_tree().paused = true
	if _buttons.get_child_count() > 0:
		(_buttons.get_child(0) as Button).grab_focus.call_deferred()


func choose(index: int) -> void:
	if not visible:
		return
	visible = false
	get_tree().paused = false
	Sfx.play("ui_confirm")
	chosen.emit(index)
