extends TileMapLayer
class_name Walls

enum WallStyle {
	WALL_1, WALL_2, WALL_3, WALL_4, WALL_5,
	WALL_6, WALL_7, WALL_8, WALL_9, WALL_10,
	WALL_11, WALL_12, WALL_13, WALL_14, WALL_15,
	WALL_16, WALL_17, WALL_18, WALL_19, WALL_20
}

@export var wall_style: WallStyle = WallStyle.WALL_1

const WALL_TEXTURES := {
	WallStyle.WALL_1: preload("uid://3pr35ukj88so"),
	WallStyle.WALL_2: preload("uid://dqtgbaqpurji5"),
	WallStyle.WALL_3: preload("uid://ogn1rfboemqb"),
	WallStyle.WALL_4: preload("uid://da5wk7fg8jmku"),
	WallStyle.WALL_5: preload("uid://cimpqncw2oww3"),
	WallStyle.WALL_6: preload("uid://b32qnbaunnkad"),
	WallStyle.WALL_7: preload("uid://d0xh0tdr4j11s"),
	WallStyle.WALL_8: preload("uid://cv7s7wq148hlh"),
	WallStyle.WALL_9: preload("uid://cuq34c1pk4luf"),
	WallStyle.WALL_10: preload("uid://bsrlibcy28vns"),
	WallStyle.WALL_11: preload("uid://b4oieo6nltjhr"),
	WallStyle.WALL_12: preload("uid://t2b5p8ss55ay"),
	WallStyle.WALL_13: preload("uid://bsignfyx2itxy"),
	WallStyle.WALL_14: preload("uid://bhnbf1iakcdfb"),
	WallStyle.WALL_15: preload("uid://cq7583xdmmd10"),
	WallStyle.WALL_16: preload("uid://b288xuu7bit1k"),
	WallStyle.WALL_17: preload("uid://cw83dqcjvhfih"),
	WallStyle.WALL_18: preload("uid://dw0mgfqqyry3a"),
	WallStyle.WALL_19: preload("uid://j6jxkk4e56ci"),
	WallStyle.WALL_20: preload("uid://c2xagvk6pgx5c"),
}

func _ready() -> void:
	_make_unique_tileset()
	_apply_wall()

func _apply_wall() -> void:
	var tex: Texture2D = WALL_TEXTURES.get(wall_style, null)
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

func set_wall_style(new_style: WallStyle) -> void:
	wall_style = new_style
	_apply_wall()
