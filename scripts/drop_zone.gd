extends Area2D


signal item_dropped_in_zone(item_id: String, item_node: Area2D)

@export var accepted_items: Array[String] = [] #empty = any item
@export var consume_item: bool = false #true = item disappears after drop


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	area_entered.connect(_on_area_entered)
	
func _on_area_entered(area: Area2D) -> void:
	if not ("item_id" in area):
		return
	
	var dropped_id: String = area.item_id
	if dropped_id == "":
		return
	
	#ignores other items if specific item id is set
	if not accepted_items.is_empty() and not (dropped_id in accepted_items):
		print("Dropped wrong item in zone: ", dropped_id)
		return
	
	print("Item dropped in zone: ", dropped_id)
	item_dropped_in_zone.emit(dropped_id, area)
	_handle_item(dropped_id, area)
	
func _handle_item(dropped_id: String, item_node: Area2D) -> void:
	match dropped_id:
		"canvas":
				print("trigger canvas dialogue")
		"brush":
			print("trigger brush dialogue")
		_:
			print("trigger default dialogue for", dropped_id)
	if consume_item:
		item_node.queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
