extends ItemPickup

enum Type { SQUARE, LONG_RECTANGLE, FLOOR_RECTANGLE, DOME, LONG_DOME, FLOOR_SQUARE_LARGE, WIDE_SQUARE, LARGE_SQUARE, FLOOR_SQUARE_LARGE_PANED }
@export var is_on: bool = true
@export var type: Type
@export var color: Color
@export var intensity: float
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var point_light_2d: PointLight2D = $PointLight2D

func _ready():
	animated_sprite_2d.frame = (type * 2) + int(is_on)
	point_light_2d.color = color
	point_light_2d.energy = intensity
	
func interact():
	pickup(get_tree().get_first_node_in_group("wall_decor_layer"))
