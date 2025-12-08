extends ItemPickup

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@export var is_on: bool = true

func _ready() -> void:
	animated_sprite_2d.play(str(int(is_on)))

func interact():
	pickup(get_tree().get_first_node_in_group("farming_layer"))
