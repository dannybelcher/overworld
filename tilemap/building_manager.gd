extends Node

var used_tiles: Array = []
var placed_objects: Array = []
var SAVE_PATH = ""
var initialized := false

func initialize() -> void:
	if initialized:
		return
	initialized = true
	#SAVE_PATH = "res://save_data" + str(GameManager.save_number) + "/building_layer_data.json"
	#GameManager.save_game.connect(save_tiles)
	#call_deferred("load_tiles")

func register_tiles(item: Item, tile_pos: Vector2):
	for j in range(item.placement_size.y):
		for i in range(item.placement_size.x):
			var tile = Vector2i(tile_pos.x + i, tile_pos.y + j)
			if tile not in used_tiles:
				used_tiles.append(tile)
	
	placed_objects.append({
		"tile_pos": [tile_pos.x, tile_pos.y],
		"item_path": item.resource_path,
		"item_type": int(item.item_type),
		"placement_size": [item.placement_size.x, item.placement_size.y]
	})

func save_tiles():
	var data := {
		"used_tiles": [],
		"placed_objects": placed_objects
	}
	
	for tile in used_tiles:
		data["used_tiles"].append([tile.x, tile.y])
	
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()

func load_tiles():
	if not FileAccess.file_exists(SAVE_PATH):
		return
	
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	
	var content := file.get_as_text()
	file.close()
	
	var result = JSON.parse_string(content)
	if typeof(result) == TYPE_DICTIONARY:
		used_tiles.clear()
		placed_objects.clear()
		if result.has("used_tiles"):
			for arr in result["used_tiles"]:
				used_tiles.append(Vector2i(arr[0], arr[1]))
		
		if result.has("placed_objects"):
			for obj in result["placed_objects"]:
				placed_objects.append(obj)
				recreate_object(obj)

func recreate_object(obj_data: Dictionary):
	var item: Item = load(obj_data["item_path"])
	if not item:
		return
	
	var tile_pos = Vector2(obj_data["tile_pos"][0], obj_data["tile_pos"][1])
	var item_type = obj_data["item_type"]
	
	var building_layer = get_tree().get_first_node_in_group("house_layer")
	if not building_layer:
		return
	
	var ground = building_layer.ground
	if not ground:
		return
	
	for j in range(item.placement_size.y):
		for i in range(item.placement_size.x):
			var pos = Vector2i(tile_pos.x + i, tile_pos.y + j)
			ground.set_cell(pos, 0)
	
	var tile_size = Vector2(16, 16)
	var top_left = ground.to_global(tile_pos * tile_size)
	var total_size = Vector2(item.placement_size) * tile_size
	var world_pos = top_left + (total_size / 2)
	
	if item_type == Item.ItemType.PROCESSOR:
		var proc_instance = preload("res://processor/processor.tscn").instantiate()
		proc_instance.position = world_pos
		proc_instance.item = item
		var path  = "res://processor/processors/" + item.name.to_lower() + "_processor.tres"
		proc_instance.processor = load(path)
		get_tree().current_scene.add_child(proc_instance)
	elif item_type == Item.ItemType.CONTAINER:
		var proc_instance = preload("res://container/container.tscn").instantiate()
		proc_instance.position = world_pos
		proc_instance.item = item
		var path  = "res://container/containers/" + item.name.to_lower().replace(" ", "_") + "_container.tres"
		proc_instance.container = load(path)
		get_tree().current_scene.add_child(proc_instance)
	else:
		var pickup_instance = preload("res://inventory/item_pickup.tscn").instantiate()
		pickup_instance.item = item
		pickup_instance.position = world_pos
		get_tree().current_scene.add_child(pickup_instance)

func remove_object_record(tile_pos: Vector2i):
	for i in range(placed_objects.size() - 1, -1, -1):
		var obj = placed_objects[i]
		if obj["tile_pos"][0] == tile_pos.x and obj["tile_pos"][1] == tile_pos.y:
			placed_objects.remove_at(i)
			return
