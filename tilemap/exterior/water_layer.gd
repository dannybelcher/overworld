extends TileMapLayer
class_name Water

enum WaterType { LAKE, RIVER, OCEAN }
@export var water_type: WaterType
@export var is_deep: bool = true
@export var is_fishable: bool = true

# ------------------------------------------------------
# SHALLOW WATER
# ------------------------------------------------------

const SHALLOW_FRAMES = {
	0: [ # SPRING
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Shallow/water - spring - shallow1.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Shallow/water - spring - shallow2.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Shallow/water - spring - shallow3.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Shallow/water - spring - shallow4.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Shallow/water - spring - shallow5.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Shallow/water - spring - shallow6.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Shallow/water - spring - shallow7.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Shallow/water - spring - shallow8.png"),
	],
	1: [ # SUMMER
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow1.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow2.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow3.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow4.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow5.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow6.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow7.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow8.png"),
	],
	2: [ # FALL
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Shallow/water - fall - shallow1.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Shallow/water - fall - shallow2.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Shallow/water - fall - shallow3.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Shallow/water - fall - shallow4.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Shallow/water - fall - shallow5.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Shallow/water - fall - shallow6.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Shallow/water - fall - shallow7.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Shallow/water - fall - shallow8.png"),
	],
	3: [ # WINTER = SUMMER
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow1.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow2.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow3.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow4.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow5.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow6.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow7.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Shallow/water - summer - shallow8.png"),
	]
}

# ------------------------------------------------------
# DEEP WATER
# ------------------------------------------------------

const DEEP_FRAMES = {
	0: [ # SPRING
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Deep/water - spring - deep1.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Deep/water - spring - deep2.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Deep/water - spring - deep3.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Deep/water - spring - deep4.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Deep/water - spring - deep5.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Deep/water - spring - deep6.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Deep/water - spring - deep7.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Spring/Deep/water - spring - deep8.png"),
	],
	1: [ # SUMMER
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep1.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep2.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep3.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep4.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep5.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep6.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep7.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep8.png"),
	],
	2: [ # FALL
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Deep/water - fall - deep1.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Deep/water - fall - deep2.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Deep/water - fall - deep3.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Deep/water - fall - deep4.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Deep/water - fall - deep5.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Deep/water - fall - deep6.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Deep/water - fall - deep7.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Fall/Deep/water - fall - deep8.png"),
	],
	3: [ # WINTER = SUMMER
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep1.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep2.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep3.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep4.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep5.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep6.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep7.png"),
		preload("res://assets/Topdown Tileset/Tileset/Water/Summer/Deep/water - summer - deep8.png"),
	],
}

# ------------------------------------------------------
# ANIMATION LOGIC
# ------------------------------------------------------

var current_season := 0
var frame_index := 0
var frame_time := 0.1
var time_accum := 0.0

func _ready():
	_make_unique_tileset()
	GameManager.season_changed.connect(_on_season_changed)

	current_season = GameManager.season
	_update_tileset()

func _process(delta):
	var frames = _get_frames()
	if frames.is_empty(): return

	time_accum += delta
	if time_accum >= frame_time:
		time_accum = 0.0
		frame_index = (frame_index + 1) % frames.size()
		_update_tileset()

func _on_season_changed(s):
	current_season = s
	frame_index = 0
	_update_tileset()

func _get_frames():
	return (DEEP_FRAMES if is_deep else SHALLOW_FRAMES)[current_season]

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

func get_fishing_position() -> Vector2:
	if get_used_cells().is_empty():
		return global_position
	var cell = get_used_cells().pick_random()
	return to_global(map_to_local(cell)) + Vector2(randf_range(-32,32), randf_range(-32,32))
