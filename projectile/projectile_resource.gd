extends Resource
class_name Projectile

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
@export var damage: int = 10
@export var element: GameManager.Element
@export var size: Vector2i
@export var speed: int
@export var duration: float = 10.0
@export var knockback: int = 100
@export var color: Color = Color.WHITE
