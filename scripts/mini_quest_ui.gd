extends CanvasLayer

@onready var box: ColorRect = $ColorRect
@onready var label: Label = $ColorRect/Label

func _ready() -> void:
	QuestManager.quests_updated.connect(_refresh_ui)
	_refresh_ui()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_quests"):
		box.visible = not box.visible

func _refresh_ui() -> void:
	var active:= QuestManager.get_active_quests()
	print("refresh ui. items: ", active)
	if active.is_empty():
		label.text = ""
		return
	
	var lines: Array[String] = []
	for q in active:
		lines.append("* "+str(q.get("title", "")))
	label.text = "\n".join(lines)
