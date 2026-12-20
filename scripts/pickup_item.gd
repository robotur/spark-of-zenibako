extends Area2D

@export var item_id: String = "canvas"

signal picked_up(item_id: String)

@onready var BrushquestStatus = $"../BrushQuestStatus"

@export var quest_status: Node

@export var already_holding_lines : Array[String] = [
	"My hands are already full."
]

@onready var sprite: Sprite2D = $Sprite2D

var player_in_range: CharacterBody2D = null

# Called when the node enters the scene tree for the first time.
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
		if item_id == "canvas" and CanvasquestStatus.stage != CanvasquestStatus.Stage.FIND_CANVAS:
			print("cant pick up canvas item rn")
			pass
		else:
			if player_in_range.held_item != "":
				return
				
			get_viewport().set_input_as_handled()
			player_in_range.pick_up_item(item_id, sprite.texture)
			picked_up.emit(item_id)
			print("item picked up !")
			print("stage: ",CanvasquestStatus.stage)
			queue_free()
			


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
