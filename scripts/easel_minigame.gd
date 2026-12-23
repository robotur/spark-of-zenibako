extends CanvasLayer

signal minigame_finished(success: bool)

@onready var track: Control = $PanelContainer/MarginContainer/HBoxContainer/track
@onready var green_zone: ColorRect = $PanelContainer/MarginContainer/HBoxContainer/track/green
@onready var player_bar: ColorRect = $PanelContainer/MarginContainer/HBoxContainer/track/bar
@onready var progress_bar: ProgressBar = $PanelContainer/MarginContainer/HBoxContainer/ProgressBar

@export var easel_node: Area2D

@export var gravity: float = 800.0
@export var lift_force: float = 1000.0
@export var fill_speed: float = 10.0
@export var drain_speed: float = 7.5
@export var green_speed: float = 40.0

@onready var anim: AnimationPlayer = $PanelContainer2/ColorRect/AnimationPlayer

var _bar_velocity: float = 0.0
var _green_target_y: float = 0.0
var _green_timer: float = 0.0
var _active: bool = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false

func start() -> void:
	visible = true
	_active = true
	progress_bar.value = 25.0
	_bar_velocity = 0.0
	
	var track_h := track.size.y
	player_bar.position.y = track_h - player_bar.size.y
	green_zone.position.y = (track_h - green_zone.size.y) * 0.5
	_pick_new_green_target()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not _active:
		return
		
	var track_h := track.size.y
	
	_green_timer -= delta
	if _green_timer <= 0.0 or absf(green_zone.position.y - _green_target_y) < 4.0:
		_pick_new_green_target()
	green_zone.position.y = move_toward(green_zone.position.y, _green_target_y, green_speed*delta)
	
	var holding := (
		Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		or Input.is_action_pressed("interact") 
		or Input.is_action_pressed("ui_accept")
		or Input.is_key_pressed(KEY_E)
		or Input.is_key_pressed(KEY_SPACE)
	)
	if holding:
		_bar_velocity -= lift_force * delta
	else:
		_bar_velocity += gravity * delta
		
	player_bar.position.y += _bar_velocity * delta
	
	var max_bar_y := track_h - player_bar.size.y
	if player_bar.position.y >= max_bar_y:
		player_bar.position.y = max_bar_y
		if _bar_velocity > 0.0:
			_bar_velocity *= 0.25
	elif player_bar.position.y <= 0.0:
		player_bar.position.y = 0.0
		if _bar_velocity < 0.0:
			_bar_velocity = 0.0
			
	var bar_top := player_bar.position.y
	var bar_bot := bar_top  + player_bar.size.y
	var green_top := green_zone.position.y
	var green_bot := green_top + green_zone.size.y
	
	var overlap := bar_bot >= green_top and bar_top <= green_bot
	if overlap:
		progress_bar.value += fill_speed*delta
		anim.play("lower"); anim.seek(progress_bar.value, true)
		player_bar.color = Color(0.871, 0.88, 0.276, 1.0)
	else:
		progress_bar.value -= drain_speed *delta
		anim.play("lower"); anim.seek(progress_bar.value, true)
		player_bar.color = Color(1.0, 1.0, 1.0, 1.0)

	if progress_bar.value >= 100:
		_finish(true)
	elif progress_bar.value <= 0:
		_finish(false)
	
func _finish(success: bool) -> void:
	print("_finish called success=", success)
	_active = false
	visible = false
	minigame_finished.emit(success)
	print("canvas minigame done")
	if success == true:
		DialogueBox.play_quest_complete_sfx()
		CanvasquestStatus.on_easel_completed()
		if is_instance_valid(easel_node):
			easel_node.texture_change(true)
		
	
	
func _pick_new_green_target() -> void:
	var max_y := track.size.y - green_zone.size.y
	_green_target_y = randf_range(0.0, maxf(max_y, 1.0))
	_green_timer = randf_range(0.8, 1.8)
	
	
