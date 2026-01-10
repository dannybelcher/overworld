extends TileMapLayer

@export var spawnables: Dictionary[PackedScene, int]
@export var tree_spawn_chance: float = 0.5
@export var min_tree_distance: float = 16
@export var should_reset: bool = true
var spawned_trees: Array[Node] = []
var spawned_tree_positions: Array[Vector2] = []

func _ready() -> void:
	# Wait for GameManager to be ready
	await get_tree().process_frame
	
	# Connect to day change signal
	if GameManager:
		GameManager.day_changed.connect(_on_day_changed)
		# Spawn initial trees
		_spawn_all_trees()
	else:
		push_error("GameManager not found!")

func _spawn_all_trees() -> void:
	# Get all tiles in this layer
	var tree_tiles = get_used_cells()
	
	# Shuffle tiles for random order processing
	tree_tiles.shuffle()
	
	for tile_coords in tree_tiles:
		# Random chance to spawn a tree
		if randf() > tree_spawn_chance:
			continue
		
		# Convert tile coordinates to world position
		var world_pos = map_to_local(tile_coords)
		
		# Check if this position is too close to existing trees
		if _is_too_close_to_existing_trees(world_pos):
			continue
		
		# Pick a random spawnable based on weights
		var spawnable = _pick_weighted_spawnable()
		if not spawnable:
			continue
		
		# Spawn the tree
		var tree = spawnable.instantiate()
		tree.global_position = world_pos
		add_child(tree)
		
		# Track the spawned tree and position
		spawned_trees.append(tree)
		spawned_tree_positions.append(world_pos)

func _pick_weighted_spawnable() -> PackedScene:
	if spawnables.is_empty():
		return null
	
	# Calculate total weight
	var total_weight := 0
	for weight in spawnables.values():
		total_weight += weight
	
	if total_weight <= 0:
		return null
	
	# Pick a random value within total weight
	var random_value := randi() % total_weight
	
	# Find which spawnable this falls into
	var cumulative := 0
	for scene in spawnables.keys():
		cumulative += spawnables[scene]
		if random_value < cumulative:
			return scene
	
	# Fallback (shouldn't reach here)
	return spawnables.keys()[0]

func _is_too_close_to_existing_trees(pos: Vector2) -> bool:
	for tree_pos in spawned_tree_positions:
		if pos.distance_to(tree_pos) < min_tree_distance:
			return true
	return false

func _destroy_all_trees() -> void:
	for tree in spawned_trees:
		if is_instance_valid(tree):
			tree.queue_free()
	
	spawned_trees.clear()
	spawned_tree_positions.clear()

func _on_day_changed(_day: int, _day_of_week: int, _week: int) -> void:
	if should_reset:
		_destroy_all_trees()
		await get_tree().process_frame
		_spawn_all_trees()
