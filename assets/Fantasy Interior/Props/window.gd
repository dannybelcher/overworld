extends Node2D

enum Type { SQUARE, LONG_RECTANGLE, FLOOR_RECTANGLE, DOME, LONG_DOME, FLOOR_SQUARE_LARGE, WIDE_SQUARE, LARGE_SQUARE, FLOOR_SQUARE_LARGE_PANED }
@export var is_on: bool = true
@export var type: Type
@export var item: Item
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func _ready():
	animated_sprite_2d.frame = (type * 2) + int(is_on)

func interact():
	var player = get_tree().get_first_node_in_group("player")
	if not player.holding_pickup:
		if item:
			Inventory.add_item(item, 1)
		else:
			return false
			
		var layer = get_tree().get_first_node_in_group("wall_decor_layer")
		if layer:
			_remove_from_layer(layer)
		else:
			return false
		
		queue_free()

		return true

	return false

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
