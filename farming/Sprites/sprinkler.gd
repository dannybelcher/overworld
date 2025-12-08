extends ItemPickup
class_name Sprinkler

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape_2d: CollisionShape2D = $WateringRange/CollisionShape2D

@export var is_on: bool = true
@export var tier: int = 2
func _ready() -> void:
	animated_sprite_2d.play(str(int(is_on)))
	match tier:
		0:
			collision_shape_2d.scale *= 1
		1:
			collision_shape_2d.scale *= 2
		2:
			collision_shape_2d.scale *= 3 

func interact():
	pickup(get_tree().get_first_node_in_group("farming_layer"))
