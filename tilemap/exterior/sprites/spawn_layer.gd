extends TileMapLayer
class_name SpawnLayer

@export var spawnables: Dictionary[PackedScene, int]
@export var spawn_chance: float = 0.5
@export var min_distance: float = 16
@export var should_reset: bool = true
@export var rock_types: Array[Destructible]
@export var tree_types: Array[TreeObject.TreeType]
@export var mushroom_types: Array[Item]
@export var berry_types: Array[Item]
@export var herb_types: Array[Item]

var spawned: Array[Node] = []
var spawned_positions: Array[Vector2] = []

var loaded_from_save: bool = false

func _ready() -> void:
	await get_tree().process_frame

	if not GameManager:
		push_error("GameManager not found!")
		return

	GameManager.day_changed.connect(_on_day_changed)

	if not loaded_from_save:
		_spawn_all()

func _spawn_all() -> void:
	var tiles = get_used_cells()
	tiles.shuffle()

	for tile_coords in tiles:
		if randf() > spawn_chance:
			continue

		var world_pos = map_to_local(tile_coords)

		if _is_too_close_to_existing_(world_pos):
			continue

		var scene := _pick_weighted_spawnable()
		if not scene:
			continue

		_spawn_instance(scene, world_pos)

func _spawn_instance(scene: PackedScene, world_pos: Vector2) -> void:
	var instance = scene.instantiate()

	if instance is DestructibleObject and not (instance is TreeObject):
		instance.object_type = rock_types.pick_random()

	elif instance is TreeObject:
		instance.tree_type = tree_types.pick_random()
		
	elif instance is Pickup:
		var pickups: Array[Item] = []

		if berry_types:
			pickups.append_array(berry_types)
		if mushroom_types:
			pickups.append_array(mushroom_types)
		if herb_types:
			pickups.append_array(herb_types)

		if pickups.is_empty():
			return

		instance.item = pickups.pick_random()
		
	instance.global_position = world_pos
	add_child(instance)

	spawned.append(instance)
	spawned_positions.append(world_pos)

	instance.tree_exited.connect(func():
		_remove_spawn_reference(instance)
	)

func _remove_spawn_reference(instance: Node) -> void:
	var idx := spawned.find(instance)
	if idx != -1:
		spawned.remove_at(idx)
		spawned_positions.remove_at(idx)

func _pick_weighted_spawnable() -> PackedScene:
	if spawnables.is_empty():
		return null
	var total_weight := 0
	for weight in spawnables.values():
		total_weight += weight

	var roll := randi() % total_weight
	var cumulative := 0

	for scene in spawnables.keys():
		cumulative += spawnables[scene]
		if roll < cumulative:
			return scene

	return null

func _is_too_close_to_existing_(pos: Vector2) -> bool:
	for p in spawned_positions:
		if p.distance_to(pos) < min_distance:
			return true
	return false

func _destroy_all_() -> void:
	for obj in spawned:
		if is_instance_valid(obj):
			obj.queue_free()

	spawned.clear()
	spawned_positions.clear()

func _on_day_changed(_day: int, _dow: int, _week: int) -> void:
	if should_reset:
		_destroy_all_()
		await get_tree().process_frame
		_spawn_all()

func get_save_data() -> Array:
	var data: Array = []

	for i in range(spawned.size()):
		var obj := spawned[i]
		if not is_instance_valid(obj):
			continue

		if obj.scene_file_path == "":
			continue

		data.append({
			"scene": obj.scene_file_path,
			"pos": {
				"x": spawned_positions[i].x,
				"y": spawned_positions[i].y
			}
		})

	return data

func load_save_data(data: Array) -> void:
	loaded_from_save = true
	_destroy_all_()

	for entry in data:
		if not entry.has("scene") or not entry.has("pos"):
			continue

		var scene: PackedScene = load(entry.scene)
		if not scene:
			continue

		var pos_dict = entry.pos
		if not pos_dict.has("x") or not pos_dict.has("y"):
			continue

		var pos := Vector2(pos_dict.x, pos_dict.y)
		_spawn_instance(scene, pos)
