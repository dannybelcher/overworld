extends AnimatedSprite2D

enum Type { ONE, TWO, THREE, FOUR, FIVE }
@export var type: Type = 0

func _ready() -> void:
	play(str(type))
	
func _on_animation_finished() -> void:
	queue_free()
