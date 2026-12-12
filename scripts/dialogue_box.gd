extends CanvasLayer

signal dialogue_finished

@onready var panel: PanelContainer = $PanelContainer
@onready var name_label: Label = $PanelContainer/MarginContainer/VBoxContainer/NameLabel
@onready var text_label: Label = $PanelContainer/MarginContainer/VBoxContainer/TextLabel

@onready var button1: Button = $PanelContainer/MarginContainer/VBoxContainer/TextLabel/Button
@onready var button2: Button = $PanelContainer/MarginContainer/VBoxContainer/TextLabel/Button2

@onready var quest_accept_sfx : AudioStreamPlayer = $QuestAccept
@onready var quest_complete_sfx: AudioStreamPlayer = $QuestComplete

@onready var voice_player : AudioStreamPlayer = $VoicePlayer
@export var blip_character_count: int =2
@export var pitch: float = 1.0
var chars_per_sec = 30.0


var char_counter: int = 0
var _reveal_progress: float = 0.0
var _is_typing: bool = false

var question_line: int = -1
signal line_changed(current_index: int)
signal choice_selected(accepted: bool)

var lines: Array[String] = []
var current_index: int = 0

var is_active: bool = false


func play_quest_accept_sfx() -> void:
	if quest_accept_sfx and quest_accept_sfx.stream:
		quest_accept_sfx.play()
		print("quest accept sfx")
		
func play_quest_complete_sfx() -> void:
	if quest_complete_sfx and quest_complete_sfx.stream:
		quest_complete_sfx.play()
		print("quest complete sfx")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	panel.visible = false
	button1.pressed.connect(_on_yes_pressed)
	button2.pressed.connect(_on_no_pressed)
	
func _process(delta: float) -> void:
	if not is_active or not _is_typing:
		return
		
	var total_chars := text_label.get_total_character_count()
	var previous_visible := text_label.visible_characters
	
	_reveal_progress += chars_per_sec * delta
	var next_visible := mini(int(_reveal_progress), total_chars)
	
	if next_visible > previous_visible:
		text_label.visible_characters = next_visible
		var current_char := text_label.text[next_visible -1]
		if current_char not in [" ",  "\n",  "." , ",", "!","?"]:
			char_counter += 1
			if char_counter >= blip_character_count:
				char_counter = 0
				if voice_player != null and voice_player.stream != null:
					voice_player.pitch_scale = pitch * randf_range(0.9,1.1)
					voice_player.play()
		
	if next_visible >= total_chars:
		#func here
		_finish_typing_line()
		
func _show_current_line() -> void:
	text_label.text = lines[current_index]
	text_label.visible_characters = 0
	_reveal_progress = 0.0
	char_counter = 0
	_is_typing = true
	button1.visible =false
	button2.visible = false
	
func _finish_typing_line() -> void:
	text_label.visible_characters = -1
	_is_typing = false
	if current_index == question_line:
		button1.visible = true
		button2.visible = true

func _on_yes_pressed() -> void:
	button1.visible = false
	button2.visible = false
	choice_selected.emit(true)
	play_quest_accept_sfx()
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
	if current_index <lines.size():
		_show_current_line()
	else:
		is_active = false
		panel.visible = false
		button1.visible = false
		button2.visible = false
		dialogue_finished.emit()



func start_dialogue(speaker: String, new_lines: Array[String], ask_at_line: int = -1) -> void:
	if new_lines.is_empty():
		return
	question_line = ask_at_line
	lines = new_lines
	current_index = 0
	is_active = true
	name_label.text = speaker
	panel.visible = true
	print("question line: ", question_line)
	_show_current_line()


func _unhandled_input(event: InputEvent) -> void:
	if not is_active:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		if _is_typing:
			_finish_typing_line()
		elif current_index != question_line:
			_advance_dialogue()
