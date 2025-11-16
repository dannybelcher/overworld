extends TileMapLayer

const WATERFALL_FRAMES = {
	0: [
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/spring/waterfall1.png",
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/spring/waterfall2.png",
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/spring/waterfall3.png",
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/spring/waterfall4.png",
	],
	1: [
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/summer/waterfall1.png",
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/summer/waterfall2.png",
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/summer/waterfall3.png",
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/summer/waterfall4.png",
	],
	2: [
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/fall/waterfall1.png",
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/fall/waterfall2.png",
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/fall/waterfall3.png",
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/fall/waterfall4.png",
	],
	3: [
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/spring/waterfall1.png",
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/spring/waterfall2.png",
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/spring/waterfall3.png",
		"res://assets/Topdown Tileset/Tileset/Water/Waterfall/spring/waterfall4.png",
	]
}

var current_season := 0
var frame_index := 0
var frame_time := 0.1
var time_accumulator := 0.0

func _ready():
	_make_unique_tileset()
	GameManager.season_changed.connect(on_season_changed)

	current_season = GameManager.season
	_update_tileset_texture()

func on_season_changed(new_season: int):
	current_season = new_season
	frame_index = 0
	_update_tileset_texture()

func _process(delta):
	var frames = WATERFALL_FRAMES.get(current_season, [])
	if frames.is_empty():
		return

	time_accumulator += delta
	if time_accumulator >= frame_time:
		time_accumulator = 0.0

		frame_index = (frame_index + 1) % frames.size()
		_update_tileset_texture()

func _update_tileset_texture():
	var frames = WATERFALL_FRAMES.get(current_season, [])
	if frames.is_empty():
		return

	var texture : Texture2D = load(frames[frame_index])
	_apply_texture_to_atlas_sources(texture)

func _apply_texture_to_atlas_sources(texture: Texture2D):
	if tile_set == null:
		return

	for i in range(tile_set.get_source_count()):
		var source_id: int = tile_set.get_source_id(i)
		var source := tile_set.get_source(source_id)
		if source is TileSetAtlasSource:
			source.texture = texture

func _make_unique_tileset():
	tile_set = tile_set.duplicate(true)
