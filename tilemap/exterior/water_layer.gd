extends TileMapLayer
class_name Water
enum WaterType { LAKE, RIVER, OCEAN }
@export var water_type: WaterType
@export var is_fishable: bool = true
