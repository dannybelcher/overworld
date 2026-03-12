extends Resource
class_name Song

@export var name: String
@export var description: String
@export var type: Type

@export var resonance_cost: int
@export var duration: float
@export var looping: bool
@export var damage_factor: int
@export var heal_factor: int
@export var radius: int = 80
@export var cooldown: float = 0.5
@export var use_region: bool = false
@export var region_pos: Vector2i = Vector2i(16, 16)
@export var region_size: Vector2i = Vector2i(16, 16)
enum Type { COMBAT, UTILITY, SUMMON }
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
@export var locations: Array[String]
@export var summon_scene: PackedScene
@export var projectile: Projectile
@export var element: GameManager.Element
