extends Node2D
class_name ItemPickup

@export var item: Item
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

@export var collision_shape: RectangleShape2D
@export var collision_size: Vector2 = Vector2(16, 16)
@export var collision_offset: Vector2 = Vector2.ZERO

func _ready() -> void:
	if item:
		sprite_2d.texture = item.icon_texture

	if collision_shape:
		collision_shape.size = item.collision_size
		collision_shape_2d.shape = item.collision_shape
	else:
		var rect_shape = RectangleShape2D.new()
		rect_shape.size = item.collision_size
		collision_shape_2d.shape = rect_shape

	collision_shape_2d.position = item.collision_offset

func interact() -> bool:
	if not get_tree().get_first_node_in_group("player").holding_pickup:
		if item:
			Inventory.add_item(item, 1)
			var house_layer = get_tree().get_first_node_in_group("house_layer")
			if house_layer:
				remove_from_layer(house_layer)
#
				house_layer.selected_item = null
				house_layer.preview.texture = null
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
