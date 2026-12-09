extends CanvasLayer

signal dialogue_finished

@onready var panel: PanelContainer = $PanelContainer
@onready var name_label: Label = $PanelContainer/MarginContainer/VBoxContainer/NameLabel
@onready var text_label: Label = $PanelContainer/MarginContainer/VBoxContainer/TextLabel

@onready var button1: Button = $PanelContainer/MarginContainer/VBoxContainer/TextLabel/Button
@onready var button2: Button = $PanelContainer/MarginContainer/VBoxContainer/TextLabel/Button2

var question_line: int = -1

signal line_changed(current_index: int)

signal choice_selected(accepted: bool)

var lines: Array[String] = []
var current_index: int = 0

var is_active: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	panel.visible = false
	button1.pressed.connect(_on_yes_pressed)
	button2.pressed.connect(_on_no_pressed)	

func _on_yes_pressed() -> void:
	button1.visible = false
	button2.visible = false
	choice_selected.emit(true)
	_advance_dialogue()


func _on_no_pressed() -> void:
	button1.visible = false
	button2.visible = false
	choice_selected.emit(false)
	_advance_dialogue()


func _advance_dialogue() -> void:
	current_index += 1
	line_changed.emit(current_index)
	
	print(current_index)
	print("question line: ", question_line)
	if current_index == question_line:
		print("line",question_line,"; ask question now")
		button1.visible = true
		button2.visible = true
	if current_index <lines.size():
		text_label.text = lines[current_index]
	else:
		is_active = false
		panel.visible = false
		button1.visible = false
		button2.visible = false
		dialogue_finished.emit()



func start_dialogue(speaker: String, new_lines: Array[String], ask_at_line: int = -1) -> void:
	question_line = ask_at_line
	if new_lines.is_empty():
		return
	lines = new_lines
	current_index = 0
	is_active = true
	name_label.text = speaker
	text_label.text = lines[current_index]
	print(lines[current_index])
	button1.visible = false
	button2.visible = false
	panel.visible = true
	print("question line: ", question_line)


func _unhandled_input(event: InputEvent) -> void:
	if not is_active:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_advance_dialogue()
		
		
