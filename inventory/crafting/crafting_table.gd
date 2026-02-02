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
	pass
	#open up menu
	#show recipes available
	#click to make
	#craft using crafting manager
