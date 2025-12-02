extends Node2D
class_name ProcessorObject
@export var processor: Processor
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

var stored_output: Dictionary = {}
var processing: bool = false
var ready_time: float = 0.0
var item: Item

const MINUTES_PER_DAY: float = 1440.0

func _ready() -> void:
	if animated_sprite_2d and processor:
		var idle_anim = processor.title.to_lower()
		animated_sprite_2d.play(idle_anim)
		var rect = RectangleShape2D.new()
		rect.extents = processor.size
		collision_shape_2d.shape = rect
		item = processor.placed_item
		
func use() -> bool:
	var player: Player = get_tree().get_first_node_in_group("player")
	if not player:
		return false

	if stored_output.size() > 0 and _time_has_passed(ready_time):
		Inventory.add_item(stored_output["item"], stored_output["quantity"])
		stored_output.clear()
		processing = false
		_update_animation()
		return true

	if processing and not _time_has_passed(ready_time):
		var remaining_minutes := _remaining_minutes(ready_time)
		return false

	var equipped_item = player.currently_equipped
	if equipped_item == null:
		return false

	var recipe := _find_recipe_for_item(equipped_item)
	if recipe:
		if recipe.required_fuel:
			if not Inventory.has_item(recipe.required_fuel, recipe.fuel_quantity):
				return false

		for i in range(recipe.input_quantity):
			Inventory.use_stackable_item()

		if recipe.required_fuel:
			Inventory.remove_item(recipe.required_fuel, recipe.fuel_quantity)

		var minutes_needed: float = recipe.speed * processor.speed_multiplier
		var time_fraction: float = minutes_needed / MINUTES_PER_DAY
		ready_time = GameManager.float_time + time_fraction
		if ready_time > 1.0:
			ready_time -= 1.0

		stored_output = {
			"item": recipe.output_item,
			"quantity": recipe.output_quantity
		}

		processing = true
		_update_animation()
		return true
	return false
	
func interact():
	var player = get_tree().get_first_node_in_group("player")
	if not player.holding_pickup:
		if item:
			Inventory.add_item(item, 1)

		var house_layer = get_tree().get_first_node_in_group("house_layer")
		if house_layer:
			_remove_from_layer(house_layer)

		ContainerManager.remove_container(self.name)

		queue_free()
		return true

	return false
	
func remove_from_layer(layer):
	var tile_size = layer.tile_size if layer.has_method("tile_size") else Vector2(16,16)

	var half_size = Vector2(item.placement_size) * tile_size / 2
	var top_left_global = global_position - half_size
	var local = layer.ground.to_local(top_left_global) / tile_size
	var tile_pos = Vector2i(floor(local.x), floor(local.y))

	BuildingManager.remove_object_record(tile_pos)

	for j in range(item.placement_size.y):
		for i in range(item.placement_size.x):
			var pos = Vector2i(tile_pos.x + i, tile_pos.y + j)
			if pos in BuildingManager.used_tiles:
				BuildingManager.used_tiles.erase(pos)
			layer.ground.erase_cell(pos)
			
func _process(delta: float) -> void:
	if processing and _time_has_passed(ready_time):
		processing = false
		_update_animation()

func _update_animation() -> void:
	if not animated_sprite_2d or not processor:
		return

	var anim_name: String
	if processing:
		anim_name = processor.title.to_lower() + "_processing"
	else:
		anim_name = processor.title.to_lower()

	animated_sprite_2d.play(anim_name)

func _find_recipe_for_item(item: Item) -> ProcessorRecipe:
	for recipe in processor.item_recipes:
		if recipe.input_item == item:
			return recipe
	return null

func _time_has_passed(target_time: float) -> bool:
	var current = GameManager.float_time
	if target_time >= current:
		return current >= target_time
	else:
		return current >= target_time or current < target_time

func _remaining_minutes(target_time: float) -> float:
	var current = GameManager.float_time
	var diff = target_time - current
	if diff < 0:
		diff += 1.0
	return diff * MINUTES_PER_DAY

func _remove_from_layer(layer: Node):
	if not item or not item.placement_size:
		return

	var size = item.placement_size
	var tile_size: Vector2 = layer.cell_size_pixels

	var half_size = Vector2(size) * tile_size / 2
	var top_left_global = global_position - half_size

	var local = layer.map_to_local(Vector2.ZERO)
	local = layer.to_local(top_left_global)
	var tile_pos = layer.local_to_map(local)

	for y in range(size.y):
		for x in range(size.x):
			var p = tile_pos + Vector2i(x, y)

			if layer.placed_objects.has(p):
				layer.placed_objects.erase(p)
