extends ItemPickup
class_name Carpet

const TERRAIN_SET = 0
const TERRAIN_ID = 0

@onready var tile_map_layer_bg: TileMapLayer = $TileMapLayerBG
@onready var tile_map_layer_trim: TileMapLayer = $TileMapLayerTrim
@onready var tile_map_layer_carpet: TileMapLayer = $TileMapLayerCarpet

@export var type: int = 0
@export var length: int = 0
@export var width: int = 0
@export var primary_color: Color
@export var secondary_color: Color

const CARPET_1_BG = preload("res://assets/Fantasy Interior/Props/Carpet/carpet_1_bg.png")
const CARPET_1 = preload("res://assets/Fantasy Interior/Props/Carpet/carpet_1.png")
const CARPET_1_TRIM = preload("res://assets/Fantasy Interior/Props/Carpet/carpet_1_trim.png")

const CARPET_2_BG = preload("res://assets/Fantasy Interior/Props/Carpet/carpet_2_bg.png")
const CARPET_2 = preload("res://assets/Fantasy Interior/Props/Carpet/carpet_2.png")
const CARPET_2_TRIM = preload("res://assets/Fantasy Interior/Props/Carpet/carpet_2_trim.png")

const CARPET_3_BG = preload("res://assets/Fantasy Interior/Props/Carpet/carpet_3_bg.png")
const CARPET_3 = preload("res://assets/Fantasy Interior/Props/Carpet/carpet_3.png")
const CARPET_3_TRIM = preload("res://assets/Fantasy Interior/Props/Carpet/carpet_3_trim.png")

func _ready():
	make_tilesets_unique()
	
	if item:
		set_type(type)
		set_size_x(item.placement_size.x)
		set_size_y(item.placement_size.y)
		set_primary_color(item.primary_color)
	else:
		update_tileset_textures()
	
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
	
func update_tileset_textures():
	var carpet_textures = get_carpet_textures(type)
	
	var tile_set_bg = tile_map_layer_bg.tile_set
	if tile_set_bg:
		for i in range(tile_set_bg.get_source_count()):
			var src_id = tile_set_bg.get_source_id(i)
			var source = tile_set_bg.get_source(src_id)
			if source is TileSetAtlasSource:
				source.texture = carpet_textures.bg
	
	var tile_set_trim = tile_map_layer_trim.tile_set
	if tile_set_trim:
		for i in range(tile_set_trim.get_source_count()):
			var src_id = tile_set_trim.get_source_id(i)
			var source = tile_set_trim.get_source(src_id)
			if source is TileSetAtlasSource:
				source.texture = carpet_textures.trim
	
	var tile_set_carpet = tile_map_layer_carpet.tile_set
	if tile_set_carpet:
		for i in range(tile_set_carpet.get_source_count()):
			var src_id = tile_set_carpet.get_source_id(i)
			var source = tile_set_carpet.get_source(src_id)
			if source is TileSetAtlasSource:
				source.texture = carpet_textures.carpet

func get_carpet_textures(carpet_type: int) -> Dictionary:
	match carpet_type:
		0:
			return {
				"bg": CARPET_1_BG,
				"trim": CARPET_1_TRIM,
				"carpet": CARPET_1
			}
		1:
			return {
				"bg": CARPET_2_BG,
				"trim": CARPET_2_TRIM,
				"carpet": CARPET_2
			}
		2:
			return {
				"bg": CARPET_3_BG,
				"trim": CARPET_3_TRIM,
				"carpet": CARPET_3
			}
		_:
			return {
				"bg": CARPET_1_BG,
				"trim": CARPET_1_TRIM,
				"carpet": CARPET_1
			}

func set_type(new_type: int) -> void:
	type = clamp(new_type, 0, 2)
	
	if is_node_ready():
		var current_color = primary_color
		update_tileset_textures()
		set_primary_color(current_color)
		
func set_primary_color(color: Color):
	primary_color = color
	if is_node_ready():
		tile_map_layer_carpet.modulate = color
		tile_map_layer_trim.modulate = color.lightened(0.3)

func set_size_x(x: int):
	length = x
	redraw_carpet()

func set_size_y(y: int):
	width = y
	redraw_carpet()

func redraw_carpet():
	tile_map_layer_bg.clear()
	tile_map_layer_trim.clear()
	tile_map_layer_carpet.clear()

	var size := Vector2i(length + 1, width + 1)
	draw_terrain_rect(size)

	var half_tile := 8
	var offset := -size * half_tile

	tile_map_layer_bg.position = offset
	tile_map_layer_carpet.position = offset
	tile_map_layer_trim.position = offset
	
	if is_node_ready():
		set_primary_color(primary_color)

func interact() -> void:
	pickup(get_tree().get_first_node_in_group("carpet_layer"))
