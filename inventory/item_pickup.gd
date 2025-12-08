extends Node2D
class_name ItemPickup

@export var item: Item

func interact():
	pickup(get_tree().get_first_node_in_group("house_layer"))

func pickup(layer: Node) -> bool:
	print(0)
	var player = get_tree().get_first_node_in_group("player")
	if not player.holding_pickup:
		print(item)
		if item:
			Inventory.add_item(item, 1)
		else:
			return false
		if layer:
			remove_from_layer(layer)
		else:
			return false
		queue_free()
		return true
	return false

func remove_from_layer(layer):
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
