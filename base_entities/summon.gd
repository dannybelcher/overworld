extends BaseEntity
class_name Summon

enum Tier { ONE, TWO, THREE }
@export var tier: Tier = Tier.ONE 
@export var seed_to_plant: SeedItem
@export var wander_interval: float = 2.0
@export var move_speed: float = 10.0
@export var search_interval: float = 1.0
@export var action_range: float = 16.0
@export var task_completion_delay: float = 0.6

@onready var nav_agent: NavigationAgent2D = $NavigationAgent2D

const TILE_OFFSET_PX := 12.0

var seed_list: Array[String] = [
"res://inventory/items/farming/seeds/asparagus.tres"
,"res://inventory/items/farming/seeds/aster.tres"
,"res://inventory/items/farming/seeds/beet.tres"
,"res://inventory/items/farming/seeds/bell_pepper_green.tres"
,"res://inventory/items/farming/seeds/bell_pepper_red.tres"
,"res://inventory/items/farming/seeds/bell_pepper_yellow.tres"
,"res://inventory/items/farming/seeds/bok_choy.tres"
,"res://inventory/items/farming/seeds/cabbage.tres"
,"res://inventory/items/farming/seeds/carrot.tres"
,"res://inventory/items/farming/seeds/cauliflower.tres"
,"res://inventory/items/farming/seeds/corn.tres"
,"res://inventory/items/farming/seeds/cucumber.tres"
,"res://inventory/items/farming/seeds/daffodil.tres"
,"res://inventory/items/farming/seeds/dahlia.tres"
,"res://inventory/items/farming/seeds/daisy.tres"
,"res://inventory/items/farming/seeds/eggplant.tres"
,"res://inventory/items/farming/seeds/garlic.tres"
,"res://inventory/items/farming/seeds/honeydew.tres"
,"res://inventory/items/farming/seeds/lavender.tres"
,"res://inventory/items/farming/seeds/leek.tres"
,"res://inventory/items/farming/seeds/lily.tres"
,"res://inventory/items/farming/seeds/marguerite.tres"
,"res://inventory/items/farming/seeds/marigold.tres"
,"res://inventory/items/farming/seeds/onion.tres"
,"res://inventory/items/farming/seeds/pineapple.tres"
,"res://inventory/items/farming/seeds/potato.tres"
,"res://inventory/items/farming/seeds/pumpkin.tres"
,"res://inventory/items/farming/seeds/radish.tres"
,"res://inventory/items/farming/seeds/rose_pink.tres"
,"res://inventory/items/farming/seeds/rose_red.tres"
,"res://inventory/items/farming/seeds/rose_white.tres"
,"res://inventory/items/farming/seeds/shallot.tres"
,"res://inventory/items/farming/seeds/snowdrop.tres"
,"res://inventory/items/farming/seeds/soybean.tres"
,"res://inventory/items/farming/seeds/spinach.tres"
,"res://inventory/items/farming/seeds/strawberry.tres"
,"res://inventory/items/farming/seeds/sunflower.tres"
,"res://inventory/items/farming/seeds/tomato.tres"
,"res://inventory/items/farming/seeds/tulip.tres"
,"res://inventory/items/farming/seeds/turnip.tres"
,"res://inventory/items/farming/seeds/watermelon.tres"
,"res://inventory/items/farming/seeds/wheat.tres"
,"res://inventory/items/farming/seeds/yam.tres"
]

var current_target: Vector2
var _wander_timer: float = 0.0
var _search_timer: float = 0.0
var _delay_timer: float = 0.0
var _spawn_area: Node2D = null
var _farming_layer: PlacementLayerFarming = null
var _current_task: String = "idle"
var _target_farm_slot_pos: Vector2i

func entity_ready():
	stats.apply_enemy_stats()
	move_speed = 10 * (tier + 1)
	_spawn_area = AreaManager.get_area_under_position(global_position)
	_farming_layer = get_tree().get_first_node_in_group("farming_layer")
	choose_new_target()

func _physics_process(delta: float) -> void:
	if GameManager.is_paused:
		velocity = Vector2.ZERO
		move_and_slide()
		return
		
	super._physics_process(delta)
	
	if not nav_agent:
		return
	
	# Handle delay after completing a task
	if _current_task == "delaying":
		_delay_timer -= delta
		if _delay_timer <= 0.0:
			_current_task = "idle"
			_search_timer = 0.0  # Search immediately after delay
		return
	
	_search_timer -= delta
	if _search_timer <= 0.0:
		_search_timer = search_interval
		if _current_task == "idle":
			find_farming_task()
	
	match _current_task:
		"moving_to_water":
			handle_moving_to_target(delta, "watering")
		"watering":
			handle_watering()
		"moving_to_plant":
			handle_moving_to_target(delta, "planting")
		"planting":
			handle_planting()
		"moving_to_harvest":
			handle_moving_to_target(delta, "harvesting")
		"harvesting":
			handle_harvesting()
		"idle":
			handle_wandering(delta)

func handle_moving_to_target(delta: float, next_task: String):
	if nav_agent.is_navigation_finished():
		var target_world_pos = _farming_layer.map_to_local(_target_farm_slot_pos)
		var offset = get_directional_offset(global_position, target_world_pos)
		if global_position.distance_to(target_world_pos + offset) <= action_range:
			_current_task = next_task
		else:
			release_target_slot()
			start_delay()
	else:
		move_along_path(delta)

func handle_watering():
	if not _farming_layer:
		release_target_slot()
		start_delay()
		return
	
	if not _farming_layer.farm_slots.has(_target_farm_slot_pos):
		release_target_slot()
		start_delay()
		return
	
	var slot = _farming_layer.farm_slots[_target_farm_slot_pos]
	if slot.watered:
		release_target_slot()
		start_delay()
		return
	
	if slot.has_method("water"):
		var target_world_pos = _farming_layer.map_to_local(_target_farm_slot_pos)
		update_blend_position((target_world_pos - global_position).normalized())
		playback.travel("WaterState")
		slot.water()
	
	release_target_slot()
	start_delay()

func handle_planting():	
	if not _farming_layer or not seed_to_plant:
		release_target_slot()
		start_delay()
		return
	
	if not _farming_layer.farm_slots.has(_target_farm_slot_pos):
		release_target_slot()
		start_delay()
		return
	
	var slot = _farming_layer.farm_slots[_target_farm_slot_pos]
	if slot.seed_item != null:
		release_target_slot()
		start_delay()
		return
	
	if not seed_to_plant.valid_seasons.has(GameManager.season):
		release_target_slot()
		start_delay()
		return
	
	var target_world_pos = _farming_layer.map_to_local(_target_farm_slot_pos)
	update_blend_position((target_world_pos - global_position).normalized())
	playback.travel("PlantState")
	slot.set_seed(seed_to_plant)
	release_target_slot()
	start_delay()

func handle_harvesting():
	if not _farming_layer:
		release_target_slot()
		start_delay()
		return
	
	if not _farming_layer.farm_slots.has(_target_farm_slot_pos):
		release_target_slot()
		start_delay()
		return
	
	var slot = _farming_layer.farm_slots[_target_farm_slot_pos]
	if slot.seed_item == null or slot.current_stage < slot.max_stage - 1:
		release_target_slot()
		start_delay()
		return
	
	if slot.has_method("harvest"):
		slot.harvest()
	
	release_target_slot()
	start_delay()

func start_delay():
	_current_task = "delaying"
	_delay_timer = task_completion_delay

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
	update_blend_position(direction)
	hitbox.knockback_direction = direction
	sprite_2d.scale.x = sign(direction.x) if direction.x != 0 else sprite_2d.scale.x
	move_and_slide()

func find_farming_task() -> bool:
	if not _farming_layer:
		return false
	
	match tier:
		Tier.ONE:
			if find_watering_task():
				return true
		
		Tier.TWO:
			if find_planting_task():
				return true
			if find_watering_task():
				return true
		
		Tier.THREE:
			if find_harvesting_task():
				return true
			if find_planting_task():
				return true
			if find_watering_task():
				return true
	
	return false

func claim_slot(slot: Node, slot_pos: Vector2i, task_name: String) -> bool:
	if not slot.has_meta("targeted_by"):
		slot.set_meta("targeted_by", null)
	
	if slot.get_meta("targeted_by") != null:
		return false
	
	slot.set_meta("targeted_by", self)
	_target_farm_slot_pos = slot_pos
	var target_world_pos = _farming_layer.map_to_local(slot_pos)
	var offset = get_directional_offset(global_position, target_world_pos)
	nav_agent.target_position = target_world_pos + offset
	_current_task = task_name
	return true

func release_target_slot():
	if _farming_layer and _farming_layer.farm_slots.has(_target_farm_slot_pos):
		var slot = _farming_layer.farm_slots[_target_farm_slot_pos]
		if slot.has_meta("targeted_by") and slot.get_meta("targeted_by") == self:
			slot.set_meta("targeted_by", null)

func find_watering_task() -> bool:
	if not _farming_layer:
		return false
	
	var closest_slot_pos: Vector2i
	var closest_distance: float = INF
	var found_slot: Node = null
	
	for slot_pos in _farming_layer.farm_slots.keys():
		var slot = _farming_layer.farm_slots[slot_pos]
		if slot.watered or slot.seed_item == null:
			continue
		if slot.has_meta("targeted_by") and slot.get_meta("targeted_by") != null:
			continue
		var slot_world_pos = _farming_layer.map_to_local(slot_pos)
		if _spawn_area:
			var slot_area = AreaManager.get_area_under_position(slot_world_pos)
			if slot_area != _spawn_area:
				continue
		var distance = global_position.distance_to(slot_world_pos)
		if distance < closest_distance:
			closest_distance = distance
			closest_slot_pos = slot_pos
			found_slot = slot
	
	if found_slot and claim_slot(found_slot, closest_slot_pos, "moving_to_water"):
		return true
	
	return false

func find_planting_task() -> bool:
	seed_to_plant = load(seed_list[randi() % seed_list.size()])
	if not _farming_layer or not seed_to_plant:
		return false
	if not seed_to_plant.valid_seasons.has(GameManager.season):
		return false
	
	var closest_slot_pos: Vector2i
	var closest_distance: float = INF
	var found_slot: Node = null
	
	for slot_pos in _farming_layer.farm_slots.keys():
		var slot = _farming_layer.farm_slots[slot_pos]
		if slot.seed_item != null:
			continue
		if slot.has_meta("targeted_by") and slot.get_meta("targeted_by") != null:
			continue
		var slot_world_pos = _farming_layer.map_to_local(slot_pos)
		if _spawn_area:
			var slot_area = AreaManager.get_area_under_position(slot_world_pos)
			if slot_area != _spawn_area:
				continue
		var distance = global_position.distance_to(slot_world_pos)
		if distance < closest_distance:
			closest_distance = distance
			closest_slot_pos = slot_pos
			found_slot = slot
	
	if found_slot and claim_slot(found_slot, closest_slot_pos, "moving_to_plant"):
		return true
	
	return false

func find_harvesting_task() -> bool:
	if not _farming_layer:
		return false
	
	var closest_slot_pos: Vector2i
	var closest_distance: float = INF
	var found_slot: Node = null
	
	for slot_pos in _farming_layer.farm_slots.keys():
		var slot = _farming_layer.farm_slots[slot_pos]
		if slot.seed_item == null or slot.current_stage < slot.max_stage - 1 or slot.is_dead:
			continue
		if slot.has_meta("targeted_by") and slot.get_meta("targeted_by") != null:
			continue
		var slot_world_pos = _farming_layer.map_to_local(slot_pos)
		if _spawn_area:
			var slot_area = AreaManager.get_area_under_position(slot_world_pos)
			if slot_area != _spawn_area:
				continue
		var distance = global_position.distance_to(slot_world_pos)
		if distance < closest_distance:
			closest_distance = distance
			closest_slot_pos = slot_pos
			found_slot = slot
	
	if found_slot and claim_slot(found_slot, closest_slot_pos, "moving_to_harvest"):
		return true
	
	return false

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

func update_blend_position(direction_vector: Vector2) -> void:
	animation_tree.set("parameters/StateMachine/IdleState/blend_position", -direction_vector)
	animation_tree.set("parameters/StateMachine/ChaseState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/HurtState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/JumpState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/DeathState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/PlantState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/WaterState/blend_position", direction_vector)

func face_player(player: Player) -> void:
	var dir: Vector2 = global_position.direction_to(player.global_position)
	update_blend_position(Vector2(dir.x, dir.y))

func interact():
	face_player(get_tree().get_first_node_in_group("player"))
	DialogueManager.show_dialogue_balloon(load("res://zombie.dialogue"), "start")
	GameManager.set_is_paused(true)
	SummonManager.selected_summon = self
	return

func use():
	print(1)

# ---- Offset helper ----
func get_directional_offset(from: Vector2, to: Vector2) -> Vector2:
	var dir := (to - from).normalized()
	return dir * -TILE_OFFSET_PX
