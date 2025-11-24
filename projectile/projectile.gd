extends Node2D
class_name ProjectileObject

@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@export var projectile: Projectile

var velocity: Vector2 = Vector2.RIGHT
var lifetime := 0.0

func _ready() -> void:
	if projectile:
		hitbox_shape.shape.size = projectile.size
		lifetime = projectile.duration

func _physics_process(delta: float) -> void:
	position += velocity * delta * 1

	lifetime -= delta
	if lifetime <= 0:
		pass
		#queue_free()
