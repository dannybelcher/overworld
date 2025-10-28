class_name Hitbox
extends Area2D

signal hit_something

@export var knockback_amount: float = 100.0
@export var knockback_direction: Vector2 = Vector2.ZERO

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(hurtbox: Area2D) -> void:
	print(9)
	if hurtbox is Hurtbox:
		hit_something.emit()
