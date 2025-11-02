class_name Enemy
extends BaseEntity

@export var max_range: float = 64
@export var min_range: float = 8
@export var attack_interval: float = 1.5
@onready var ray_cast_2d: RayCast2D = $RayCast2D

var _attack_timer: float = 0.0
var _is_attacking: bool = false

func entity_ready():
	stats.apply_enemy_stats()
	
func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	var player = get_player()
	stats.debug_print()
	if not player:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if can_see_player():
		var distance = global_position.distance_to(player.global_position)

		if distance > min_range and distance <= max_range and not _is_attacking:
			handle_chase_state(delta)
		else:
			velocity = Vector2.ZERO
			move_and_slide()

		if distance <= max_range:
			_attack_timer -= delta
			if _attack_timer <= 0.0:
				_attack_timer = attack_interval
				start_attack()
	else:
		velocity = Vector2.ZERO
		move_and_slide()

func handle_chase_state(delta: float) -> void:
	if _is_attacking:
		velocity = Vector2.ZERO
		return

	var player = get_player()
	if player:
		var direction_vector: Vector2 = global_position.direction_to(player.global_position)
		velocity = direction_vector * stats.speed * RUN_MULTIPLIER
		update_blend_position(Vector2(direction_vector.x, -direction_vector.y))
		sprite_2d.scale.x = sign(velocity.x)
	else:
		velocity = Vector2.ZERO
	
	hitbox.knockback_direction = velocity.normalized()
	move_and_slide()

func start_attack() -> void:
	if _is_attacking:
		return
	_is_attacking = true
	velocity = Vector2.ZERO
	playback.travel("AttackState")
	await get_tree().create_timer(0.5).timeout
	perform_attack()
	await get_tree().create_timer(0.3).timeout
	_is_attacking = false

func perform_attack() -> void:
	if is_player_in_range() and can_see_player():
		pass

func is_player_in_range() -> bool:
	var player = get_player()
	if not player:
		return false
	var distance_to_player = global_position.distance_to(player.global_position)
	return distance_to_player <= max_range

func can_see_player() -> bool:
	var player = get_player()
	if not player:
		return false
	ray_cast_2d.target_position = player.global_position - global_position
	return not ray_cast_2d.is_colliding()

func update_blend_position(direction_vector: Vector2) -> void:
	animation_tree.set("parameters/StateMachine/IdleState/blend_position", -direction_vector)
	animation_tree.set("parameters/StateMachine/ChaseState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/HurtState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/JumpState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/DeathState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/AttackState/blend_position", direction_vector)
