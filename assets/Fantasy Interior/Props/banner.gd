extends ItemPickup

enum Type { SQUARE, LONG_RECTANGLE, FLOOR_RECTANGLE, DOME, LONG_DOME, FLOOR_SQUARE_LARGE, WIDE_SQUARE, LARGE_SQUARE, FLOOR_SQUARE_LARGE_PANED }
@export var type: Type
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func _ready():
	animated_sprite_2d.frame = (type)

func interact():
	pickup(get_tree().get_first_node_in_group("wall_decor_layer"))
