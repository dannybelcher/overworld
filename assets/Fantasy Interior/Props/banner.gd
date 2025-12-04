extends ItemPickup
class_name Banner

@export var banners: Array[Node2D]
@export var type: int
@export var hide_sprite_bg: bool = false
@export var primary_color: Color
@export var secondary_color: Color
@export var emblem_color: Color
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var emblem: Sprite2D = $Emblem
var emblems: Array[String] = [
	"",
	"res://assets/Fantasy Interior/Props/banner_emblem_1.png",
	"res://assets/Fantasy Interior/Props/banner_emblem_2.png",
	"res://assets/Fantasy Interior/Props/banner_emblem_3.png",
	"res://assets/Fantasy Interior/Props/banner_emblem_4.png",
	"res://assets/Fantasy Interior/Props/banner_emblem_5.png",
	"res://assets/Fantasy Interior/Props/banner_emblem_6.png",
	"res://assets/Fantasy Interior/Props/banner_emblem_7.png",
	"res://assets/Fantasy Interior/Props/banner_emblem_8.png",
	"res://assets/Fantasy Interior/Props/banner_emblem_9.png",
	"res://assets/Fantasy Interior/Props/banner_emblem_10.png",
	"res://assets/Fantasy Interior/Props/banner_emblem_11.png",
]

var active_banner: Node2D

func _ready() -> void:
	_update_active_banner()
	_apply_colors()
	set_primary_color(Color.CORNSILK)
	set_secondary_color(Color.CORNSILK)
	set_type(0)
	set_emblem(0)

func set_type(new_type: int) -> void:
	type = new_type
	animated_sprite_2d.frame = type
	_update_active_banner()
	_apply_colors()

func set_primary_color(color: Color) -> void:
	primary_color = color
	_apply_colors()

func set_secondary_color(color: Color) -> void:
	secondary_color = color
	_apply_colors()

func set_emblem(i: int):
	emblem.texture = load(emblems[i])

func set_emblem_color(i: Color):
	emblem_color = i
	_apply_colors()

func _update_active_banner() -> void:
	for i in banners.size():
		var banner_node = banners[i]
		banner_node.visible = (i == type)
		if i == type:
			active_banner = banner_node

func _apply_colors() -> void:
	if active_banner:
		active_banner.get_child(0).self_modulate = primary_color
		active_banner.get_child(1).self_modulate = secondary_color
		emblem.self_modulate = emblem_color

func interact() -> void:
	pickup(get_tree().get_first_node_in_group("wall_decor_layer"))
