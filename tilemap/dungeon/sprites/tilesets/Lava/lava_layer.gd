extends TileMapLayer
class_name Lava
@export var is_deep: bool = true
@export var is_fishable: bool = true
@export var bulb_spawn_chance: float = 0.15  # 15% chance per tile
@export var min_bulb_distance: float = 32.0  # Minimum distance between bulbs
@export var min_spawn_interval: float = 0.3  # Minimum time between individual bulb spawns
@export var max_spawn_interval: float = 1.5  # Maximum time between individual bulb spawns
@export var max_concurrent_bulbs: int = 5  # Maximum number of bulbs that can exist at once

const LAVA_BULB = preload("uid://dmqv7474lk6o0")
const SHALLOW_FRAMES = {
	0: [
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Shallow/Lava - shallow 1.png"),
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Shallow/Lava - shallow 2.png"),
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Shallow/Lava - shallow 3.png"),
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Shallow/Lava - shallow 4.png"),
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Shallow/Lava - shallow 5.png"),
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Shallow/Lava - shallow 6.png"),
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Shallow/Lava - shallow 7.png"),
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Shallow/Lava - shallow 8.png"),
	],
}
const DEEP_FRAMES = {
	0: [
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Deep/Lava - deep 1.png"),
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Deep/Lava - deep 2.png"),
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Deep/Lava - deep 3.png"),
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Deep/Lava - deep 4.png"),
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Deep/Lava - deep 5.png"),
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Deep/Lava - deep 6.png"),
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Deep/Lava - deep 7.png"),
		preload("res://tilemap/dungeon/sprites/tilesets/Lava/Deep/Lava - deep 8.png"),
	],
}
var frame_index := 0
var frame_time := 0.1
var time_accum := 0.0
var spawned_bulbs: Array[Vector2] = []
var active_bulb_count := 0
var spawn_timer := 0.0
var next_spawn_time := 0.0

func _ready():
	_make_unique_tileset()
	_update_tileset()
	_set_next_spawn_time()
	_spawn_single_bulb()  # Spawn first bulb immediately

func _process(delta):
	var frames = _get_frames()
	if frames.is_empty(): return
	time_accum += delta
	if time_accum >= frame_time:
		time_accum = 0.0
		frame_index = (frame_index + 1) % frames.size()
		_update_tileset()
	
	# Random interval bulb spawning (like boiling water)
	spawn_timer += delta
	if spawn_timer >= next_spawn_time:
		spawn_timer = 0.0
		# Only spawn if we haven't reached the max concurrent bulbs
		if active_bulb_count < max_concurrent_bulbs:
			_spawn_single_bulb()
		_set_next_spawn_time()

func _get_frames():
	return (DEEP_FRAMES if is_deep else SHALLOW_FRAMES)[0]

func _update_tileset():
	var frames = _get_frames()
	if frames.is_empty(): return
	_apply_to_sources(frames[frame_index])

func _apply_to_sources(tex):
	for i in range(tile_set.get_source_count()):
		var src_id = tile_set.get_source_id(i)
		var source = tile_set.get_source(src_id)
		if source is TileSetAtlasSource:
			source.texture = tex

func _make_unique_tileset():
	tile_set = tile_set.duplicate(true)

func _spawn_lava_bulbs():
	var lava_tiles = get_used_cells()
	
	for tile_coords in lava_tiles:
		# Random chance to spawn a bulb
		if randf() > bulb_spawn_chance:
			continue
		
		# Convert tile coordinates to world position
		var world_pos = map_to_local(tile_coords)
		
		# Check if this position is too close to existing bulbs
		if _is_too_close_to_existing_bulbs(world_pos):
			continue
		
		# Spawn the bulb
		var bulb = LAVA_BULB.instantiate()
		bulb.global_position = world_pos
		bulb.type = randi_range(0, 4)  # Random type 0-4
		add_child(bulb)
		
		# Track the bulb position and count
		spawned_bulbs.append(world_pos)
		active_bulb_count += 1
		
		# Remove from tracking when bulb is freed
		bulb.tree_exiting.connect(_on_bulb_removed.bind(world_pos))

func _spawn_single_bulb():
	var lava_tiles = get_used_cells()
	if lava_tiles.is_empty():
		return
	
	# Shuffle and try tiles until we find a valid spawn location
	lava_tiles.shuffle()
	
	for tile_coords in lava_tiles:
		# Only spawn on atlas coords 1,1
		var tile_data = get_cell_tile_data(tile_coords)
		if tile_data:
			var atlas_coords = get_cell_atlas_coords(tile_coords)
			if atlas_coords != Vector2i(1, 1):
				continue
		
		# Convert tile coordinates to world position
		var world_pos = map_to_local(tile_coords)
		
		# Check if this position is too close to existing bulbs
		if _is_too_close_to_existing_bulbs(world_pos):
			continue
		
		# Random chance to actually spawn
		if randf() > bulb_spawn_chance:
			continue
		
		# Spawn the bulb
		var bulb = LAVA_BULB.instantiate()
		bulb.global_position = world_pos
		bulb.type = randi_range(0, 4)  # Random type 0-4
		add_child(bulb)
		
		# Track the bulb position
		spawned_bulbs.append(world_pos)
		
		# Remove from tracking when bulb is freed
		bulb.tree_exiting.connect(_on_bulb_removed.bind(world_pos))
		
		# Successfully spawned one bulb, exit
		return

func _set_next_spawn_time():
	next_spawn_time = randf_range(min_spawn_interval, max_spawn_interval)

func _is_too_close_to_existing_bulbs(pos: Vector2) -> bool:
	for bulb_pos in spawned_bulbs:
		if pos.distance_to(bulb_pos) < min_bulb_distance:
			return true
	return false

func _on_bulb_removed(pos: Vector2):
	spawned_bulbs.erase(pos)
	active_bulb_count -= 1
