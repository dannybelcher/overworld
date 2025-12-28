extends Resource
class_name Item

@export var name: String = ""
@export var description: String = ""
@export var template_path: String = ""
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
			
@export var actions: Array[String] = ["Use", "Drop", "Inspect"]
@export var stackable: bool = true
@export var max_stack_size: int = 64
@export var tier: GameManager.Tier = GameManager.Tier.COMMON
@export var quality: GameManager.Quality = -1
@export var item_type: ItemType = ItemType.MISC
@export var value: int = 1
@export var use_region: bool = false
@export var region_pos: Vector2i = Vector2i(16, 16)
@export var region_size: Vector2i = Vector2i(16, 16)
@export var placement_size: Vector2 = Vector2i(1, 1)
@export var giftable: bool = true
@export var collision_size: Vector2 = Vector2(16, 16)
@export var collision_offset: Vector2 = Vector2.ZERO
@export var placeable_scene: PackedScene = null
@export var sub_item_type: int = 0
@export var primary_color: Color
@export var secondary_color: Color
@export var slotable_ammo: Array[Item] = []
@export var slotable_items: Array[Item] = []

enum ItemType { WEAPON, ARMOR, CONSUMABLE, WATERING_CAN, HOE, SICKLE, MATERIAL, SEED, FISHING_ROD, PICKAXE, AXE, MISC, FARM_PLACEABLE, HOUSE_PLACEABLE, ORE, PROCESSOR, CONTAINER, GLOVES, BOOTS, HAT, RING, INSTRUMENT, GEM, CARPET, WALL_DECOR, BANNER, AMMO }

enum EffectType {
	NONE,
	HEAL,
	DAMAGE,
	RESONANCE,
	BUFF_DAMAGE,
	BUFF_SPEED,
}
@export var effect_type: EffectType = EffectType.NONE
@export var effect_value: int = 0
#@export var effect_duration: float = 0.0
@export var sprite_sheet: Texture2D

func get_rarity_color() -> Color:
	match tier:
		GameManager.Tier.COMMON: return Color.WHITE
		GameManager.Tier.UNCOMMON: return Color.GREEN
		GameManager.Tier.RARE: return Color.BLUE
		GameManager.Tier.EPIC: return Color.PURPLE
		GameManager.Tier.LEGENDARY: return Color.ORANGE
		_: return Color.WHITE

func can_use() -> bool:
	return "Use" in actions

func can_drop() -> bool:
	return "Drop" in actions
