extends Node2D
class_name Pickup

@export var item: Item
@onready var sprite_2d: Sprite2D = $Sprite2D

func _ready() -> void:
	if item:
		sprite_2d.texture = item.icon_texture

func initialize():
	if item:
		sprite_2d.texture = item.icon_texture
		
func interact():
	pickup()

func pickup() -> bool:
	var player = get_tree().get_first_node_in_group("player")
	if not player.holding_pickup:
		if item:
			Inventory.add_item(item, 1)
			player.stats.add_experience(Stats.Skill.FORAGING, 15)
		else:
			return false
		queue_free()
		return true
	return false
