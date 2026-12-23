extends CanvasLayer

signal mural_named(new_name: String)

signal closed

@onready var line_edit: LineEdit = $LineEdit
@onready var ok_button: Button = $Button
@onready var name_label: Label = $Name

@onready var art_display: Sprite2D = $PanelContainer/ArtDisplay
@onready var close_button: Button = $CloseButton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	close_button.pressed.connect(_close)
	
func show_mural(tex: Texture2D, existing_name: String = "") -> void:
	art_display.texture = tex
	visible = true
	
	if existing_name != "":
		name_label.text = existing_name
		name_label.visible = true
		line_edit.visible = false
		ok_button.visible = false
	else:
		name_label.visible = false
		line_edit.visible = true
		ok_button.visible = true
		line_edit.text = ""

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


func _on_button_pressed() -> void:
	var typed:= line_edit.text.strip_edges()
	if typed == "":
		return
	name_label.text = typed
	name_label.visible = true
	line_edit.visible = false
	ok_button.visible = false
	mural_named.emit(typed)
