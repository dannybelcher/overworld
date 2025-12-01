extends PlacementLayerBase
class_name PlacementLayerFarming

@export var farming_slot: PackedScene
@export var can_farm: bool = true
enum Fertilizer {
	NONE,
	BASIC,
	PREMIUM
}
var farm_slots := {}

func get_allowed_item_type(item: Item) -> bool:
	match item.item_type:
		Item.ItemType.FARM_PLACEABLE, Item.ItemType.SEED:
			return true
		_:
			return false

func get_save_file_path() -> String:
	return "res://save_data" + str(GameManager.save_number) + "/farming_data.json"

func _layer_ready() -> void:
	GameManager.day_changed.connect(_on_day_changed)
	GameManager.weather_changed.connect(_on_weather_changed)

func _update_hover_panel() -> void:
	var item := player.currently_equipped
	if source_id == -1 or not item or not get_allowed_item_type(item):
		hover_panel.visible = false
		return

	var hover_size := _get_hover_size()
	var can_place := _check_placement_valid(hover_size)

	style_box.bg_color = hover_color if can_place else invalid_color
	hover_panel.size = cell_size_pixels * Vector2(hover_size)
	hover_panel.pivot_offset = Vector2.ZERO
	hover_panel.position = map_to_local(cell_pos) - (cell_size_pixels * 0.5)
	hover_panel.rotation = 0
	hover_panel.visible = true
	current_hover_size = hover_size

func _get_hover_size() -> Vector2i:
	var item := player.currently_equipped
	if item and item.placement_size:
		return item.placement_size
	return Vector2i.ONE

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
	
	var result = space_state.intersect_shape(params)
	return result.size() > 0

func _check_placement_valid(hover_size: Vector2i) -> bool:
	if not can_farm or not player.currently_equipped:
		return false
	
	var item := player.currently_equipped

	if item.item_type == Item.ItemType.SEED:
		return _is_valid_seed_placement(item)

	for x in range(hover_size.x):
		for y in range(hover_size.y):
			var pos := cell_pos + Vector2i(x, y)
			if farm_slots.has(pos) or placed_objects.has(pos):
				return false
			if not _is_valid_tile(pos):
				return false
			
			# Check for collisions on this tile
			var world_pos = to_global(map_to_local(pos))
			if _has_collider_at_tile(world_pos):
				return false
				
	return true

func _is_valid_seed_placement(seed_item: SeedItem) -> bool:
	if not farm_slots.has(cell_pos):
		return false
	var slot = farm_slots[cell_pos]
	if not slot.has_method("set_seed") or slot.seed_item != null:
		return false
	if not seed_item.valid_seasons.has(GameManager.season):
		return false
	return true

func place_farm_slot() -> bool:
	if not _check_placement_valid(Vector2i.ONE):
		return false

	var instance = farming_slot.instantiate()
	# Farm slots are 1x1, so position at tile center
	instance.position = map_to_local(cell_pos)
	get_parent().add_child(instance)
	farm_slots[cell_pos] = instance

	if GameManager.weather in [GameManager.Weather.RAIN, GameManager.Weather.STORM]:
		if instance.has_method("water"):
			instance.water()
	return true

func can_plant_at_position() -> bool:
	return farm_slots.has(cell_pos) and _is_valid_seed_placement(player.currently_equipped)

func plant_specific_seed(seed_item: SeedItem) -> bool:
	if not _is_valid_seed_placement(seed_item):
		return false
	var slot = farm_slots[cell_pos]
	slot.set_seed(seed_item)
	return true

func water_seed() -> void:
	if farm_slots.has(cell_pos):
		var slot = farm_slots[cell_pos]
		if slot.has_method("water"):
			slot.water()

func harvest_seed() -> void:
	if farm_slots.has(cell_pos):
		var slot = farm_slots[cell_pos]
		if slot.has_method("harvest"):
			slot.harvest()

func _on_day_changed(new_day: int, new_day_of_week: int, new_week: int):
	var to_remove: Array = []
	for pos in farm_slots.keys():
		if farm_slots[pos].seed_item == null:
			to_remove.append(pos)
	for pos in to_remove:
		if is_instance_valid(farm_slots[pos]):
			farm_slots[pos].queue_free()
		farm_slots.erase(pos)

func _on_weather_changed(weather: int):
	if weather in [GameManager.Weather.RAIN, GameManager.Weather.STORM]:
		for slot in farm_slots.values():
			if slot.has_method("water"):
				slot.water()

func save_data() -> bool:
	var save_dict = {"farm_slots": {}, "placed_objects": {}}

	for pos in farm_slots.keys():
		var slot = farm_slots[pos]
		if is_instance_valid(slot):
			save_dict.farm_slots[var_to_str(pos)] = slot.get_save_data()

	var saved_objs: Array = []
	for pos in placed_objects.keys():
		var obj = placed_objects[pos]
		if is_instance_valid(obj) and not saved_objs.has(obj):
			if obj.item:
				save_dict.placed_objects[var_to_str(pos)] = {"item_path": obj.item.resource_path}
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

	var json_text = file.get_as_text()
	file.close()

	var json = JSON.new()
	if json.parse(json_text) != OK:
		push_error("Failed parsing farming save file")
		return false

	var data = json.data

	for slot in farm_slots.values():
		if is_instance_valid(slot):
			slot.queue_free()
	farm_slots.clear()

	for obj in placed_objects.values():
		if is_instance_valid(obj):
			obj.queue_free()
	placed_objects.clear()

	if data.has("farm_slots"):
		for pos_str in data.farm_slots.keys():
			var pos = str_to_var(pos_str)
			var slot_data = data.farm_slots[pos_str]
			if farming_slot:
				var instance = farming_slot.instantiate()
				instance.position = map_to_local(pos)
				get_parent().add_child(instance)
				instance.load_save_data(slot_data)
				farm_slots[pos] = instance

	if data.has("placed_objects"):
		for pos_str in data.placed_objects.keys():
			var pos = str_to_var(pos_str)
			var obj_data = data.placed_objects[pos_str]
			if not obj_data.has("item_path"):
				continue
			var item = load(obj_data.item_path)
			if not item:
				continue
			var instance = load("res://inventory/item_pickup.tscn").instantiate()
			
			var size: Vector2i = item.placement_size if item.placement_size else Vector2i.ONE
			
			var top_left = map_to_local(pos) - (cell_size_pixels * 0.5)
			var center_offset = (cell_size_pixels * Vector2(size)) * 0.5
			instance.position = top_left + center_offset
			instance.item = item
			get_parent().add_child(instance)
			
			if instance.has_node("CollisionShape2D"):
				var collider_shape = instance.get_node("CollisionShape2D") as CollisionShape2D
				if collider_shape.shape is RectangleShape2D:
					var rect_shape = collider_shape.shape as RectangleShape2D
					rect_shape.extents = cell_size_pixels * Vector2(size) * 0.5
			
			for x in range(size.x):
				for y in range(size.y):
					placed_objects[pos + Vector2i(x,y)] = instance
			instance.tree_exited.connect(func():
				_remove_object_references(instance)
			)
	return true
