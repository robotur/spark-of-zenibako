extends Area2D

@export var easel_minigame: CanvasLayer
@export var player: CharacterBody2D
@export var required_item_id: String = "canvas"
@export var quest_id: String = "canvas_quest"

var player_in_range: CharacterBody2D = null
var _completed: bool = false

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
	if not player_in_range or _completed:
		return
	if easel_minigame == null or easel_minigame.visible:
		return
	if event.is_action_pressed("interact"):
		#check if player is holding the canvas
		if required_item_id != "" and "held_item_id" in player and player.held_item_id != required_item_id:
			print("needed item: ", required_item_id)
			return
			
		get_viewport().set_input_as_handled()
		player.set_physics_process(false)
		easel_minigame.minigame_finished.connect(_on_minigame_finished, CONNECT_ONE_SHOT)
		easel_minigame.start()
		
func _on_minigame_finished(success: bool) -> void:
	var active_player: CharacterBody2D = player_in_range if player_in_range != null else player
	if active_player != null:
		active_player.set_physics_process(true)
		
	if success:
		_completed = true
		print("canvas placed, talk to npc")
		if active_player != null:
			active_player.clear_held_item()
		CanvasquestStatus.on_easel_completed()
	player.set_physics_process(true)
	if success:
		_completed = true
		print("canvas placed successfully")
		CanvasquestStatus.on_easel_completed()
		if player_in_range != null:
			player_in_range.clear_held_item()
			print("supposed to clear item rn")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
