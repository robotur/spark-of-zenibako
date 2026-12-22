extends Area2D

#old interactable.gd

@export var speaker_name: String = "Villager"
@export var question_line: int = 2

@export var pointer: Control
@export var npc_node: Node2D
@onready var easel_node: Area2D = $"../../Easel"
@export var canvas_node: Node2D
@export var item_node: Node2D

@export var in_progress_lines: Array[String] = ["Did you carry the canvas yet?"]
@export var quest_id: String = ""
@export var quest_title: String = ""
@export var required_item_id: String = ""

@export var completed_lines: Array[String] = ["Thanks for helping me."]

@export var busy_lines: Array[String] = ["It seems you're busy helping someone else, come back later."]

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
	CanvasquestStatus.setup(pointer, npc_node, easel_node, item_node)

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
	#if you dont have a quest, npc asks question
	#if you say no nothing happens
	#if you say yes, quest starts & canvas status is set to FIND CANVAS.
	#if you tak again while FIND CANVAS, npc says quest reminder.
	#when you pick up the canvas item, the pointer moves to the canvas minigame.
	#when you complete the minigame, canvas status is set to RETURN and the pointer moves to the npc.
	#when you talk to the npc while the status is RETURN, the quest finishes.
	
	#IF THE NPC DOESNT HAVE A QUEST
	player.can_move = false
	if _has_no_quest_config():
		DialogueBox.start_dialogue(speaker_name,_pick_ambient_line(),-1)
		await DialogueBox.dialogue_finished
		player.can_move = true
		return #dont forget
		
	#quest stages:
	#IF QUEST IS DONE already
	if QuestManager.is_quest_completed(quest_id):
		DialogueBox.start_dialogue(speaker_name,_pick_ambient_line(),-1)
		await DialogueBox.dialogue_finished
		player.can_move = true
		return
	#IF YOU ALREADY HAVE ANOTHER QUEST (REJECT, BUSY)
	elif QuestManager.is_busy() and not QuestManager.has_active_quest(quest_id):
		DialogueBox.start_dialogue(speaker_name, busy_lines, -1)
		await DialogueBox.dialogue_finished
		player.can_move = true
		
	#IF MINIGAME IS DONE (LIKE COLLECT REWARD)
	elif QuestManager.has_active_quest(quest_id) and CanvasquestStatus.stage == CanvasquestStatus.Stage.RETURN:
		CanvasquestStatus.turn_in_quest()
		DialogueBox.start_dialogue(speaker_name,completed_lines,-1)
		DialogueBox.play_quest_complete_sfx()
		QuestManager.complete_quest(quest_id) #!!
		CanvasquestStatus._sync_pointer()
		await DialogueBox.dialogue_finished
		player.can_move = true
		
	#IF MINIGAME ISNT DONE AND U TALK AGAIN
	elif QuestManager.has_active_quest(quest_id) and CanvasquestStatus.stage in [CanvasquestStatus.Stage.FIND_CANVAS, CanvasquestStatus.Stage.ON_EASEL]:
		DialogueBox.start_dialogue(speaker_name,in_progress_lines,question_line)
		await DialogueBox.dialogue_finished
		player.can_move = true
	
	#IF U DONT HAVE A QUEST
	elif (QuestManager.has_active_quest(quest_id) == false) and CanvasquestStatus.stage != CanvasquestStatus.Stage.DONE:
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
			print("canvasquest status start quest" ,quest_id, quest_title, required_item_id)
			CanvasquestStatus.start_quest()
			
		else:
			push_warning("npc quest_id is empty")
			print("npc quest_id is empty")
	else:
		print("user rejected quest")
