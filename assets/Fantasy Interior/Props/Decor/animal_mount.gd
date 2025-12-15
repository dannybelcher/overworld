extends ItemPickup

@export var type: int
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func _ready():
	animated_sprite_2d.frame = type

func interact():
	pickup(get_tree().get_first_node_in_group("wall_decor_layer"))
