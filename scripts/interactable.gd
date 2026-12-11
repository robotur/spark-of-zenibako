extends Area2D

@export var speaker_name: String = "Villager"
@export var question_line: int = 2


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
	print("id: ", quest_id, " // active = ", QuestManager.has_active_quest(quest_id), "required: "+ required_item_id+ " // held = ", player.get("held_item"))
	player.can_move = false
	#quest id check here
	#quest active and player holding item (success)
	if quest_id != "" and QuestManager.has_active_quest(quest_id) and _player_is_holding(player, required_item_id):
		_consume_held_item(player)
		QuestManager.complete_quest(quest_id)
		DialogueBox.start_dialogue(speaker_name, completed_lines, -1)
		await DialogueBox.dialogue_finished
		player.can_move = true
		return
	#if quest_id != "" and not QuestManager.quests.has(quest_id) and question_line >= 0:
		#DialogueBox.choice_selected.connect(_on_choice_selected, CONNECT_ONE_SHOT)
		
	#quest active but player doesnt have item yet (reminder)
	if quest_id != "" and QuestManager.has_active_quest(quest_id):
		DialogueBox.start_dialogue(speaker_name, in_progress_lines, -1)
		await DialogueBox.dialogue_finished
		player.can_move = true
		return
	
	#quest not started yet (first time talking/normal dialogue)
	if question_line >= 0 and not QuestManager.quests.has(quest_id):
		if not DialogueBox.choice_selected.is_connected(_on_choice_selected):
			DialogueBox.choice_selected.connect(_on_choice_selected, CONNECT_ONE_SHOT)

	DialogueBox.start_dialogue(speaker_name, dialogue_lines, question_line)
	await DialogueBox.dialogue_finished
	player.can_move = true
	
func _consume_held_item(player: Node) -> void:
	if "held_item_id" in player:
		player.held_item = ""
		
func _player_is_holding(player: Node, item_id: String) -> bool:
	if  item_id.strip_edges() == "" or player == null:
		return false
	if "held_item" in player:
		return str(player.held_item).strip_edges() == item_id.strip_edges()
	return false
	
	
func _on_choice_selected(accepted:bool) -> void:
	print("choice selected fired")
	if accepted:
		print("user accepted quest")
		if quest_id != "":
			QuestManager.start_quest(quest_id, quest_title, required_item_id)
		else:
			push_warning("npc quest_id is empty")
			print("npc quest_id is empty")
	else:
		print("user rejected quest")
