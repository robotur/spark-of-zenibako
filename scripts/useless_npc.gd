extends Area2D

@export var speaker_name: String = "Villager"

@export var in_progress_lines: Array[String] = ["Did you carry the canvas yet?"]
@export var quest_id: String = ""
@export var quest_title: String = ""
@export var required_item_id: String = ""

@export var completed_lines: Array[String] = ["Thanks for helping me."]

@export_multiline var dialogue_lines: Array[String] = [
	"Hey! I need help carrying this canvas up to my easel please...",
	"It's over there by the house.",
	"Can you help?"
]

const ambient_lines: Array[String] = [
	"The weather is nice today!",
	"The sky is beautiful today.",
	"The sun is really warm today, Lovely!",
	"I heard small talk is really good for people.",
	"You look great today!",
	"It's quiet out here today. Kinda nice.",
	"I love the atmosphere here.",
	"The birds sound so nice today!"
]



@export var after_complete_lines: Array[String] = []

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

	
func _has_no_quest_config() -> bool:
	return quest_id.strip_edges() == "" and quest_title.strip_edges() == "" and required_item_id.strip_edges() == ""

func _pick_ambient_line() -> Array[String]:
	#pick random npc small talk line
	if not after_complete_lines.is_empty():
		return[after_complete_lines.pick_random()]
	return[ambient_lines.pick_random()]
	
func interact(player: Node) -> void:
	#IF THE NPC DOESNT HAVE A QUEST
	player.can_move = false
	if _has_no_quest_config():
		DialogueBox.start_dialogue(speaker_name,_pick_ambient_line(),-1)
		await DialogueBox.dialogue_finished
		player.can_move = true
		return #dont forget
