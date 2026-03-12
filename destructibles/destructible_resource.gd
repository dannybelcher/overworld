extends Resource
class_name Destructible
 
@export var title : String
@export var texture : Texture2D
@export var item : Item
@export var health : float = 5
@export var amount : int = 1
@export var type : Item.ItemType
@export var use_region: bool = false
@export_enum("Rock A1", "Rock B1", "Rock C1", "Rock D1", "Rock A2", "Rock B2", "Rock C2", "Rock D2") var rock_type: int = 0

@export var xp: int
@export var skill: Stats.Skill = Stats.Skill.MINING

var icon_texture: Texture2D:
	get:
		if use_region and texture:
			var atlas := AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2(region_pos, region_size)
			atlas.filter_clip = true
			return atlas
		else:
			return texture
			
@export var region_size: Vector2i = Vector2i(16, 16)

var region_pos: Vector2i:
	get:
		return ROCK_REGION_OPTIONS[rock_type]
		
const ROCK_REGION_OPTIONS = [
	Vector2i(0, 0),
	Vector2i(16, 0),
	Vector2i(32, 0),
	Vector2i(48, 0),
	Vector2i(0, 16),
	Vector2i(16, 16),
	Vector2i(32, 16),
	Vector2i(48, 16)
]
