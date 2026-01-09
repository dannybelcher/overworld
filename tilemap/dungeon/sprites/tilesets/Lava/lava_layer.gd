extends TileMapLayer
class_name Lava

@export var is_deep: bool = true
@export var is_fishable: bool = true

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

func _ready():
	_make_unique_tileset()
	_update_tileset()

func _process(delta):
	var frames = _get_frames()
	if frames.is_empty(): return

	time_accum += delta
	if time_accum >= frame_time:
		time_accum = 0.0
		frame_index = (frame_index + 1) % frames.size()
		_update_tileset()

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
