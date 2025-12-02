extends TileMapLayer
class_name PlacementLayerHouse

@export var cell_size_pixels: Vector2 = Vector2(16, 16)
@export var hover_color: Color = Color(1, 1, 0, 0.3)
@export var invalid_color: Color = Color(1, 0, 0, 0.3)
@export var border_radius: float = 4.0
@export var max_hover_distance: float = 16.0
@export var current_rotation: float = 0.0

@onready var ground = $Ground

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
	add_to_group("house_layer")

func get_save_file_path() -> String:
	return "res://save_data" + str(GameManager.save_number) + "/house_data.json"

func get_allowed_item_type(item: Item) -> bool:
	match item.item_type:
		Item.ItemType.PROCESSOR, Item.ItemType.CONTAINER, Item.ItemType.HOUSE_PLACEABLE:
			return true
		_:
			return false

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

	# Recreate grid panels if size changed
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
	
	# Update validity color
	for panel in hover_grid_panels:
		if is_instance_valid(panel):
			var style_box = panel.get_theme_stylebox("panel") as StyleBoxFlat
			if style_box:
				style_box.bg_color = hover_color if can_place else invalid_color

	# Position the grid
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
	var space_state = get_world_2d().direct_space_state
	
	var shape = RectangleShape2D.new()
	shape.size = cell_size_pixels * 0.9
	
	var params = PhysicsShapeQueryParameters2D.new()
	params.shape = shape
	params.transform = Transform2D(0, world_pos)
	params.collide_with_bodies = true
	params.collide_with_areas = false
	params.collision_mask = 0xFFFFFFFF
	
	return space_state.intersect_shape(params).size() > 0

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
	
	if BuildingManager:
		for x in range(hover_size.x):
			for y in range(hover_size.y):
				if BuildingManager.used_tiles.has(cell_pos + Vector2i(x, y)):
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
	
	# Assign item data
	if item.item_type == Item.ItemType.PROCESSOR:
		instance.processor = load("res://processor/processors/" + item.name.to_lower() + "_processor.tres")
		instance.item = item
	elif item.item_type == Item.ItemType.CONTAINER:
		instance.container = load("res://container/containers/" + item.name.to_lower().replace(" ", "_") + "_container.tres")
		instance.item = item
	else:
		if instance.has("item"):
			instance.item = item
	
	get_parent().add_child(instance)

	instance.set_meta("item_resource_path", item.resource_path)
	instance.set_meta("placement_size", size)

	if current_rotation != 0.0:
		instance.rotation = current_rotation

	BuildingManager.register_tiles(item, Vector2(cell_pos))
	
	for x in range(size.x):
		for y in range(size.y):
			var p = cell_pos + Vector2i(x, y)
			placed_objects[p] = instance
			if ground:
				ground.set_cell(p, 0)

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
				
				BuildingManager.remove_object_record(top_left_pos)
				
				if ground:
					for x in size.x:
						for y in size.y:
							ground.erase_cell(top_left_pos + Vector2i(x, y))
			
			obj.queue_free()
			return true
	return false

func _remove_object_references(instance: Node) -> void:
	for pos in placed_objects.keys():
		if placed_objects[pos] == instance:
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
				save_dict.placed_objects[var_to_str(pos)] = {
					"item_path": obj.get_meta("item_resource_path")
				}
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
			
			var item = load(obj_data.item_path)
			if not item:
				continue
			
			var instance = item.placeable_scene.instantiate()
			
			var size: Vector2i = item.placement_size if item.placement_size else Vector2i.ONE
			
			var top_left = map_to_local(pos) - (cell_size_pixels * 0.5)
			var center_offset = (cell_size_pixels * Vector2(size)) * 0.5
			instance.position = top_left + center_offset
			
			if item.item_type == Item.ItemType.PROCESSOR:
				instance.processor = load("res://processor/processors/" + item.name.to_lower() + "_processor.tres")
				instance.item = item
			elif item.item_type == Item.ItemType.CONTAINER:
				instance.container = load("res://container/containers/" + item.name.to_lower().replace(" ", "_") + "_container.tres")
				instance.item = item
			else:
				if instance.has("item"):
					instance.item = item
			
			get_parent().add_child(instance)
			
			instance.set_meta("item_resource_path", item.resource_path)
			instance.set_meta("placement_size", size)
			
			BuildingManager.register_tiles(item, Vector2(pos))
			
			for x in range(size.x):
				for y in range(size.y):
					placed_objects[pos + Vector2i(x, y)] = instance
			
			instance.tree_exited.connect(func(): _remove_object_references(instance))

	return true
