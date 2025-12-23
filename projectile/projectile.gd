extends Node2D
class_name ProjectileObject

@export var projectile: Projectile
@export var node_2d: Node2D
@onready var sprite_2d: Sprite2D = $Sprite2D

var velocity: Vector2 = Vector2.ZERO
var lifetime: float = 0.0

@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D

func _ready() -> void:
	if projectile:
		hitbox_shape.shape.size = projectile.size
		lifetime = projectile.duration
		#sprite_2d.self_modulate = projectile.color
		sprite_2d.texture = projectile.icon
		connect("area_entered", Callable(self, "_on_hitbox_hit_something"))
		
func _physics_process(delta: float) -> void:
	if velocity != Vector2.ZERO:
		position += velocity * delta
		lifetime -= delta
		if lifetime <= 0:
			queue_free()

func _on_hitbox_hit_something(area: Area2D) -> void:
	print(9)
	if area.get_parent().has_method("take_magic_damage"):
		area.get_parent().take_magic_damage(node_2d, projectile.damage, projectile.element)
	queue_free()
