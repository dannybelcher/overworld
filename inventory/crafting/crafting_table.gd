extends Node2D

enum Type { CRAFTING, ALCHEMY, COOKING }

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

@export var type: Type

func _ready() -> void:
	animated_sprite_2d.play(str(type))
	animated_sprite_2d.stop()
	animated_sprite_2d.frame = 0
	
func _process(delta: float) -> void:
	pass

func interact():
	var c_m = get_tree().get_first_node_in_group("crafting_menu")
	c_m.visible = !c_m.visible
	GameManager.set_is_paused(c_m.visible)
	#show recipes available
	#click to make
	#craft using crafting manager
