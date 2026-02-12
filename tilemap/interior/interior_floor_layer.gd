extends TileMapLayer
class_name Floors

enum FloorStyle {
	FLOOR_1, FLOOR_2, FLOOR_3, FLOOR_4, FLOOR_5,
	FLOOR_6, FLOOR_7, FLOOR_8, FLOOR_9, FLOOR_10,
	FLOOR_11, FLOOR_12,
}

@export var floor_style: FloorStyle = FloorStyle.FLOOR_1

var FLOOR_TEXTURES := {
FloorStyle.FLOOR_1: preload("uid://ckkhpnrxiark5"),
FloorStyle.FLOOR_2: preload("uid://m5jj5eyyais6"),
FloorStyle.FLOOR_3: preload("uid://c135kdelbpla7"),
FloorStyle.FLOOR_4: preload("uid://ewg87axe58lu"),
FloorStyle.FLOOR_5: preload("uid://dki6s6ku7c3lj"),
FloorStyle.FLOOR_6: preload("uid://bk87w3ag2uc1r"),
FloorStyle.FLOOR_7: preload("uid://c0jj714mw55o8"),
FloorStyle.FLOOR_8: preload("uid://du32iumtiy4qq"),
FloorStyle.FLOOR_9: preload("uid://xhkfa1lfu34t"),
FloorStyle.FLOOR_10: preload("uid://capyxlxpesiqp"),
FloorStyle.FLOOR_11: preload("uid://buqjhh8qn3jvj"),
FloorStyle.FLOOR_12: preload("uid://bytdugg00cpio")

}

func _ready() -> void:
	_make_unique_tileset()
	_apply_wall()

func _apply_wall() -> void:
	var tex: Texture2D = FLOOR_TEXTURES.get(floor_style, null)
	if tex == null:
		return
	_apply_to_sources(tex)

func _apply_to_sources(tex: Texture2D) -> void:
	for i in range(tile_set.get_source_count()):
		var src_id := tile_set.get_source_id(i)
		var source := tile_set.get_source(src_id)
		if source is TileSetAtlasSource:
			(source as TileSetAtlasSource).texture = tex

func _make_unique_tileset() -> void:
	tile_set = tile_set.duplicate(true)

func set_flo0r_style(new_style: FloorStyle) -> void:
	floor_style = new_style
	_apply_wall()
