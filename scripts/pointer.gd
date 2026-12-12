extends Control


@export var target: Node2D
@export var edge_margin: float = 30.0
@export var head_offset: Vector2 = Vector2(0, -20)

@export var quest_id: String = ""


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		visible = false
		return
	if quest_id != "" and not QuestManager.has_active_quest(quest_id):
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
