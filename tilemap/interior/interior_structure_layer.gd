extends TileMapLayer
class_name Beams

enum BeamStyle { BEAM_1, BEAM_2, BEAM_3, BEAM_4, BEAM_5 }

@export var beam_style: BeamStyle = BeamStyle.BEAM_1

const BEAM_TEXTURES := {
	BeamStyle.BEAM_1: preload("uid://b41w600kw7rqe"),
	BeamStyle.BEAM_2: preload("uid://cnmjnox633bpu"),
	BeamStyle.BEAM_3: preload("uid://biimkqoca6kwp"),
	BeamStyle.BEAM_4: preload("uid://cdmrphn2660n5"),
	BeamStyle.BEAM_5: preload("uid://cnei0dp1i6ywi"),
}

func _ready() -> void:
	_make_unique_tileset()
	_apply_beam()

func _apply_beam() -> void:
	var tex: Texture2D = BEAM_TEXTURES.get(beam_style, null)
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

func set_beam_style(new_style: BeamStyle) -> void:
	beam_style = new_style
	_apply_beam()
