extends Node2D

@export var livestock: Livestock
@export var move_speed: float = 30.0
@export var wander_radius: float = 96.0

@export var wander_interval_range: Vector2 = Vector2(2.0, 4.5)
@export var eat_duration_range: Vector2 = Vector2(2.0, 4.0)
@export var idle_duration_range: Vector2 = Vector2(1.0, 3.0)
@export var behavior_weights := { "wander": 0.45, "eat": 0.35, "idle": 0.20 }
@export var item: Item

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var navigation_agent_2d: NavigationAgent2D = $NavigationAgent2D

var base_harvest_time: int
var is_mature: bool = false
var is_fed: bool = false

var _spawn_area: Node2D
var _start_position: Vector2
var _current_target: Vector2 = Vector2.ZERO
var _is_walking: bool = false
var _is_eating: bool = false
var _is_idling: bool = false
var _timer: float = 0.0

const MANURE                  = preload("res://inventory/items/animals/manure.tres")
const SMALL_DUCK_EGG          = preload("res://inventory/items/animals/small_duck_egg.tres")
const LARGE_DUCK_EGG          = preload("res://inventory/items/animals/large_duck_egg.tres")
const QUALITY_DUCK_EGG        = preload("res://inventory/items/animals/quality_duck_egg.tres")
const SMALL_EGG               = preload("res://inventory/items/animals/small_egg.tres")
const LARGE_EGG               = preload("res://inventory/items/animals/large_egg.tres")
const QUALITY_EGG             = preload("res://inventory/items/animals/quality_egg.tres")
const SMALL_MILK              = preload("res://inventory/items/animals/small_milk.tres")
const LARGE_MILK              = preload("res://inventory/items/animals/large_milk.tres")
const QUALITY_MILK            = preload("res://inventory/items/animals/quality_milk.tres")
const SMALL_GOAT_MILK         = preload("res://inventory/items/animals/small_goat_milk.tres")
const LARGE_GOAT_MILK         = preload("res://inventory/items/animals/large_goat_milk.tres")
const QUALITY_GOAT_MILK       = preload("res://inventory/items/animals/quality_goat_milk.tres")
const SMALL_WOOL              = preload("res://inventory/items/animals/small_wool.tres")
const LARGE_WOOL              = preload("res://inventory/items/animals/large_wool.tres")

var egg_items := {
	SMALL_EGG: 60,
	LARGE_EGG: 30,
	QUALITY_EGG: 10
}
var duck_egg_items := {
	SMALL_DUCK_EGG: 60,
	LARGE_DUCK_EGG: 30,
	QUALITY_DUCK_EGG: 10
}
var milk_items := {
	SMALL_MILK: 60,
	LARGE_MILK: 30,
	QUALITY_MILK: 10
}
var goat_milk_items := {
	SMALL_GOAT_MILK: 60,
	LARGE_GOAT_MILK: 30,
	QUALITY_GOAT_MILK: 10
}
var wool_items := {
	SMALL_WOOL: 70,
	LARGE_WOOL: 30
}

var harvest_pools := {
	"chicken": egg_items,
	"duck": duck_egg_items,
	"cow": milk_items,
	"goat": goat_milk_items,
	"sheep": wool_items
}

func _ready() -> void:
	animated_sprite.material = animated_sprite.material.duplicate()
	livestock = load("res://animals/livestock/chicken_1.tres")
	
	if not livestock:
		push_warning("Livestock not assigned.")
		return
	livestock = livestock.duplicate()
	base_harvest_time = livestock.days_to_harvest
	GameManager.day_changed.connect(on_day_changed)
	_update_animation()

	_spawn_area = AreaManager.get_area_under_position(global_position)
	_start_position = global_position

	if not is_mature:
		move_speed *= 0.6
		wander_radius *= 0.5

	choose_next_behavior()

func _physics_process(delta: float) -> void:
	if GameManager.is_paused:
		return

	if _is_eating or _is_idling:
		_timer -= delta
		if _timer <= 0:
			_is_eating = false
			_is_idling = false
			choose_next_behavior()
		return

	if navigation_agent_2d.is_navigation_finished():
		_timer -= delta
		if _timer <= 0:
			choose_next_behavior()
	else:
		move_along_path(delta)

func choose_next_behavior() -> void:
	var behavior = pick_weighted_behavior()
	match behavior:
		"eat":
			start_eating()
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
	if not _spawn_area:
		_spawn_area = AreaManager.get_area_under_position(global_position)
	if not _spawn_area:
		return

	for i in range(10):
		var offset = Vector2(
			randf_range(-wander_radius, wander_radius),
			randf_range(-wander_radius, wander_radius)
		)
		var random_point = _start_position + offset

		var area_rect: Rect2 = AreaManager.get_area_rect(_spawn_area)
		if not area_rect.has_point(random_point):
			continue

		navigation_agent_2d.target_position = random_point
		if navigation_agent_2d.is_target_reachable():
			_current_target = random_point
			_timer = randf_range(wander_interval_range.x, wander_interval_range.y)
			return

	start_idling()

func move_along_path(delta: float) -> void:
	var next_path_point = navigation_agent_2d.get_next_path_position()
	var direction = (next_path_point - global_position).normalized()
	global_position += direction * move_speed * delta

	if direction.x != 0:
		animated_sprite.flip_h = direction.x > 0

	if not _is_walking:
		_play_walk_animation()
		_is_walking = true

	if global_position.distance_to(next_path_point) < 4.0:
		_is_walking = false
		_set_idle_animation()

func start_eating() -> void:
	_is_eating = true
	_timer = randf_range(eat_duration_range.x, eat_duration_range.y)
	_is_walking = false
	_play_eat_animation()

func start_idling() -> void:
	_is_idling = true
	_timer = randf_range(idle_duration_range.x, idle_duration_range.y)
	_is_walking = false
	_set_idle_animation()

func _play_walk_animation() -> void:
	if not livestock:
		return
	var t := livestock.type
	if not is_mature:
		animated_sprite.play(t + "_walk")
	else:
		if t.contains("sheep"):
			var suffix := "_mature_ready_walk" if livestock.days_to_harvest == 0 else "_mature_walk"
			animated_sprite.play(t + suffix)
		else:
			animated_sprite.play(t + "_mature_walk")


func _play_eat_animation() -> void:
	if not livestock:
		return
	var t := livestock.type
	if not is_mature:
		animated_sprite.play(t + "_eat")
	else:
		animated_sprite.play(t + "_mature_eat")


func _set_idle_animation() -> void:
	if not livestock:
		return
	var t := livestock.type
	if not is_mature:
		if t.contains("duck") or t.contains("chicken"):
			animated_sprite.play("chick_idle")
		else:
			animated_sprite.play(t + "_idle")
	else:
		if t.contains("sheep"):
			var suffix := "_mature_ready_idle" if livestock.days_to_harvest == 0 else "_mature_idle"
			animated_sprite.play(t + suffix)
		else:
			animated_sprite.play(t + "_mature_idle")
	

func _update_animation() -> void:
	_set_idle_animation()

func mature() -> void:
	is_mature = true
	_update_animation()

func use() -> bool:
	var player = get_tree().get_first_node_in_group("player")
	if not player:
		return false
	var equipped = player.currently_equipped
	if equipped and equipped.name.to_lower() == "wheat":
		if not is_fed:
			is_fed = true
			Inventory.use_stackable_item()
			return true
	if is_mature and livestock.days_to_harvest == 0:
		var harvested_item = _get_random_harvest_item()
		if harvested_item:
			Inventory.add_item(harvested_item, 1)
			livestock.days_to_harvest = base_harvest_time
			_update_animation()
			return true
	return false

func _get_random_harvest_item() -> Resource:
	var t := livestock.type.to_lower()
	for animal_type in harvest_pools.keys():
		if t.contains(animal_type):
			var pool: Dictionary = harvest_pools[animal_type]
			var total_weight := 0
			for w in pool.values():
				total_weight += w
			var rand := randi() % total_weight
			for item in pool.keys():
				rand -= pool[item]
				if rand < 0:
					return item
	return null

func interact() -> void:
	print("Days to harvest:", livestock.days_to_harvest)
	print("Days to mature:", livestock.days_to_mature)
	print("Fed:", is_fed)

func on_day_changed(_day: int, _day_of_week: int, _week: int) -> void:
	if not livestock:
		return
	if is_fed:
		if not is_mature:
			livestock.days_to_mature = max(livestock.days_to_mature - 1, 0)
			if livestock.days_to_mature == 0:
				mature()
		else:
			livestock.days_to_harvest = max(livestock.days_to_harvest - 1, 0)
			if livestock.days_to_harvest == 0:
				animated_sprite.material.set_shader_parameter("width", 1.0)
			else:
				animated_sprite.material.set_shader_parameter("width", 0.0)

			_update_animation()
	is_fed = false
