extends CharacterBody2D
@export var speed: float = 100.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

@onready var held_sprite: Sprite2D = $HeldSprite
@export var pickup_scene: PackedScene
@export var drop_distance: float = 30.0

@onready var footstep_player: AudioStreamPlayer2D = $FootstepsPlayer
@export var step_interval: float = 0.30
var _step_timer: float = 0.0

var held_item: String = ""
#var held_item_name: String = ""

#func pick_up_item(item_id: String, item_texture: Texture2D, source_node_name: String = "") -> void:
func pick_up_item(item_id: String, item_texture: Texture2D, source_node_name: String = "") -> void:
	#if held_item_name != "":
	#held_item_name = source_node_name
	#else: held_item_name = held_item
	held_item = item_id
	held_sprite.texture = item_texture
	held_sprite.visible = true
	CanvasquestStatus.on_item_pickup(item_id)

func clear_held_item() -> void:
	print("clear held item run; before held_item", held_item, "/ sprite = ", held_sprite)
	held_item = ""
	#held_item_name = ""
	if held_sprite != null:
		held_sprite.texture = null
		held_sprite.visible = false

var facing: Vector2 = Vector2.DOWN
var can_move: bool = true
#this line runs the godot-specific functions
#to make the player move
func _physics_process(delta: float) -> void:
	#footsteps sfx stuff
	var panner: = AudioServer.get_bus_effect(AudioServer.get_bus_index("SFX"), 0) as AudioEffectPanner
	if can_move and velocity.length() > 1.0:
		_step_timer -= delta
		if _step_timer <= 0.0:
			_step_timer = step_interval
			#footstep player and pitch randomizer so steps sound varied
			if footstep_player != null and footstep_player.stream != null:
				footstep_player.pitch_scale = randf_range(0.9, 1.1)
				footstep_player.play()
				
				

	else:
		_step_timer = 0.0
	
	if not can_move:
		velocity = Vector2.ZERO
		 #update_animation("idle", facing)
		return
	
	process_movement()
	move_and_slide()
	
func process_movement() -> void:
		# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_vector("left","right","up","down")
	velocity = direction * speed
	
	if direction != Vector2.ZERO:
		facing = direction
		update_animation("test", direction)
	else:
		#update_animation("idle", facing)
		pass

func _unhandled_input(event: InputEvent) -> void:
	if not can_move:
		return
	if event.is_action_pressed("drop") and held_item != "":
		get_viewport().set_input_as_handled()
		drop_item()
		
func drop_item() -> void:
	if pickup_scene == null or held_item == "":
		return
	var target_pos := global_position + facing.normalized() * drop_distance
	var spawn_pos := target_pos if not _is_position_blocked(target_pos) else global_position
	
	var item := pickup_scene.instantiate()
	item.item_id = held_item
	item.global_position = spawn_pos
	
	#if held_item_name != "":
		#item.name = held_item_name
		#
	#if item.is_in_group("world_pickups"):
		#item.add_to_group("world_pickups")
	
	get_parent().add_child(item)
	
	if item.has_node("Sprite2D") and held_sprite.texture != null:
		item.get_node("Sprite2D").texture = held_sprite.texture
		
	clear_held_item()

func _is_position_blocked(pos: Vector2) -> bool:
	var space_state := get_world_2d().direct_space_state
	if space_state == null:
		return false
		
	var query := PhysicsPointQueryParameters2D.new()
	query.position = pos
	query.collision_mask = 1
	query.collide_with_areas = true
	query.collide_with_bodies = true
	
	var hits := space_state.intersect_point(query, 4)
	for hit in hits:
		var collider: Object = hit.get("collider")
		if collider != null and collider != self:
			print("Blocked by: ", collider, " | name: ", collider.name if collider is Node else "")
			return true
	
	return false
	
	
func update_animation(prefix: String, dir: Vector2) -> void:
	var next_anim: String
	var next_flip_h: bool = false
	
	#checks if ur moving horizontally or vertically
	if abs(dir.x) > abs(dir.y):
		#if sideways then animation = side
		next_flip_h = dir.x <0.0
		next_anim = prefix + "_side"
	else:
		#if not sisdeways then animation up or down (depends on y coords + or -)
		next_flip_h = false
		if dir.y < 0.0:
			anim.play(prefix + "_up")
		else:
			anim.play(prefix + "_down")
	#updates horizontal movement mirroring
	anim.flip_h = next_flip_h
	#checks if the current is animation is the same as the one thats going to be played
	#doenst play if they match (entire point of the update)
	if anim.animation != next_anim or not anim.is_playing():
		anim.play(next_anim)
