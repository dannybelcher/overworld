extends Node2D

enum Type {WOOD, STONE}
@export var type: Type
@export var close_time: float = 1.0
@export var key_id: int
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var middle_collision: CollisionShape2D = $MiddleCollision
@onready var timer: Timer = $Timer

func interact():
	if key_id > 0:
		animated_sprite_2d.play(str(type) + "_1")
		middle_collision.disabled = true
		timer.start(close_time)

func _on_timer_timeout() -> void:
	animated_sprite_2d.play(str(type) + "_0")
	middle_collision.disabled = false
