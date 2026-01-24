extends Node2D
class_name Pickup

@export var item: Item
@onready var sprite_2d: Sprite2D = $Sprite2D

func _ready() -> void:
	if item:
		sprite_2d.texture = item.icon_texture

func initialize() -> void:
	if item:
		sprite_2d.texture = item.icon_texture

func interact() -> void:
	pickup()

func pickup() -> bool:
	var player = get_tree().get_first_node_in_group("player")
	if not player or player.holding_pickup:
		return false

	if not item:
		return false

	var foraging_level: int = player.stats.levels[Stats.Skill.FORAGING] 
	var quality: int = roll_quality(foraging_level)

	Inventory.add_item(item, 1, quality)
	player.stats.add_experience(Stats.Skill.FORAGING, 15 + (quality * 2.5))

	queue_free()
	return true


func roll_quality(foraging_level: int) -> int:
	foraging_level = clamp(foraging_level, 1, 10)

	var roll := randf()

	match foraging_level:
		0, 1, 2:
			return 0 if roll < 0.9 else 1

		3, 4:
			if roll < 0.7:
				return 0
			elif roll < 0.95:
				return 1
			else:
				return 2

		5, 6:
			if roll < 0.4:
				return 0
			elif roll < 0.8:
				return 1
			else:
				return 2

		7, 8:
			if roll < 0.2:
				return 1
			elif roll < 0.7:
				return 2
			else:
				return 3

		9, 10:
			if roll < 0.1:
				return 1
			elif roll < 0.5:
				return 2
			else:
				return 3

	return 0
