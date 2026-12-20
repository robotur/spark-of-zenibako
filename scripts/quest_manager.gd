extends Node


signal quests_updated

var quests: Dictionary = {}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	
func start_quest(quest_id: String, title: String, required_item_id: String = "") ->  void:
	if quests.has(quest_id):
		return
	quests[quest_id] = {
		"title": title,
		"item_id": required_item_id,
		"completed": false
	}
	quests_updated.emit()
	
func complete_quest(quest_id: String) -> void:
	if not quests.has(quest_id):
		return
	quests[quest_id]["completed"] = true
	quests_updated.emit()
	DialogueBox.play_quest_complete_sfx()
	
func has_active_quest(quest_id: String) -> bool:
	return quests.has(quest_id) and not quests[quest_id]["completed"]
	
func is_busy()  -> bool:
	return get_active_count() > 0
	
func get_active_count() -> int:
	var count := 0
	for q in quests.values():
		if not q["completed"]:
			count += 1
	return count

func get_active_quests() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for id in quests.keys():
		var q: Dictionary = quests[id]
		if not q["completed"]:
			var entry: Dictionary = q.duplicate()
			entry["id"] = id
			list.append(entry)
			
	return list

func is_quest_completed(quest_id: String) -> bool:
	return quests.has(quest_id) and quests[quest_id]["completed"] == true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
