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
	3: []	# WINTER = no frames -> tiles removed
}

var current_season := 0
var frame_index := 0
var frame_time := 0.1
var time_accumulator := 0.0

# Store original tile locations so they can be restored next spring
var saved_cells := []

func _ready():
	_make_unique_tileset()
	_save_waterfall_cells()

	GameManager.season_changed.connect(on_season_changed)
	current_season = GameManager.season

	_update_season_state()

func on_season_changed(new_season: int):
	current_season = new_season
	frame_index = 0
	_update_season_state()

func _update_season_state():
	if current_season == 3:
		_remove_waterfall_tiles()
	else:
		_restore_waterfall_tiles()
		_update_tileset_texture()

func _process(delta):
	if current_season == 3:
		return  # no animation in winter

	var frames = WATERFALL_FRAMES.get(current_season, [])
	if frames.is_empty():
		return

	time_accumulator += delta
	if time_accumulator >= frame_time:
		time_accumulator = 0.0

		frame_index = (frame_index + 1) % frames.size()
		_update_tileset_texture()

# ------------------------------------------------------------
# Save waterfall tiles (once) so we can hide/unhide them
# ------------------------------------------------------------
func _save_waterfall_cells():
	for cell in get_used_cells():
		saved_cells.append({
			"cell": cell,
			"source": get_cell_source_id(cell),
			"atlas": get_cell_atlas_coords(cell)
		})

# ------------------------------------------------------------
# Winter behavior: Remove the tiles completely
# ------------------------------------------------------------
func _remove_waterfall_tiles():
	for info in saved_cells:
		set_cell(info["cell"], -1)  # remove tile entirely

# ------------------------------------------------------------
# Spring/Summer/Fall: Restore tiles
# ------------------------------------------------------------
func _restore_waterfall_tiles():
	for info in saved_cells:
		set_cell(info["cell"], info["source"], info["atlas"])

# ------------------------------------------------------------
# Swap the tileset texture to the correct animation frame
# ------------------------------------------------------------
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
