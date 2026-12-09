extends Area2D

@export var speaker_name: String = "Villager"
@export var question_line: int = 2

@export_multiline var dialogue_lines: Array[String] = [
	"Hey! I need help carrying this canvas up to my easel please...",
	"It's over there by the house.",
	"Can you help?"
]


var player_in_range: CharacterBody2D = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		player_in_range = body

func _on_body_exited(body: Node2D) -> void:
	if body == player_in_range:
		player_in_range = null

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range == null or not player_in_range.can_move:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		interact(player_in_range)

func interact(player: Node) -> void:
	player.can_move = false
	DialogueBox.choice_selected.connect(_on_choice_selected, CONNECT_ONE_SHOT)
	DialogueBox.start_dialogue(speaker_name, dialogue_lines, question_line)
	await DialogueBox.dialogue_finished
	player.can_move = true
	
func _on_choice_selected(accepted:bool) -> void:
	if accepted:
		print("user accepted quest")
	else:
		print("user rejected quest")
