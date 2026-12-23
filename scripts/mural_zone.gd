extends Area2D

@export var mural_texture: Texture2D
@export var viewer_scene: PackedScene #drag muralviewer scene here

@export var mural_id: int = -1
var is_named: bool = false

var saved_name: String = ""

var player_in_range: CharacterBody2D = null
var active_viewer: CanvasLayer = null

func _process(delta: float) -> void:
	#print(saved_name)
	pass

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		player_in_range = body
		print("player in range")

func _on_body_exited(body: Node2D) -> void:
	if body == player_in_range:
		player_in_range = null

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range == null or not player_in_range.can_move or active_viewer != null:
		return
	if event.is_action_pressed("interact") and mural_texture != null:
		print("player pressed interact")
		get_viewport().set_input_as_handled()
		_open_mural()
		
func _open_mural() -> void:
	player_in_range.can_move = false
	active_viewer = viewer_scene.instantiate()
	get_tree().current_scene.add_child(active_viewer)
	active_viewer.show_mural(mural_texture, saved_name)
	active_viewer.mural_named.connect(_on_mural_named)
	active_viewer.closed.connect(_on_viewer_closed)
	
func _on_mural_named(new_name: String) -> void:
	saved_name = new_name
	print("saved mural ---", saved_name)

func _on_viewer_closed() -> void:
	if active_viewer != null:
		active_viewer.queue_free()
		active_viewer = null
	if player_in_range != null:
		player_in_range.can_move = true

func interact(player: Node) -> void:
	player.can_move = false
	player.can_move = true
