extends BaseEntity
class_name Summon

enum Tier { ONE, TWO, THREE }

@export var tier: Tier = Tier.ONE
@export var wander_interval: float = 2.0
@export var move_speed: float = 10.0
@export var search_interval: float = 1.0
@export var action_range: float = 16.0
@export var task_completion_delay: float = 0.6

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D

var current_target: Vector2
var _wander_timer: float = 0.0
var _search_timer: float = 0.0
var _delay_timer: float = 0.0
var _spawn_area: Node2D = null
var _current_task: String = "idle"

const TILE_OFFSET_PX := 12.0

func entity_ready():
	stats.apply_enemy_stats()
	move_speed = 10 * (tier + 1)
	_spawn_area = AreaManager.get_area_under_position(global_position)
	choose_new_target()

func _physics_process(delta: float) -> void:
	if GameManager.is_paused:
		velocity = Vector2.ZERO
		move_and_slide()
		return
		
	super._physics_process(delta)
	if not nav_agent:
		return

	if _current_task == "delaying":
		_delay_timer -= delta
		if _delay_timer <= 0.0:
			_current_task = "idle"
			_search_timer = 0.0
		return

	_search_timer -= delta
	if _search_timer <= 0.0:
		_search_timer = search_interval
		if _current_task == "idle":
			find_task()

	match _current_task:
		"idle":
			handle_wandering(delta)
		_:
			handle_task(delta)

func handle_task(delta: float):
	# Overridden by subclasses for their specific logic
	pass

func find_task():
	# Overridden by subclasses (e.g., farming vs woodcutting)
	pass

func handle_wandering(delta: float):
	if nav_agent.is_navigation_finished():
		_wander_timer -= delta
		if _wander_timer <= 0.0:
			choose_new_target()
	else:
		move_along_path(delta)

func move_along_path(delta: float):
	var next_path_point = nav_agent.get_next_path_position()
	var direction = (next_path_point - global_position).normalized()
	velocity = direction * move_speed
	move_and_slide()

func start_delay():
	_current_task = "delaying"
	_delay_timer = task_completion_delay

func choose_new_target():
	if not _spawn_area:
		_spawn_area = AreaManager.get_area_under_position(global_position)
	if not _spawn_area:
		return
	
	var area_rect: Rect2 = AreaManager.get_area_rect(_spawn_area)
	for i in range(10):
		var random_point = Vector2(
			randf_range(area_rect.position.x, area_rect.position.x + area_rect.size.x),
			randf_range(area_rect.position.y, area_rect.position.y + area_rect.size.y)
		)
		nav_agent.target_position = random_point
		if nav_agent.is_target_reachable():
			current_target = random_point
			_wander_timer = wander_interval
			return

	current_target = global_position
	nav_agent.target_position = global_position
	_wander_timer = wander_interval

func get_directional_offset(from: Vector2, to: Vector2) -> Vector2:
	var dir := (to - from).normalized()
	return dir * -TILE_OFFSET_PX

func update_blend_position(direction_vector: Vector2) -> void:
	pass

func talk(dialogue_res: DialogueResource):
	SummonManager.selected_summon = self
	GameManager.set_is_paused(true)
	DialogueManager.show_dialogue_balloon(dialogue_res)
