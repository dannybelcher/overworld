extends TileMapLayer

@export var spawnables: Dictionary[PackedScene, int]
@export var spawn_chance: float = 0.5
@export var min_distance: float = 16
@export var should_reset: bool = true
@export var rock_types: Array[Destructible]
var spawned: Array[Node] = []
var spawned_positions: Array[Vector2] = []

var count1 = 0
var count2 = 0
func _ready() -> void:
	await get_tree().process_frame
	
	if GameManager:
		GameManager.day_changed.connect(_on_day_changed)
		_spawn_all()
	else:
		push_error("GameManager not found!")

func _spawn_all() -> void:
	var tiles = get_used_cells()
	
	tiles.shuffle()
	
	for tile_coords in tiles:
		if randf() > spawn_chance:
			continue
		
		var world_pos = map_to_local(tile_coords)
		
		if _is_too_close_to_existing_(world_pos):
			continue
		
		var spawnable = _pick_weighted_spawnable()
		if not spawnable:
			continue
		
		var instance = spawnable.instantiate()
		
		if instance is DestructibleObject and not (instance is TreeObject):
			instance.object_type = rock_types.pick_random()
			count1 += 1
		count2 += 1
		instance.global_position = world_pos
		add_child(instance)
		
		spawned.append(instance)
		spawned_positions.append(world_pos)

	print("Rocks: ", count1)
	print("Trees: ", count2)
func _pick_weighted_spawnable() -> PackedScene:
	if spawnables.is_empty():
		return null
	
	var total_weight := 0
	for weight in spawnables.values():
		total_weight += weight
	
	if total_weight <= 0:
		return null
	
	var random_value := randi() % total_weight
	
	var cumulative := 0
	for scene in spawnables.keys():
		cumulative += spawnables[scene]
		if random_value < cumulative:
			return scene
	
	return spawnables.keys()[0]

func _is_too_close_to_existing_(pos: Vector2) -> bool:
	for spawned_pos in spawned_positions:
		if spawned_pos.distance_to(pos) < min_distance:
			return true
	return false

func _destroy_all_() -> void:
	for tree in spawned:
		if is_instance_valid(tree):
			tree.queue_free()
	
	spawned.clear()
	spawned_positions.clear()

func _on_day_changed(_day: int, _day_of_week: int, _week: int) -> void:
	if should_reset:
		_destroy_all_()
		await get_tree().process_frame
		_spawn_all()
