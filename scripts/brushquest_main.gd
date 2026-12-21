extends Area2D

@export var speaker_name: String = "Villager"
@export var question_line: int = 2

@export var pointer: Control
@export var npc_node: Node2D
@export var item_node: Node2D

@export var easel_node: Area2D

@export var in_progress_lines: Array[String] = ["Bring my brushes back plase."]
@export var quest_id: String = ""
@export var quest_title: String = ""
@export var required_item_id: String = ""

@export var completed_lines: Array[String] = ["Thanks for bringing my brushes!"]

@export_multiline var dialogue_lines: Array[String] = [
	"Hey! I forgot my brushes again...",
	"I was painting on the bridge and I must've forgotten them there..",
	"Bring them back please, will you?"
]

const ambient_lines: Array[String] = [
	"The weather is nice today!",
	"The sky is beautiful today.",
	"The sun is really warm today, Lovely!",
	"I heard small talk is really good for people.",
	"You look great today!",
	"It's quiet out here today. Kinda nice.",
	"I love the atmosphere here.",
	"The birds sound so nice today!",
	"I love my brushes! Thank you!"
]

@export var BrushquestStatus: Node

@export var after_complete_lines: Array[String] = []

var player_in_range: CharacterBody2D = null

func _ready() -> void:
	if item_node != null and item_node.has_signal("picked_up"):
		item_node.picked_up.connect(BrushquestStatus.on_item_pickup)
	BrushquestStatus.setup(pointer, npc_node, item_node)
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
	if _has_no_quest_config() or QuestManager.is_quest_completed(quest_id):
		DialogueBox.start_dialogue(speaker_name,_pick_ambient_line(),-1)
		await DialogueBox.dialogue_finished
		player.can_move = true
		return #dont forget
		
	#QUEST COMPLETED DONE if u have the item and talk to the npc
	elif QuestManager.has_active_quest(quest_id) and _player_is_holding(player, required_item_id):
		QuestManager.complete_quest(quest_id)
		BrushquestStatus.turn_in_quest()
		
		if is_instance_valid(easel_node):
			easel_node.texture_change(true)
		
		DialogueBox.start_dialogue(speaker_name,completed_lines,-1)
		if player.has_method("clear_held_item"):
			player.clear_held_item()
		await DialogueBox.dialogue_finished
		player.can_move = true
		

	#IF u dont have the right item and talk again
	elif QuestManager.has_active_quest(quest_id) and not _player_is_holding(player, required_item_id):
		DialogueBox.start_dialogue(speaker_name,in_progress_lines,question_line)
		await DialogueBox.dialogue_finished
		player.can_move = true
	
	#IF U DONT HAVE A QUEST
	elif (QuestManager.has_active_quest(quest_id) == false):
		if not DialogueBox.choice_selected.is_connected(_on_choice_selected):
			DialogueBox.choice_selected.connect(_on_choice_selected, CONNECT_ONE_SHOT)
		
		DialogueBox.start_dialogue(speaker_name,dialogue_lines,question_line)
		await DialogueBox.dialogue_finished
		player.can_move = true
	#edge case
	else:
		player.can_move = true
		
		
func _consume_held_item(player: Node) -> void:
	print("consume called on: ", player, "/ held_sprite: ", player.get("held_sprite"))
	if player.has_method("clear_held_item"):
		player.clear_held_item()
	elif "held_item" in player:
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
			BrushquestStatus.start_quest()
		else:
			push_warning("npc quest_id is empty")
			print("npc quest_id is empty")
	else:
		print("user rejected quest")
