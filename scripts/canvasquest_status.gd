extends Node

signal quest_started
signal canvas_picked_up
signal easel_mounted
signal quest_completed

enum Stage {
	IDLE,
	FIND_CANVAS,
	ON_EASEL,
	RETURN,
	DONE
}

var stage: Stage = Stage.IDLE
var pointer: Control = null
var npc_target: Node2D = null
var easel_target: Node2D = null

func setup(p_pointer: Control, p_npc: Node2D, p_easel: Node2D) -> void:
	pointer = p_pointer
	npc_target = p_npc
	easel_target = p_easel
	_sync_pointer()
	
func start_quest() -> void:
	if stage != Stage.IDLE:
		return
	stage = Stage.FIND_CANVAS
	quest_started.emit()
	_sync_pointer()
	
func on_item_pickup(item_id: String) -> void:
	if item_id == "canvas" and stage == Stage.FIND_CANVAS:
		stage = Stage.ON_EASEL
		canvas_picked_up.emit()
		_sync_pointer()
		
func on_easel_completed() -> void:
	if stage == Stage.ON_EASEL:
		stage = Stage.RETURN
		easel_mounted.emit()
		_sync_pointer()
		
func turn_in_quest() -> void:
	if stage == Stage.RETURN:
		stage = Stage.DONE
		quest_completed.emit()
		_sync_pointer()
	
func _sync_pointer() -> void:
	if pointer == null:
		return
	match stage:
		Stage.IDLE, Stage.FIND_CANVAS, Stage.RETURN:
			if npc_target != null:
				pointer.global_position = npc_target.global_position
				pointer.visible = true
		Stage.ON_EASEL:
			if easel_target != null:
				pointer.global_position = easel_target.global_position
				pointer.visible = true
		Stage.DONE:
			pointer.visible = false
	

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
