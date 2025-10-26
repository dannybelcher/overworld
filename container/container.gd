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
	if not get_tree().get_first_node_in_group("player").holding_pickup and not has_container_items():
		if item:
			Inventory.add_item(item, 1)
			var house_layer = get_tree().get_first_node_in_group("house_layer")
			if house_layer:
				remove_from_layer(house_layer)
				house_layer.selected_item = null
				house_layer.preview.texture = null
			
			ContainerManager.remove_container(self.name)
			
			queue_free()
			return true
	return false

func has_container_items() -> bool:
	if ContainerManager.storage.has(self.name):
		var container_data = ContainerManager.storage[self.name]
		var inv = container_data.get("inventory", {})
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
