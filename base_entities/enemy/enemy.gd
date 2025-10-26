class_name Enemy
extends BaseEntity

@export var max_range: float = 64
@export var min_range: float = 8

@onready var ray_cast_2d: RayCast2D = $RayCast2D

func handle_chase_state(delta: float) -> void:
	var player = get_player()
	if player:
		var direction_vector: Vector2 = global_position.direction_to(player.global_position)
		velocity = direction_vector * SPEED * RUN_MULTIPLIER
		update_blend_position(Vector2(direction_vector.x, -direction_vector.y))
		sprite_2d.scale.x = sign(velocity.x)
	else:
		velocity = Vector2.ZERO
	
	hitbox.knockback_direction = velocity.normalized()
	move_and_slide()

func is_player_in_range() -> bool:
	var player = get_player()
	if not player:
		return false
	var distance_to_player = global_position.distance_to(player.global_position)
	return distance_to_player < max_range and distance_to_player > min_range

func can_see_player() -> bool:
	if not is_player_in_range():
		return false
	var player = get_player()
	if not player:
		return false
	ray_cast_2d.target_position = player.global_position - global_position
	return not ray_cast_2d.is_colliding()

# --- Animation Helpers ---
func update_blend_position(direction_vector: Vector2) -> void:
	# MOVE
	animation_tree.set("parameters/StateMachine/IdleState/blend_position", -direction_vector)
	animation_tree.set("parameters/StateMachine/ChaseState/blend_position", direction_vector)
	# ATTACK / HURT
	animation_tree.set("parameters/StateMachine/HurtState/blend_position", direction_vector)
	# JUMP
	animation_tree.set("parameters/StateMachine/JumpState/blend_position", direction_vector)
	# DEATH
	animation_tree.set("parameters/StateMachine/DeathState/blend_position", direction_vector)
