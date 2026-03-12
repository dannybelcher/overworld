extends TileMapLayer
class_name Lava
@export var is_deep: bool = true
@export var is_fishable: bool = true
@export var bulb_spawn_chance: float = 0.15
@export var min_tile_check_interval: float = 0.3
@export var max_tile_check_interval: float = 2.0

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
var tiles_with_bulbs: Dictionary = {}
var tile_timers: Dictionary = {}
var eligible_tiles: Array[Vector2i] = []

func _ready():
	_make_unique_tileset()
	_update_tileset()
	_initialize_tile_timers()

func _process(delta):
	var frames = _get_frames()
	if frames.is_empty(): return
	time_accum += delta
	if time_accum >= frame_time:
		time_accum = 0.0
		frame_index = (frame_index + 1) % frames.size()
		_update_tileset()
	
	_update_tile_timers(delta)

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

func _initialize_tile_timers():
	var lava_tiles = get_used_cells()
	
	for tile_coords in lava_tiles:
		var atlas_coords = get_cell_atlas_coords(tile_coords)
		if atlas_coords == Vector2i(1, 1):
			eligible_tiles.append(tile_coords)
			tile_timers[tile_coords] = randf_range(0.0, max_tile_check_interval)

func _update_tile_timers(delta):
	for tile_coords in eligible_tiles:
		if tiles_with_bulbs.has(tile_coords):
			continue
		
		tile_timers[tile_coords] -= delta
		
		if tile_timers[tile_coords] <= 0.0:
			_check_tile_for_spawn(tile_coords)
			tile_timers[tile_coords] = randf_range(min_tile_check_interval, max_tile_check_interval)

func _check_tile_for_spawn(tile_coords: Vector2i):
	if randf() > bulb_spawn_chance:
		return
	
	var world_pos = map_to_local(tile_coords)
	
	var bulb = LAVA_BULB.instantiate()
	bulb.global_position = world_pos
	bulb.type = randi_range(0, 4)
	add_child(bulb)
	
	tiles_with_bulbs[tile_coords] = true
	
	bulb.tree_exiting.connect(_on_bulb_removed.bind(tile_coords))

func _on_bulb_removed(tile_coords: Vector2i):
	tiles_with_bulbs.erase(tile_coords)
