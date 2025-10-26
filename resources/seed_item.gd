extends Item
class_name SeedItem

@export var animation: String
@export var yield_item: Item
@export var yield_amount: int = 1
@export var requires_watering: bool = true
@export var valid_seasons: Array[GameManager.Season] = [GameManager.Season.SPRING]
@export var seed_icon: Texture2D = preload("res://farming/Sprites/misc.png")
@export var use_region_seed: bool = true
@export var region_size_seed: Vector2i = Vector2i(16, 16)
@export var harvest_times: int = 1

const SEED_REGION_OPTIONS = [
	Vector2i(32, 0),
	Vector2i(48, 0),
	Vector2i(64, 0),
	Vector2i(80, 0)
]

@export_enum("Seed A", "Seed B", "Seed C", "Seed D") var seed_type: int = 0

var region_pos_seed: Vector2i:
	get:
		return SEED_REGION_OPTIONS[seed_type]

var seed_texture: Texture2D:
	get:
		if use_region_seed and seed_icon:
			var atlas := AtlasTexture.new()
			atlas.atlas = seed_icon
			atlas.region = Rect2(region_pos_seed, region_size_seed)
			atlas.filter_clip = true
			return atlas
		else:
			return seed_icon

func _ready():
	item_type = ItemType.SEED
	print("Selected region: ", region_pos_seed)
