extends Node2D
class_name ProjectileObject

@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@export var node_2d: Node2D

@export var projectile: Projectile

var velocity: Vector2 = Vector2.ZERO
var lifetime := 0.0
var can_fire: bool = true

func _ready() -> void:
	if projectile:
		hitbox_shape.shape.size = projectile.size

func _physics_process(delta: float) -> void:
	if velocity != Vector2.ZERO:
		position += velocity * delta
		lifetime -= delta
		if lifetime <= 0:
			queue_free()

func _on_hitbox_hit_something() -> void:
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ENTER:
		_attempt_fire()

func _attempt_fire() -> void:
	#if not can_fire:
		#print("On cooldown")
		#return
	#if not projectile:
		#print("No projectile resource assigned")
		#return
	
	_fire_toward_node()
	#_start_cooldown()

func _fire_toward_node() -> void:
	if not node_2d:
		push_error("node_2d is null - cannot fire projectile")
		return
	
	var dir = (node_2d.global_position - global_position).normalized()
	velocity = dir * projectile.speed
	lifetime = projectile.duration
	print("Fired projectile toward ", node_2d.name)

func _start_cooldown() -> void:
	can_fire = false
	var t := Timer.new()
	t.one_shot = true
	t.wait_time = projectile.cooldown
	add_child(t)
	t.timeout.connect(func():
		can_fire = true
		t.queue_free())
	t.start()
