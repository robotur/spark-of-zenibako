extends Node

signal quest_started
signal canvas_picked_up
signal easel_mounted
signal quest_completed

enum Stage {
	NOT_STARTED,
	FIND_CANVAS,
	ON_EASEL,
	RETURN,
	DONE
}
var pointer: Control = null

var stage: Stage = Stage.NOT_STARTED
var npc_target: Node2D = null
var easel_target: Node2D = null
var item_target: Node2D = null

func _clear_pointer() -> void:
	if pointer == null or not is_instance_valid(pointer):
		print("pointer null !!!!!!!!!!!!!1!@!")
		return
	var empty: Array[Node2D]  = []
	pointer.set_targets(empty)
	pointer.visible = false

func _sync_pointer() -> void:
	if pointer == null:
		print("pointer null !!!!!!!!!!!!!1")
		return
	
	#------------------------------------------------
	print("SYNC stage=", stage, " typeof=", typeof(stage), " RETURN_ENUM=", Stage.RETURN, " eq=", stage == Stage.RETURN)
	if stage == Stage.NOT_STARTED:
		print("do not set pointer rn")
		_clear_pointer()
	elif stage == Stage.RETURN:
		print("STAGE RETURN FIRED YOOHOOO HEEYYYYYYYYYYYYYYYASJDHAKSJDHASKJDHAKJHSDKJAHDASKJDASHDKJAHDKJSDH")
		if is_instance_valid(npc_target):
			_set_single_pointer_target(npc_target)
		print("stage RETURN") #why is this not firing omg
	elif stage == Stage.FIND_CANVAS:
		if is_instance_valid(item_target):
			_set_single_pointer_target(item_target)
		print("stage FIND_CANVAS")
	elif stage == Stage.ON_EASEL:
		if is_instance_valid(easel_target):
			_set_single_pointer_target(easel_target)
		print("stage ON_EASEL")
	elif stage == Stage.DONE:
		_clear_pointer()
		print("stage DONE")

func setup(p_pointer: Control, p_npc: Node2D, p_easel: Node2D, p_item: Node2D) -> void:
	pointer = p_pointer
	npc_target = p_npc
	easel_target = p_easel
	item_target = p_item
	_sync_pointer()
	
func start_quest() -> void:
	if stage != Stage.NOT_STARTED:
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
	print("on_easel_completed! stage=", stage, " stack=", get_stack())
	if stage == Stage.ON_EASEL:
		stage = Stage.RETURN
		easel_mounted.emit()
		_sync_pointer()
		
func turn_in_quest() -> void:
	if stage == Stage.RETURN:
		stage = Stage.DONE
		quest_completed.emit()
		_sync_pointer()
	
func _set_single_pointer_target(node: Node2D) -> void:
	print("SET_TARGET stage=", stage, " node=", node, " npc=", npc_target, " pointer=", pointer)
	if node != null and is_instance_valid(node):
		var list: Array[Node2D] = [node]
		pointer.set_targets(list)
		pointer.visible = true


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#match stage:
		#Stage.NOT_STARTED:
			#print("stage NOT STARTED")
		#Stage.RETURN:
			#print("stage RETURN")
		#Stage.FIND_CANVAS:
			#print("stage FIND_CANVAS")
		#Stage.ON_EASEL:
			#print("stage ON_EASEL")
		#Stage.DONE:
			#print("stage DONE")
