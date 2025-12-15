extends Control
@export var inventory: GridContainer
@onready var slot_node : PackedScene = preload("res://inventory/slot.tscn")
var storage: Dictionary = {}
var current_container: ContainerObject = null
var SAVE_PATH = ""
enum MODE {
	ON,
	OFF
}
var mode = MODE.OFF
var active_container: ContainerResource = null

var initialized := false

func initialize() -> void:
	if initialized:
		return
		
	initialized = true
	SAVE_PATH = "res://save_data" + str(GameManager.save_number) + "/container_data.json"
	GameManager.save_game.connect(save_storage)
	inventory.columns = 12
	load_storage()
	
func open_container(container: ContainerObject):
	mode = MODE.ON
	current_container = container
	active_container = container.container
	if current_container == null:
		return
	if current_container.name not in storage:
		storage[current_container.name] = {
			"position": current_container.position,
			"inventory": get_item()
		}
	clear_inventory()
	add_empty_slots(active_container)
	set_slot_item()
	Inventory.grid.show()
	Inventory.equipment.show()
	GameManager.set_is_paused(true)
	
func de_activate():
	mode = MODE.OFF
	if current_container != null:
		set_item()
	clear_inventory()
	current_container = null
	active_container = null
	Inventory.grid.hide()
	Inventory.equipment.hide()
	GameManager.set_is_paused(false)
	
func clear_inventory():
	for slot in inventory.get_children():
		slot.queue_free()
		
func add_empty_slots(container: ContainerResource):
	for i in range(container.size):
		var slot = slot_node.instantiate()
		inventory.add_child(slot)
		
func get_item() -> Dictionary:
	var items = {}
	for i in range(inventory.get_child_count()):
		var slot = inventory.get_child(i) as Slot
		if slot.item != null:
			items[i] = {
				"item": slot.item.resource_path,
				"amount": slot.amount,
				"quality": slot.quality
			}
	return items
	
func set_item():
	if current_container == null:
		return
	storage[current_container.name] = {
		"position": current_container.position,
		"inventory": get_item()
	}
func set_slot_item():
	var items = storage[current_container.name]["inventory"]
	for index in items:
		var slot_index = int(index)
		var item_path = items[index]["item"]
		var loaded_item: Item = load(item_path)
		var slot = inventory.get_child(slot_index)
		slot.item = loaded_item
		slot.amount = items[index]["amount"]
		slot.quality = items[index]["quality"]
		
func remove_container(container_name: String):
	if container_name in storage:
		storage.erase(container_name)
	if current_container != null and current_container.name == container_name:
		de_activate()
		
func save_storage():
	var dir = DirAccess.open("res://")
	if not dir.dir_exists("res://save_data"):
		dir.make_dir("res://save_data")
	var save_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if save_file == null:
		return
	var json_string = JSON.stringify(storage, "\t")
	save_file.store_string(json_string)
	save_file.close()
	
func load_storage():
	if not FileAccess.file_exists(SAVE_PATH):
		storage = {}
		return
	var save_file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if save_file == null:
		storage = {}
		return
	var json_string = save_file.get_as_text()
	save_file.close()
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	if parse_result == OK:
		storage = json.data
	else:
		storage = {}
		
func _input(event):
	if event is InputEventKey and event.is_pressed():
		if event.keycode == KEY_U:
			if mode == MODE.ON:
				if current_container:
					current_container.play_close_animation()
					current_container.is_open = false
				de_activate()
