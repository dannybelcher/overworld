extends ItemPickup
class_name Banner

@export var type: int
@export var primary_color: Color
@export var secondary_color: Color
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@export var banners: Array[Node2D]

var active_banner: Node2D

func _ready() -> void:
	print("Banner _ready() called")
	_update_active_banner()
	_apply_colors()

func set_type(new_type: int) -> void:
	print("set_type called with: ", new_type)
	type = new_type
	animated_sprite_2d.frame = type
	_update_active_banner()
	_apply_colors()

func set_primary_color(color: Color) -> void:
	print("set_primary_color called with: ", color)
	primary_color = color
	_apply_colors()

func set_secondary_color(color: Color) -> void:
	print("set_secondary_color called with: ", color)
	secondary_color = color
	_apply_colors()

func _update_active_banner() -> void:
	print("_update_active_banner called")
	for i in banners.size():
		var banner_node = banners[i]
		banner_node.visible = (i == type)
		if i == type:
			active_banner = banner_node
			print("Active banner set to index ", i, ": ", active_banner.name)

func _apply_colors() -> void:
	print("_apply_colors called")
	if active_banner:
		print("Applying colors to active_banner: ", active_banner.name)
		print("Primary: ", primary_color, ", Secondary: ", secondary_color)
		active_banner.get_child(0).self_modulate = primary_color
		active_banner.get_child(1).self_modulate = secondary_color
	else:
		print("No active_banner set!")

func interact() -> void:
	pickup(get_tree().get_first_node_in_group("wall_decor_layer"))
