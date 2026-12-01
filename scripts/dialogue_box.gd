extends CanvasLayer

signal dialogue_finished

@onready var panel: PanelContainer = $PanelContainer
@onready var name_label: Label = $PanelContainer/MarginContainer/VBoxContainer/NameLabel
@onready var text_label: Label = $PanelContainer/MarginContainer/VBoxContainer/TextLabel

var lines: Array[String] = []
var current_index: int = 0
var is_active: bool = false	

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	panel.visible = false


func start_dialogue(speaker: String, new_lines: Array[String]) -> void:
	if new_lines.is_empty():
		return
	lines = new_lines
	current_index = 0
	is_active = true
	name_label.text = speaker
	text_label.text = lines[current_index]
	panel.visible = true
	
func _unhandled_input(event: InputEvent) -> void:
	if not is_active:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		current_index += 1
		if current_index <lines.size():
			text_label.text = lines[current_index]
		else:
			is_active = false
			panel.visible = false
			dialogue_finished.emit()
