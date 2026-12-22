extends Area2D

@export var easel_minigame: CanvasLayer
@export var player: CharacterBody2D
@export var required_item_id: String = "canvas"
@export var quest_id: String = "canvas_quest"

@export var empty_texture: Texture2D
@export var placed_texture: Texture2D

@onready var easel_sprite: Sprite2D = $Sprite2D

func texture_change(is_placed: bool) -> void:
	if is_instance_valid(empty_texture) and is_instance_valid(placed_texture):
		if is_placed == true:
			print("~~~changed easel texture PLACED")
			easel_sprite.texture = placed_texture
		else:
			easel_sprite.texture = empty_texture
			print("changed easel texture EMPTY")
			
	else: print("easel texture change instance was not valid --")

var player_in_range: CharacterBody2D = null
var _completed: bool = false

func _on_easel_mounted() -> void:
	texture_change(true)

func _ready() -> void:
	if CanvasquestStatus.stage == CanvasquestStatus.Stage.RETURN or CanvasquestStatus.stage == CanvasquestStatus.Stage.DONE:
		print("FIRED INSIDE _READY FUNCTION")
		CanvasquestStatus.easel_mounted.connect(_on_easel_mounted)
	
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
		#print("REQUIRED ITEM ID: ",required_item_id, " HOLDING ITEM: ", player.held_item)
		if required_item_id != "" and ("held_item" in player) and player.held_item == required_item_id:
			get_viewport().set_input_as_handled()
			player.set_physics_process(false)
			easel_minigame.minigame_finished.connect(_on_minigame_finished, CONNECT_ONE_SHOT)
			easel_minigame.start()
		else:
			print("needed item: ", required_item_id)
			return

		
func _on_minigame_finished(success: bool) -> void:
	var active_player: CharacterBody2D = player_in_range if player_in_range != null else player
	if active_player != null:
		active_player.set_physics_process(true)
		
	if success:
		_completed = true
		print("canvas placed, talk to npc")
		if active_player != null:
			active_player.clear_held_item()
	player.set_physics_process(true)
	if success:
		_completed = true
		print("canvas placed successfully")
		if player_in_range != null:
			player_in_range.clear_held_item()
			print("supposed to clear item rn")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
