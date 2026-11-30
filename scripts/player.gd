extends CharacterBody2D
@export var speed: float = 200.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var facing: Vector2 = Vector2.DOWN

#this line runs the godot-specific functions
#to make the player move
func _physics_process(delta: float) -> void:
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
		print("play idle anim")
		
func update_animation(prefix: String, dir: Vector2) -> void:
	if abs(dir.x) > abs(dir.y):
		anim.flip_h = dir.x <0.0
		anim.play(prefix + "_side")
	else:
		anim.flip_h = false
		if dir.y < 0.0:
			anim.play(prefix + "_up")
		else:
			anim.play(prefix + "_down")
