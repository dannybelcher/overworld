extends Resource
class_name CraftingRecipe

enum Type { CRAFTING, ALCHEMY, COOKING }

@export var type: Type
@export var name: String
@export var description: String
@export var icon: Texture2D
var icon_texture: Texture2D:
	get:
		if use_region and icon:
			var atlas := AtlasTexture.new()
			atlas.atlas = icon
			atlas.region = Rect2(region_pos, region_size)
			atlas.filter_clip = true
			return atlas
		else:
			return icon
@export var use_region: bool = false
@export var region_pos: Vector2i = Vector2i(16, 16)
@export var region_size: Vector2i = Vector2i(16, 16)			
@export var ingredients: Dictionary[Item, int]

@export var results: Dictionary[Item, int]
