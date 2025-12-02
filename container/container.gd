extends StaticBody2D
class_name ContainerObject

@export var container: ContainerResource
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var item: Item
var is_open: bool = false

func _ready() -> void:
	if container:
		animated_sprite_2d.play(container.name.to_lower())
		item = container.placed_item

func use():
	if not is_open:
		ContainerManager.active_container = container
		ContainerManager.open_container(self)
		is_open = true
		play_open_animation()

func interact() -> bool:
	var player = get_tree().get_first_node_in_group("player")
	if not player.holding_pickup and not has_container_items():
		
		if item:
			Inventory.add_item(item, 1)

		var house_layer = get_tree().get_first_node_in_group("house_layer")
		if house_layer:
			_remove_from_layer(house_layer)

		ContainerManager.remove_container(self.name)

		queue_free()
		return true

	return false

func has_container_items() -> bool:
	if ContainerManager.storage.has(self.name):
		var cdata = ContainerManager.storage[self.name]
		var inv = cdata.get("inventory", {})
		if inv and inv.size() > 0:
			return true
	
	if ContainerManager.current_container == self:
		var current_inv = ContainerManager.get_item()
		if current_inv.size() > 0:
			return true
	
	return false

func play_open_animation():
	if animated_sprite_2d.sprite_frames.has_animation(container.name.to_lower() + "_open"):
		animated_sprite_2d.play(container.name.to_lower() + "_open")

func play_close_animation():
	if animated_sprite_2d.sprite_frames.has_animation(container.name.to_lower() + "_close"):
		animated_sprite_2d.play(container.name.to_lower() + "_close")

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
