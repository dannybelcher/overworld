extends ItemPickup
class_name Banner

@export var type: int
@export var primary_color: Color
@export var secondary_color: Color
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@export var banners: Array[Node2D]
@onready var emblem: Sprite2D = $Emblem

var active_banner: Node2D:
	set(value):
		value.get_child(0).self_modulate = primary_color
		value.get_child(1).self_modulate = secondary_color
		emblem.self_modulate = secondary_color

func _ready():
	animated_sprite_2d.frame = type
	
	for i in banners.size():
		banners[i].visible = (i == type)
		if i == type:
			active_banner = banners[i]

func interact():
	pickup(get_tree().get_first_node_in_group("wall_decor_layer"))
