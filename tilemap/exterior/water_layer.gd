extends TileMapLayer
class_name Water

enum WaterType { LAKE, RIVER, OCEAN }
@export var water_type: WaterType
@export var is_fishable: bool = true

func get_fishing_position() -> Vector2:
	if get_used_cells().size() == 0:
		return global_position

	var cell = get_used_cells().pick_random()
	var local_pos = map_to_local(cell)
	var world_pos = to_global(local_pos)
	return world_pos + Vector2(randf_range(-32, 32), randf_range(-32, 32))
