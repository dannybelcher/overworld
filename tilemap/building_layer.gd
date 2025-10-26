extends TileMapLayer

@onready var ground = $Ground
@onready var preview = $Preview

const ITEM_PICKUP = preload("res://inventory/item_pickup.tscn")

var source_id: int = 0
var selected_item: Item
var select_mode: bool = false
var move_mode: bool = false
var placeable: bool = true
var tile_size: Vector2 = Vector2(16, 16)
var preview_pos: Vector2 = Vector2.ZERO
var held_pickup: Node = null
var from_player: bool = false

func _ready():
	add_to_group("house_layer")

func _physics_process(_delta):
	if (select_mode or move_mode) and selected_item:
		update_preview_position()
		check_placeable()
		
		if select_mode and from_player:
			var player = get_tree().get_first_node_in_group("player")
			if player:
				var equipped = player.currently_equipped
				if equipped == null or equipped != selected_item:
					cancel_placement()

func cancel_placement():
	move_mode = false
	select_mode = false
	selected_item = null
	preview.texture = null
	placeable = true
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.holding_pickup = false

func update_preview_position():
	var mouse_pos = get_global_mouse_position()
	var local = ground.to_local(mouse_pos) / tile_size
	local = Vector2(floor(local.x), floor(local.y))
	preview_pos = local - Vector2(0, selected_item.placement_size.y - 1)
	
	var top_left = preview_pos * tile_size
	var total_size = Vector2(selected_item.placement_size) * tile_size
	preview.position = top_left + (total_size / 2)

func check_placeable():
	placeable = true

	for j in range(selected_item.placement_size.y):
		for i in range(selected_item.placement_size.x):
			var tile := Vector2i(preview_pos.x + i, preview_pos.y + j)

			var source_id = get_cell_source_id(tile)
			var has_boundary = source_id != -1

			var is_used := tile in BuildingManager.used_tiles

			if not has_boundary or is_used:
				placeable = false
				break
		if not placeable:
			break

	update_preview_modulate()

func update_preview_modulate():
	preview.modulate = Color(1, 1, 1, 0.4) if placeable else Color(1, 0, 0, 0.4)

func _input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if move_mode and placeable:
				place_tile(preview_pos)
				move_mode = false
				select_mode = false
				if held_pickup:
					held_pickup.queue_free()
					held_pickup = null
					get_tree().get_first_node_in_group("player").holding_pickup = false
			elif select_mode and placeable:
				place_tile(preview_pos)
				select_mode = false
				get_tree().get_first_node_in_group("player").holding_pickup = false
			elif placeable:
				pickup_existing_object()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			erase_tile(preview_pos)

func start_selection(item: Item, player_interact: bool = false):
	select_mode = true
	source_id = 0
	selected_item = item
	from_player = player_interact
	preview.texture = selected_item.icon_texture
	
func pickup_existing_object():
	from_player = false
	if not select_mode:
		var mouse_pos = get_global_mouse_position()
		var space_state = get_world_2d().direct_space_state

		var query := PhysicsPointQueryParameters2D.new()
		query.position = mouse_pos
		query.collide_with_areas = true
		query.collide_with_bodies = true

		var results = space_state.intersect_point(query, 32)

		for hit in results:
			if hit.collider is ItemPickup:
				var pickup = hit.collider
				selected_item = pickup.item
				preview.texture = selected_item.icon_texture
				move_mode = true
				select_mode = false
				held_pickup = pickup
				remove_item_from_building_manager(pickup.position)
				pickup.queue_free()
				held_pickup = null
				break
				
			if hit.collider is ProcessorObject:
				var proc = hit.collider
				
				if not proc.processing and proc.stored_output.size() <= 0:
					selected_item = proc.processor.placed_item
					preview.texture = selected_item.icon_texture
					move_mode = true
					select_mode = false
					held_pickup = proc

					remove_item_from_building_manager(proc.position)
					proc.queue_free()
					held_pickup = null
					break
			if hit.collider is ContainerObject:
				var proc = hit.collider
				
				if not proc.has_container_items():
					selected_item = proc.container.placed_item
					preview.texture = selected_item.icon_texture
					move_mode = true
					select_mode = false
					held_pickup = proc

					remove_item_from_building_manager(proc.position)
					ContainerManager.remove_container(proc.name)
					proc.queue_free()
					held_pickup = null
					break

func remove_item_from_building_manager(world_pos: Vector2):
	var half_size = Vector2(selected_item.placement_size) * tile_size / 2
	var top_left_world = world_pos - half_size
	
	var local = ground.to_local(top_left_world) / tile_size
	var tile_pos = Vector2i(floor(local.x), floor(local.y))
	
	BuildingManager.remove_object_record(tile_pos)
	
	for j in range(selected_item.placement_size.y):
		for i in range(selected_item.placement_size.x):
			var pos = Vector2i(tile_pos.x + i, tile_pos.y + j)
			if pos in BuildingManager.used_tiles:
				BuildingManager.used_tiles.erase(pos)
			ground.erase_cell(pos)

func place_tile(tile_pos: Vector2):
	if selected_item:
		BuildingManager.register_tiles(selected_item, tile_pos)
		
		for j in range(selected_item.placement_size.y):
			for i in range(selected_item.placement_size.x):
				var pos = Vector2i(tile_pos.x + i, tile_pos.y + j)
				ground.set_cell(pos, source_id)
				
				if i == 0 and j == 0:
					if selected_item.item_type == Item.ItemType.PROCESSOR:
						var proc_instance = preload("res://processor/processor.tscn").instantiate()
						proc_instance.position = ground.to_global(tile_pos * tile_size + (Vector2(selected_item.placement_size) * tile_size / 2))
						proc_instance.item = selected_item
						var path  = "res://processor/processors/" + selected_item.name.to_lower() + "_processor.tres"
						proc_instance.processor = load(path)
						get_tree().current_scene.add_child(proc_instance)
					elif selected_item.item_type == Item.ItemType.CONTAINER:
						var proc_instance = preload("res://container/container.tscn").instantiate()
						proc_instance.position = ground.to_global(tile_pos * tile_size + (Vector2(selected_item.placement_size) * tile_size / 2))
						proc_instance.item = selected_item
						var path  = "res://container/containers/" + selected_item.name.to_lower().replace(" ", "_") + "_container.tres"
						proc_instance.container = load(path)
						get_tree().current_scene.add_child(proc_instance)
					else:
						var pickup_instance = ITEM_PICKUP.instantiate()
						pickup_instance.item = selected_item
						var top_left = ground.to_global(tile_pos * tile_size)
						var total_size = Vector2(selected_item.placement_size) * tile_size
						pickup_instance.position = top_left + (total_size / 2)
						get_tree().current_scene.add_child(pickup_instance)
						
					var player = get_tree().get_first_node_in_group("player")
					if player:
						player.interact_raycast.enabled = false
						var timer = get_tree().create_timer(0.1)
						timer.timeout.connect(Callable(player.interact_raycast, "set_enabled").bind(true))
					
					if from_player:
						Inventory.use_stackable_item()
						
func erase_tile(tile_pos: Vector2):
	if selected_item:
		BuildingManager.remove_object_record(Vector2i(tile_pos.x, tile_pos.y))
		
		for j in range(selected_item.placement_size.y):
			for i in range(selected_item.placement_size.x):
				var pos = Vector2i(tile_pos.x + i, tile_pos.y + j)
				ground.erase_cell(pos)
				if pos in BuildingManager.used_tiles:
					BuildingManager.used_tiles.erase(pos)
