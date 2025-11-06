extends TileMapLayer
class_name PlacementLayerBase

@export var cell_size_pixels: Vector2 = Vector2(16, 16)
@export var hover_color: Color = Color(1, 1, 0, 0.3)
@export var invalid_color: Color = Color(1, 0, 0, 0.3)
@export var border_radius: float = 4.0
@export var max_hover_distance: float = 1.5
@export var current_rotation: float = 0.0

var hover_panel: Panel
var style_box: StyleBoxFlat
var player: Player
var placed_objects := {}
var cell_pos: Vector2i 
var source_id: int
var current_hover_size: Vector2i = Vector2i(1, 1)
var hover_sprite: TextureRect

var initialized := false

func initialize() -> void:
	if initialized:
		return
	initialized = true
	
	player = get_tree().get_first_node_in_group("player")
	_setup_hover_panel()
	GameManager.save_game.connect(_on_save_game)
	call_deferred("load_data")
	_layer_ready()
	
func _layer_ready():
	pass
func get_save_file_path() -> String:
	return ""

func get_allowed_item_type(item: Item) -> bool:
	return item.item_type == Item.ItemType.FARM_PLACEABLE or item.item_type == Item.ItemType.SEED

func _setup_hover_panel() -> void:
	hover_panel = Panel.new()
	hover_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	hover_panel.z_index = 99
	add_child(hover_panel)
	hover_panel.visible = false

	# Transparent colored background
	style_box = StyleBoxFlat.new()
	style_box.bg_color = hover_color
	style_box.corner_radius_top_left = border_radius
	style_box.corner_radius_top_right = border_radius
	style_box.corner_radius_bottom_left = border_radius
	style_box.corner_radius_bottom_right = border_radius
	hover_panel.add_theme_stylebox_override("panel", style_box)

	# Add the preview sprite
	hover_sprite = TextureRect.new()
	hover_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hover_sprite.modulate = Color(1, 1, 1, 0.8)
	hover_panel.add_child(hover_sprite)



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
	
	if dist_in_tiles <= max_hover_distance:
		cell_pos = mouse_tile
	else:
		cell_pos = forward_tile
	
	source_id = get_cell_source_id(cell_pos)

func _update_hover_panel() -> void:
	if source_id == -1 or not player.currently_equipped:
		hover_panel.visible = false
		return

	var hover_size = _get_hover_size()
	var can_place = _check_placement_valid(hover_size)

	style_box.bg_color = hover_color if can_place else invalid_color

	hover_panel.size = cell_size_pixels * Vector2(hover_size)
	hover_panel.pivot_offset = hover_panel.size * 0.5
	hover_panel.position = map_to_local(cell_pos) - hover_panel.pivot_offset
	hover_panel.rotation = current_rotation
	hover_panel.visible = true
	current_hover_size = hover_size

	# In the base class, the sprite is never shown
	if hover_sprite:
		hover_sprite.visible = false

func _get_hover_size() -> Vector2i:
	var hover_size = Vector2i(1, 1)
	if player.currently_equipped and player.currently_equipped.placement_size and get_allowed_item_type(player.currently_equipped):
		hover_size = player.currently_equipped.placement_size
	return hover_size

func _check_placement_valid(hover_size: Vector2i) -> bool:
	if not player.currently_equipped:
		return true
	
	for x in range(hover_size.x):
		for y in range(hover_size.y):
			var check_pos = cell_pos + Vector2i(x, y)
			if placed_objects.has(check_pos):
				return false
			if not _is_valid_tile(check_pos):
				return false
	return true

func _is_valid_tile(pos: Vector2i) -> bool:
	return get_cell_source_id(pos) != null

func place_object(item: Item) -> bool:
	if not get_allowed_item_type(item):
		return false

	var object_size := Vector2i(1, 1)
	if item.placement_size:
		object_size = item.placement_size

	if not _check_placement_valid(object_size):
		return false

	var instance = load("res://inventory/item_pickup.tscn").instantiate()
	instance.position = map_to_local(cell_pos)
	instance.item = item
	get_parent().add_child(instance)

	if instance.has_node("CollisionShape2D"):
		var collider_shape = instance.get_node("CollisionShape2D") as CollisionShape2D
		if collider_shape.shape is RectangleShape2D:
			var rect_shape = collider_shape.shape as RectangleShape2D
			rect_shape.extents = cell_size_pixels * Vector2(object_size) * 0.5

	if current_rotation != 0.0:
		instance.rotation = current_rotation

	for x in range(object_size.x):
		for y in range(object_size.y):
			var occupied_pos = cell_pos + Vector2i(x, y)
			placed_objects[occupied_pos] = instance

	instance.tree_exited.connect(func():
		_remove_object_references(instance)
	)

	return true


func _remove_object_references(instance: Node) -> void:
	var keys_to_remove = []
	for pos in placed_objects.keys():
		if placed_objects[pos] == instance:
			keys_to_remove.append(pos)
	for pos in keys_to_remove:
		placed_objects.erase(pos)

func remove_object_at_position() -> bool:
	if placed_objects.has(cell_pos):
		var obj = placed_objects[cell_pos]
		if is_instance_valid(obj):
			obj.queue_free()
			return true
	return false

func _on_save_game():
	save_data()

func save_data() -> bool:
	var save_data_dict = {
		"placed_objects": {}
	}
	
	var saved_objects = []
	for pos in placed_objects.keys():
		var obj = placed_objects[pos]
		if is_instance_valid(obj) and not saved_objects.has(obj):
			var obj_data = {}
			if obj.item:
				obj_data["item_path"] = obj.item.resource_path
			else:
				continue
			save_data_dict.placed_objects[var_to_str(pos)] = obj_data
			saved_objects.append(obj)
	
	var json_string = JSON.stringify(save_data_dict)
	var file = FileAccess.open(get_save_file_path(), FileAccess.WRITE)
	if file:
		file.store_string(json_string)
		file.close()
		return true
	else:
		push_error("Could not open save file for writing: " + get_save_file_path())
		return false

func load_data() -> bool:
	if not FileAccess.file_exists(get_save_file_path()):
		return false
	
	var file = FileAccess.open(get_save_file_path(), FileAccess.READ)
	if not file:
		push_error("Could not open save file for reading: " + get_save_file_path())
		return false
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	if parse_result != OK:
		push_error("Error parsing save file: " + get_save_file_path())
		return false
	
	var save_data_dict = json.data
	
	for obj in placed_objects.values():
		if is_instance_valid(obj):
			obj.queue_free()
	placed_objects.clear()
	
	if save_data_dict.has("placed_objects"):
		for pos_str in save_data_dict.placed_objects.keys():
			var pos = str_to_var(pos_str)
			var obj_data = save_data_dict.placed_objects[pos_str]
			
			if not obj_data.has("item_path"):
				continue
			var item = load(obj_data.item_path)
			if not item:
				push_error("Failed to load item from path: " + obj_data.item_path)
				continue
						
			var instance = load("res://inventory/item_pickup.tscn").instantiate()
			instance.position = map_to_local(pos)
			instance.item = item
			get_parent().add_child(instance)
			
			var object_size := Vector2i(1, 1)
			if item.placement_size:
				object_size = item.placement_size
			
			for x in range(object_size.x):
				for y in range(object_size.y):
					var occupied_pos = pos + Vector2i(x, y)
					placed_objects[occupied_pos] = instance
			
			instance.tree_exited.connect(func():
				_remove_object_references(instance)
			)

	return true

func _draw() -> void:
	var map_bounds = get_used_rect()
	
	for x in range(map_bounds.position.x, map_bounds.position.x + map_bounds.size.x):
		for y in range(map_bounds.position.y, map_bounds.position.y + map_bounds.size.y):
			var tile_pos = Vector2i(x, y)
			var tile_center = map_to_local(tile_pos)
			var top_left = tile_center - cell_size_pixels * 0.5
			
			draw_string(ThemeDB.fallback_font, tile_center, str(tile_pos), HORIZONTAL_ALIGNMENT_CENTER, -1, 8)
			
			var color: Color = Color(0, 1, 0, 0.3)
			
			if placed_objects.has(tile_pos):
				color = Color(1, 0, 0, 0.5)
			elif not _is_valid_tile(tile_pos):
				color = Color(1, 1, 0, 0.3)
			
			draw_rect(Rect2(top_left, cell_size_pixels), color, false, 2.0) # Draw outline only
			
	# Draw a crosshair at (0,0) to see the origin
	var origin = map_to_local(Vector2i(0, 0))
	draw_line(origin - Vector2(10, 0), origin + Vector2(10, 0), Color.RED, 2.0)
	draw_line(origin - Vector2(0, 10), origin + Vector2(0, 10), Color.RED, 2.0)
