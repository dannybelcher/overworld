extends Resource
class_name Item

# ==================================================
# BASIC INFO
# ==================================================
@export_group("Basic Info")
@export var name: String = ""
@export var description: String = ""
@export var template_path: String = ""
@export var value: int = 1

# ==================================================
# VISUALS
# ==================================================
@export_group("Visuals")
@export var icon: Texture2D
@export var sprite_sheet: Texture2D
@export var primary_color: Color
@export var secondary_color: Color

@export_subgroup("Icon Region")
@export var use_region: bool = false
@export var region_pos: Vector2i = Vector2i(16, 16)
@export var region_size: Vector2i = Vector2i(16, 16)

var icon_texture: Texture2D:
	get:
		return get_icon()

# ==================================================
# INVENTORY
# ==================================================
@export_group("Inventory")
@export var actions: Array[String] = ["Use", "Drop", "Inspect"]
@export var stackable: bool = true
@export var max_stack_size: int = 99
@export var giftable: bool = true
@export var slotable_ammo: Array[Item] = []
@export var slotable_items: Array[Item] = []

# ==================================================
# CLASSIFICATION
# ==================================================
enum ItemType {
	WEAPON,
	ARMOR,
	CONSUMABLE,
	WATERING_CAN,
	HOE,
	SICKLE,
	MATERIAL,
	SEED,
	FISHING_ROD,
	PICKAXE,
	AXE,
	MISC,
	FARM_PLACEABLE,
	HOUSE_PLACEABLE,
	ORE,
	PROCESSOR,
	CONTAINER,
	GLOVES,
	BOOTS,
	HAT,
	RING,
	INSTRUMENT,
	GEM,
	CARPET,
	WALL_DECOR,
	BANNER,
	AMMO
}

@export_group("Classification")
@export var item_type: ItemType = ItemType.MISC
@export var sub_item_type: int = 0
@export var tier: GameManager.Tier = GameManager.Tier.COMMON
@export var element: GameManager.Element = GameManager.Element.NORMAL
@export var quality: GameManager.Quality = -1

# ==================================================
# EFFECTS
# ==================================================
enum EffectType {
	NONE,
	ATTACK, 
	COMBAT,
	CRAFTING,
	DEFENSE,
	FARMING,
	FIRE_DEF,
	FIRE_DMG,
	FISHING,
	FORAGING,
	MAX_HEALTH,#10
	HEALTH,
	ICE_DEF,
	ICE_DMG,
	LIGHTNING_DEF,
	LIGHTNING_DMG,
	MAGIC,
	MAX_RESONANCE,
	RESONANCE_BUILD,
	RESONANCE,
	MINING,#20
	NATURE_DEF,
	NATURE_DMG,
	RELATIONSHIP,
	MAX_SPEED,
	MAX_STAMINA,
	STAMINA,
	WATER_DEF,
	WATER_DMG,
	WOODCUTTING
}

@export_group("Effects")
@export var effect_types: Array[EffectType] = [EffectType.NONE]
@export var effect_amounts: Array[float] = [0.0]
@export var effect_durations: Array[float] = [0.0]

# ==================================================
# WORLD / PLACEMENT
# ==================================================
@export_group("World Placement")
@export var placement_size: Vector2 = Vector2i(1, 1)
@export var placeable_scene: PackedScene

@export_subgroup("Collision")
@export var collision_size: Vector2 = Vector2(16, 16)
@export var collision_offset: Vector2 = Vector2.ZERO

# ==================================================
# HELPERS
# ==================================================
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

func get_icon():
	if use_region and icon:
		var atlas := AtlasTexture.new()
		atlas.atlas = icon
		atlas.region = Rect2(region_pos, region_size)
		atlas.filter_clip = true
		return atlas
	return icon
