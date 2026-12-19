extends Control

@export var targets: Array[Node2D] = []
@export var edge_margin: float = 30.0
@export var head_offset: Vector2 = Vector2(0, -20)

@export var quest_id: String = ""

var current_index: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if CanvasquestStatus != null:
		CanvasquestStatus.pointer = self
		CanvasquestStatus._sync_pointer()
		

func set_targets(new_targets: Array[Node2D], reset_index: bool = true) -> void:
	targets = new_targets
	if reset_index:
		current_index = 0
	
func next_target() -> void:
	if targets.is_empty():
		return
	current_index = (current_index+1) % targets.size()
	
func prev_target() -> void:
	if targets.is_empty():
		return
	current_index = (current_index-1 + targets.size()) % targets.size()
	
func _get_active_target() -> Node2D:
	if targets.is_empty():
		return null
	
	var count:= targets.size()
	for i in range(count):
		var idx:= (current_index +i) % count
		var nexts := targets[idx]
		if nexts != null and is_instance_valid(nexts):
			return nexts
	return null
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:

	if quest_id != "" and not QuestManager.has_active_quest(quest_id):
		visible = false
		return
	
	var target := _get_active_target()
	
	if target == null or not is_instance_valid(target):
		visible = false
		return
	
	visible = true
	var viewport_size := get_viewport_rect().size
	var canvas_xform := get_viewport().get_canvas_transform()
	var screen_position: Vector2 = canvas_xform * (target.global_position + head_offset)
	var min_bound := Vector2(edge_margin, edge_margin)
	var max_bound := viewport_size - Vector2(edge_margin, edge_margin)
	var clamped_pos := screen_position.clamp(min_bound, max_bound)
	global_position = clamped_pos - (size*0.5)
	
	#var is_offscreen := (
		#screen_position.x < min_bound.x or screen_position.x > max_bound.x or
		#screen_position.y < min_bound.y or screen_position.y > max_bound.y
	#)
	#
	#if is_offscreen:
		#var center: = viewport_size*0.5
		#var dir:= (screen_position - center).normalized()
		#
		#var clamped := screen_position.clamp(min_bound, max_bound)
		#global_position = clamped - (size*0.5)
		##points the top of the exclamation mark toward the set npc
		#rotation = dir.angle() + PI*0.5 
	#else:
		#global_position = screen_position - (size * 0.5)
		#rotation = 0.0
