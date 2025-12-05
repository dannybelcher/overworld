extends Node2D
const TERRAIN_SET = 0
const TERRAIN_ID = 0
@export var x: int = 0
@export var y: int = 0
@export var color: Color
@onready var tile_map_layer_bg: TileMapLayer = $TileMapLayerBG
@onready var tile_map_layer_trim: TileMapLayer = $TileMapLayerTrim
@onready var tile_map_layer_carpet: TileMapLayer = $TileMapLayerTrim/TileMapLayerCarpet
const CARPET_2_BG = preload("res://assets/Fantasy Interior/Props/Carpet/carpet_2_bg.png")
const CARPET_2 = preload("res://assets/Fantasy Interior/Props/Carpet/carpet_2.png")
const CARPET_2_TRIM = preload("res://assets/Fantasy Interior/Props/Carpet/carpet_2_trim.png")
func _ready():
	make_tilesets_unique()
	update_tileset_textures()
	draw_terrain_rect(Vector2i(x, y))
func make_tilesets_unique():
	if tile_map_layer_bg.tile_set:
		tile_map_layer_bg.tile_set = tile_map_layer_bg.tile_set.duplicate(true)

	if tile_map_layer_trim.tile_set:
		tile_map_layer_trim.tile_set = tile_map_layer_trim.tile_set.duplicate(true)

	if tile_map_layer_carpet.tile_set:
		tile_map_layer_carpet.tile_set = tile_map_layer_carpet.tile_set.duplicate(true)
func draw_terrain_rect(size: Vector2i, offset := Vector2i.ZERO):
	var positions: Array[Vector2i] = []
	for x in range(size.x):
		for y in range(size.y):
			positions.append(offset + Vector2i(x, y))

	tile_map_layer_bg.set_cells_terrain_connect(
		positions,
		TERRAIN_SET,
		TERRAIN_ID,
		false
	)

	for pos in positions:
		var tile_data_bg = tile_map_layer_bg.get_cell_tile_data(pos)
		if tile_data_bg:
			var atlas_coords = tile_map_layer_bg.get_cell_atlas_coords(pos)
			var source_id = tile_map_layer_bg.get_cell_source_id(pos)
			var alternative_tile = tile_map_layer_bg.get_cell_alternative_tile(pos)

			tile_map_layer_trim.set_cell(pos, source_id, atlas_coords, alternative_tile)
			tile_map_layer_carpet.set_cell(pos, source_id, atlas_coords, alternative_tile)

	tile_map_layer_trim.modulate = color
	tile_map_layer_trim.self_modulate = color
func update_tileset_textures():
	var tile_set_bg = tile_map_layer_bg.tile_set
	if tile_set_bg:
		for i in range(tile_set_bg.get_source_count()):
			var src_id = tile_set_bg.get_source_id(i)
			var source = tile_set_bg.get_source(src_id)
			if source is TileSetAtlasSource:
				source.texture = CARPET_2_BG

	var tile_set_trim = tile_map_layer_trim.tile_set
	if tile_set_trim:
		for i in range(tile_set_trim.get_source_count()):
			var src_id = tile_set_trim.get_source_id(i)
			var source = tile_set_trim.get_source(src_id)
			if source is TileSetAtlasSource:
				source.texture = CARPET_2_TRIM

	var tile_set_carpet = tile_map_layer_carpet.tile_set
	if tile_set_carpet:
		for i in range(tile_set_carpet.get_source_count()):
			var src_id = tile_set_carpet.get_source_id(i)
			var source = tile_set_carpet.get_source(src_id)
			if source is TileSetAtlasSource:
				source.texture = CARPET_2
