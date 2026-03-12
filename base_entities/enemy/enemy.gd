class_name Enemy
extends BaseEntity

@export var max_range: float = 128
@export var min_range: float = 8
@export var attack_interval: float = 1.5
@export var wander_radius: float = 80.0
@export var wander_interval_range: Vector2 = Vector2(2.0, 4.5)
@export var idle_duration_range: Vector2 = Vector2(1.0, 3.0)
@export var behavior_weights := { "wander": 0.65, "idle": 0.35 }

@onready var ray_cast_2d: RayCast2D = $RayCast2D
@onready var navigation_agent_2d: NavigationAgent2D = $NavigationAgent2D

var _attack_timer: float = 0.0
var _is_attacking: bool = false

var _spawn_point: Vector2
var _spawn_area: Node2D
var _spawn_point_set: bool = false
var _is_walking: bool = false
var _is_idling: bool = false
var _timer: float = 0.0

func entity_ready():
	stats.apply_enemy_stats()

func _physics_process(delta: float) -> void:
	super._physics_process(delta)

	if not _spawn_point_set:
		_spawn_point = global_position
		_spawn_area = AreaManager.get_area_under_position(global_position)
		_spawn_point_set = true
		choose_next_behavior()
		return

	var player = get_player()

	if player and can_see_player():
		_is_idling = false
		_is_walking = false
		var distance = global_position.distance_to(player.global_position)

		if distance <= max_range:
			_is_idling = false
			_is_walking = false
			_attack_timer -= delta
			if _attack_timer <= 0.0:
				_attack_timer = attack_interval
				start_attack()
			if distance > min_range and not _is_attacking:
				handle_chase_state(delta)
			else:
				velocity = Vector2.ZERO
				move_and_slide()
			return

	# No player in sight — wander
	if _is_idling:
		_timer -= delta
		if _timer <= 0:
			_is_idling = false
			choose_next_behavior()
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if navigation_agent_2d.is_navigation_finished():
		_timer -= delta
		if _timer <= 0:
			choose_next_behavior()
		velocity = Vector2.ZERO
		move_and_slide()
	else:
		move_along_path(delta)

func handle_chase_state(delta: float) -> void:
	var player = get_player()
	if not player:
		velocity = Vector2.ZERO
		return
	var direction = global_position.direction_to(player.global_position)
	velocity = direction * stats.speed * RUN_MULTIPLIER
	update_blend_position(Vector2(direction.x, -direction.y))
	hitbox.knockback_direction = velocity.normalized()
	move_and_slide()

func choose_next_behavior() -> void:
	match pick_weighted_behavior():
		"idle":
			start_idling()
		"wander":
			choose_new_wander_target()

func pick_weighted_behavior() -> String:
	var total_weight = 0.0
	for w in behavior_weights.values():
		total_weight += w
	var r = randf() * total_weight
	for b in behavior_weights.keys():
		r -= behavior_weights[b]
		if r <= 0:
			return b
	return "wander"

func choose_new_wander_target() -> void:
	var agent_map = navigation_agent_2d.get_navigation_map()

	if not _spawn_area:
		_spawn_area = AreaManager.get_area_under_position(global_position)
	if not _spawn_area:
		start_idling()
		return

	var area_rect: Rect2 = AreaManager.get_area_rect(_spawn_area)

	for i in range(10):
		var offset = Vector2(
			randf_range(-wander_radius, wander_radius),
			randf_range(-wander_radius, wander_radius)
		)
		var random_point = _spawn_point + offset
		if not area_rect.has_point(random_point):
			continue

		var nav_point = NavigationServer2D.map_get_closest_point(agent_map, random_point)
		if random_point.distance_to(nav_point) > 32.0:
			continue

		navigation_agent_2d.target_position = nav_point
		await get_tree().process_frame
		await get_tree().process_frame

		if navigation_agent_2d.is_target_reachable():
			_timer = randf_range(wander_interval_range.x, wander_interval_range.y)
			return

	start_idling()

func move_along_path(delta: float) -> void:
	if _is_attacking:
		velocity = Vector2.ZERO
		return
	var next_path_point = navigation_agent_2d.get_next_path_position()
	var direction = (next_path_point - global_position).normalized()
	velocity = direction * stats.speed
	update_blend_position(Vector2(direction.x, -direction.y))
	hitbox.knockback_direction = velocity.normalized()
	move_and_slide()
	_is_walking = true

func start_idling() -> void:
	_is_idling = true
	_is_walking = false
	_timer = randf_range(idle_duration_range.x, idle_duration_range.y)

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
	return global_position.distance_to(player.global_position) <= max_range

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
