extends TileMapLayer
class_name PlacementLayerCarpet

@export var cell_size_pixels: Vector2 = Vector2(16, 16)
@export var hover_color: Color = Color(1, 1, 0, 0.3)
@export var invalid_color: Color = Color(1, 0, 0, 0.3)
@export var border_radius: float = 4.0
@export var max_hover_distance: float = 16.0
@export var current_rotation: float = 0.0
@export var allowed_items: Array[Item.ItemType]

var hover_panel: Control
var hover_grid_panels: Array[Panel] = []
var player: Player
var placed_objects := {}
var cell_pos: Vector2i
var source_id: int
var current_hover_size: Vector2i = Vector2i(1, 1)
var initialized := false

func initialize() -> void:
	if initialized:
		return
	initialized = true
	
	player = get_tree().get_first_node_in_group("player")
	_setup_hover_panel()
	GameManager.save_game.connect(_on_save_game)
	call_deferred("load_data")
	add_to_group("carpet_layer")

func get_save_file_path() -> String:
	return "res://save_data" + str(GameManager.save_number) + "/carpet_layer_data.json"

func get_allowed_item_type(item: Item) -> bool:
	return allowed_items.has(item.item_type)

func _setup_hover_panel() -> void:
	hover_panel = Control.new()
	hover_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	hover_panel.z_index = 99
	add_child(hover_panel)
	hover_panel.visible = false

func _process(delta: float) -> void:
	if not player:
		return
	
	_update_cell_position()
	_update_hover_panel()

func _update_cell_position() -> void:
	var player_pos: Vector2 = player.global_position
	var facing_dir: Vector2 = player.last_input_vector
	if facing_dir == Vector2.ZERO:
		facing_dir = Vector2.DOWN
	
	var forward_offset: Vector2 = facing_dir.normalized() * cell_size_pixels
	var forward_tile: Vector2i = local_to_map(to_local(player_pos + forward_offset))

	var mouse_pos: Vector2 = get_global_mouse_position()
	var mouse_tile: Vector2i = local_to_map(to_local(mouse_pos))

	var dist_in_tiles = player_pos.distance_to(map_to_local(mouse_tile)) / cell_size_pixels.x
	cell_pos = mouse_tile if dist_in_tiles <= max_hover_distance else forward_tile
	
	source_id = get_cell_source_id(cell_pos)

func _update_hover_panel() -> void:
	var item := player.currently_equipped

	if source_id == -1 or not item or not get_allowed_item_type(item):
		hover_panel.visible = false
		return

	var hover_size := _get_hover_size()
	var can_place := _check_placement_valid(hover_size)

	if current_hover_size != hover_size or hover_grid_panels.size() == 0:
		for panel in hover_grid_panels:
			if is_instance_valid(panel):
				panel.queue_free()
		hover_grid_panels.clear()
		
		for x in range(hover_size.x):
			for y in range(hover_size.y):
				var grid_panel = Panel.new()
				grid_panel.mouse_filter = Control.MOUSE_FILTER_PASS
				
				var style_box = StyleBoxFlat.new()
				style_box.bg_color = hover_color if can_place else invalid_color
				style_box.border_width_left = 1
				style_box.border_width_right = 1
				style_box.border_width_top = 1
				style_box.border_width_bottom = 1
				style_box.border_color = Color(0, 0, 0, 0.5)
				style_box.corner_radius_top_left = border_radius
				style_box.corner_radius_top_right = border_radius
				style_box.corner_radius_bottom_left = border_radius
				style_box.corner_radius_bottom_right = border_radius
				
				grid_panel.add_theme_stylebox_override("panel", style_box)
				grid_panel.size = cell_size_pixels
				hover_panel.add_child(grid_panel)
				hover_grid_panels.append(grid_panel)
		
		current_hover_size = hover_size
	
	for panel in hover_grid_panels:
		if is_instance_valid(panel):
			var style_box = panel.get_theme_stylebox("panel") as StyleBoxFlat
			if style_box:
				style_box.bg_color = hover_color if can_place else invalid_color

	var start_pos = map_to_local(cell_pos) - (cell_size_pixels * 0.5)
	var idx = 0
	for x in range(hover_size.x):
		for y in range(hover_size.y):
			if idx < hover_grid_panels.size():
				var panel = hover_grid_panels[idx]
				panel.position = start_pos + Vector2(x * cell_size_pixels.x, y * cell_size_pixels.y)
				idx += 1

	hover_panel.visible = true

func _get_hover_size() -> Vector2i:
	var item := player.currently_equipped
	return item.placement_size if item and item.placement_size else Vector2i.ONE

func _has_collider_at_tile(world_pos: Vector2) -> bool:
	return false

func _check_placement_valid(hover_size: Vector2i) -> bool:
	if not player or not player.currently_equipped:
		return false
	
	for x in range(hover_size.x):
		for y in range(hover_size.y):
			var pos := cell_pos + Vector2i(x, y)

			if placed_objects.has(pos):
				return false
			if not _is_valid_tile(pos):
				return false
			
			var world_pos = to_global(map_to_local(pos))
			if _has_collider_at_tile(world_pos):
				return false

	return true

func _is_valid_tile(pos: Vector2i) -> bool:
	return get_cell_source_id(pos) != -1

func place_object(item: Item) -> bool:
	if not get_allowed_item_type(item):
		return false

	var size = item.placement_size if item.placement_size else Vector2i.ONE

	if not _check_placement_valid(size):
		return false

	var instance = item.placeable_scene.instantiate()
	
	var top_left = map_to_local(cell_pos) - (cell_size_pixels * 0.5)
	var center_offset = (cell_size_pixels * Vector2(size)) * 0.5
	instance.position = top_left + center_offset
	instance.item = item
	
	if instance is Carpet:
		instance.primary_color = item.primary_color
		instance.secondary_color = item.secondary_color
		instance.type = item.sub_item_type
		instance.length = item.placement_size.x
		instance.width= item.placement_size.y
	else:
		instance.type = item.sub_item_type
		
	self.add_child(instance)

	var save_path = item.resource_path if item.resource_path != "" else item.template_path
	instance.set_meta("item_resource_path", save_path)
	instance.set_meta("placement_size", size)

	if current_rotation != 0.0:
		instance.rotation = current_rotation

	for x in range(size.x):
		for y in range(size.y):
			var p = cell_pos + Vector2i(x, y)
			placed_objects[p] = instance

	instance.tree_exited.connect(func(): _remove_object_references(instance))

	return true

func remove_object_at_position() -> bool:
	if placed_objects.has(cell_pos):
		var obj = placed_objects[cell_pos]
		if is_instance_valid(obj):
			if obj.has_meta("placement_size"):
				var size = obj.get_meta("placement_size")
				var top_left_pos = cell_pos

				for pos in placed_objects.keys():
					if placed_objects[pos] == obj and pos.x <= top_left_pos.x and pos.y <= top_left_pos.y:
						top_left_pos = pos
			obj.queue_free()
			return true
	return false

func _remove_object_references(instance: Node) -> void:
	var to_remove: Array = []
	for pos in placed_objects.keys():
		if placed_objects[pos] == instance:
			to_remove.append(pos)
	for pos in to_remove:
		placed_objects.erase(pos)

func _on_save_game():
	save_data()

func save_data() -> bool:
	var save_dict = {"placed_objects": {}}

	var saved_objs: Array = []
	for pos in placed_objects.keys():
		var obj = placed_objects[pos]
		if is_instance_valid(obj) and not saved_objs.has(obj):
			if obj.has_meta("item_resource_path"):
				var item_path = obj.get_meta("item_resource_path")
				
				if item_path == "" and obj.item and obj.item.template_path != "":
					item_path = obj.item.template_path
				
				var obj_save_data = {
					"item_path": item_path,
				}
				
				if obj is Carpet:
					obj_save_data["primary_color"] = var_to_str(obj.primary_color)
					obj_save_data["secondary_color"] = var_to_str(obj.secondary_color)
					obj_save_data["type"] = obj.type
					obj_save_data["length"] = obj.length
					obj_save_data["width"] = obj.width
				
				save_dict.placed_objects[var_to_str(pos)] = obj_save_data
			saved_objs.append(obj)

	var file = FileAccess.open(get_save_file_path(), FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_dict))
		file.close()
		return true
	return false

func load_data() -> bool:
	if not FileAccess.file_exists(get_save_file_path()):
		return false

	var file = FileAccess.open(get_save_file_path(), FileAccess.READ)
	if not file:
		return false

	var json = JSON.new()
	if json.parse(file.get_as_text()) != OK:
		push_error("Failed parsing house save file")
		return false

	var data = json.data
	file.close()

	for obj in placed_objects.values():
		if is_instance_valid(obj):
			obj.queue_free()
	placed_objects.clear()

	if data.has("placed_objects"):
		for pos_str in data.placed_objects.keys():
			var pos: Vector2i = str_to_var(pos_str)
			var obj_data = data.placed_objects[pos_str]
			if not obj_data.has("item_path"):
				continue
				
			var template_item: Item = load(obj_data.item_path)
			if not template_item:
				continue
			
			var item: Item
			
			if obj_data.has("primary_color") or obj_data.has("secondary_color") or obj_data.has("type"):
				item = template_item.duplicate(true)
				item.resource_path = template_item.resource_path
				item.template_path = template_item.resource_path
				
				if obj_data.has("type"):
					item.sub_item_type = obj_data.type
				
				if obj_data.has("primary_color"):
					item.primary_color = str_to_var(obj_data.primary_color)
				
				if obj_data.has("secondary_color"):
					item.secondary_color = str_to_var(obj_data.secondary_color)
				
				if obj_data.has("length") and obj_data.has("width"):
					item.placement_size = Vector2i(obj_data.length, obj_data.width)
			else:
				item = template_item
			
			var instance = item.placeable_scene.instantiate()
			instance.item = item
			instance.type = item.sub_item_type
			var size: Vector2i = item.placement_size if item.placement_size else Vector2i.ONE

			var top_left = map_to_local(pos) - (cell_size_pixels * 0.5)
			var center_offset = (cell_size_pixels * Vector2(size)) * 0.5
			instance.position = top_left + center_offset
			self.add_child(instance)
			
			instance.set_meta("item_resource_path", item.resource_path)
			instance.set_meta("placement_size", size)

			for x in range(size.x):
				for y in range(size.y):
					placed_objects[pos + Vector2i(x,y)] = instance
			
			instance.tree_exited.connect(func():
				_remove_object_references(instance)
			)

	return true
