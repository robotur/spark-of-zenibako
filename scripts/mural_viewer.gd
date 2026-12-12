extends CanvasLayer

signal closed

@onready var art_display: Sprite2D = $PanelContainer/ArtDisplay
@onready var close_button: Button = $CloseButton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	close_button.pressed.connect(_close)
	
func show_mural(tex: Texture2D) -> void:
	art_display.texture = tex
	visible = true

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
		
func _close() -> void:
	visible = false
	closed.emit()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
