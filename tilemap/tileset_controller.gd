extends Node2D

const GROUND_TILES = [
	"res://tilemap/exterior/sprites//Tileset/seasonal/spring.png",
	"res://tilemap/exterior/sprites//Tileset/seasonal/summer.png",
	"res://tilemap/exterior/sprites//Tileset/seasonal/fall.png",
	"res://tilemap/exterior/sprites//Tileset/seasonal/winter.png"
]

const WATER_TILES = [
	"res://tilemap/exterior/sprites//Tileset/seasonal/Water/spring.png",
	"res://tilemap/exterior/sprites//Tileset/seasonal/Water/summer.png",
	"res://tilemap/exterior/sprites//Tileset/seasonal/Water/fall.png",
	"res://tilemap/exterior/sprites//Tileset/seasonal/Water/ice.png"
]

const DECOR_TILES = [
	"res://tilemap/exterior/sprites//Tileset/seasonal/SpringDecoration.png",
	"res://tilemap/exterior/sprites//Tileset/seasonal/SummerDecoration.png",
	"res://tilemap/exterior/sprites//Tileset/seasonal/FallDecoration.png",
	"res://tilemap/exterior/sprites//Tileset/seasonal/WinterDecoration.png"
]

@export var water_layer: TileMapLayer
@export var seasonal_ground_layer: TileMapLayer
@export var seasonal_decoration_layer: TileMapLayer
@export var props_layer: TileMapLayer
@export var flower_layer: TileMapLayer

func _ready():
	_make_unique_tileset(seasonal_ground_layer)
	_make_unique_tileset(water_layer)
	_make_unique_tileset(seasonal_decoration_layer)
	
	if GameManager:
		GameManager.connect("season_changed", Callable(self, "_on_season_changed"))
	
	update_all_seasons(GameManager.season)

func _on_season_changed(new_season: int):
	update_all_seasons(new_season)
	
func update_all_seasons(season_index: int):
	set_season(seasonal_ground_layer, GROUND_TILES, season_index)
	set_season(water_layer, WATER_TILES, season_index)
	set_season(seasonal_decoration_layer, DECOR_TILES, season_index)

func set_season(tilemap_layer: TileMapLayer, tiles: Array, season_index: int):
	var texture: Texture2D = load(tiles[season_index])
	_update_tileset_sources(tilemap_layer, texture)

func _update_tileset_sources(tilemap_layer: TileMapLayer, texture: Texture2D):
	if tilemap_layer == null or tilemap_layer.tile_set == null:
		return
	
	var ts: TileSet = tilemap_layer.tile_set
	for i in range(ts.get_source_count()):
		var source_id: int = ts.get_source_id(i)
		var source := ts.get_source(source_id)
		if source is TileSetAtlasSource:
			source.texture = texture

func _make_unique_tileset(tilemap_layer: TileMapLayer):
	if tilemap_layer == null or tilemap_layer.tile_set == null:
		return
	
	tilemap_layer.tile_set = tilemap_layer.tile_set.duplicate(true)
