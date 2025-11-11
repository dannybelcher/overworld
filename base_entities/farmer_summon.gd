extends Summon
class_name FarmerSummon

@export var seed_to_plant: SeedItem

@onready var _farming_layer: PlacementLayerFarming = null
var _target_farm_slot_pos: Vector2i

var seed_list: Array[String] = [
	"res://inventory/items/farming/seeds/asparagus.tres",
	"res://inventory/items/farming/seeds/aster.tres",
	"res://inventory/items/farming/seeds/beet.tres",
	"res://inventory/items/farming/seeds/bell_pepper_green.tres",
	"res://inventory/items/farming/seeds/bell_pepper_red.tres",
	"res://inventory/items/farming/seeds/bell_pepper_yellow.tres",
	"res://inventory/items/farming/seeds/bok_choy.tres",
	"res://inventory/items/farming/seeds/cabbage.tres",
	"res://inventory/items/farming/seeds/carrot.tres",
	"res://inventory/items/farming/seeds/cauliflower.tres",
	"res://inventory/items/farming/seeds/corn.tres",
	"res://inventory/items/farming/seeds/cucumber.tres",
	"res://inventory/items/farming/seeds/daffodil.tres",
	"res://inventory/items/farming/seeds/dahlia.tres",
	"res://inventory/items/farming/seeds/daisy.tres",
	"res://inventory/items/farming/seeds/eggplant.tres",
	"res://inventory/items/farming/seeds/garlic.tres",
	"res://inventory/items/farming/seeds/honeydew.tres",
	"res://inventory/items/farming/seeds/lavender.tres",
	"res://inventory/items/farming/seeds/leek.tres",
	"res://inventory/items/farming/seeds/lily.tres",
	"res://inventory/items/farming/seeds/marguerite.tres",
	"res://inventory/items/farming/seeds/marigold.tres",
	"res://inventory/items/farming/seeds/onion.tres",
	"res://inventory/items/farming/seeds/pineapple.tres",
	"res://inventory/items/farming/seeds/potato.tres",
	"res://inventory/items/farming/seeds/pumpkin.tres",
	"res://inventory/items/farming/seeds/radish.tres",
	"res://inventory/items/farming/seeds/rose_pink.tres",
	"res://inventory/items/farming/seeds/rose_red.tres",
	"res://inventory/items/farming/seeds/rose_white.tres",
	"res://inventory/items/farming/seeds/shallot.tres",
	"res://inventory/items/farming/seeds/snowdrop.tres",
	"res://inventory/items/farming/seeds/soybean.tres",
	"res://inventory/items/farming/seeds/spinach.tres",
	"res://inventory/items/farming/seeds/strawberry.tres",
	"res://inventory/items/farming/seeds/sunflower.tres",
	"res://inventory/items/farming/seeds/tomato.tres",
	"res://inventory/items/farming/seeds/tulip.tres",
	"res://inventory/items/farming/seeds/turnip.tres",
	"res://inventory/items/farming/seeds/watermelon.tres",
	"res://inventory/items/farming/seeds/wheat.tres",
	"res://inventory/items/farming/seeds/yam.tres"
]

func entity_ready():
	super.entity_ready()
	_spawn_area = AreaManager.get_area_under_position(global_position)
	_farming_layer = get_tree().get_first_node_in_group("farming_layer")

func find_task():
	if not _farming_layer:
		return
	
	match tier:
		Tier.ONE:
			find_watering_task()
		Tier.TWO:
			if not find_planting_task():
				find_watering_task()
		Tier.THREE:
			if not find_harvesting_task():
				if not find_planting_task():
					find_watering_task()

func handle_task(delta: float):
	match _current_task:
		"moving_to_water": handle_moving_to_target(delta, "watering")
		"watering": handle_watering()
		"moving_to_plant": handle_moving_to_target(delta, "planting")
		"planting": handle_planting()
		"moving_to_harvest": handle_moving_to_target(delta, "harvesting")
		"harvesting": handle_harvesting()

func handle_moving_to_target(delta: float, next_task: String):
	if nav_agent.is_navigation_finished():
		var target_world_pos = _farming_layer.map_to_local(_target_farm_slot_pos)
		var offset = get_directional_offset(global_position, target_world_pos)
		if global_position.distance_to(target_world_pos + offset) <= action_range:
			var direction = (target_world_pos - global_position).normalized()
			update_blend_position(direction)
			_current_task = next_task
		else:
			release_target_slot()
			start_delay()
	else:
		move_along_path(delta)

func handle_watering():
	if not _farming_layer or not _farming_layer.farm_slots.has(_target_farm_slot_pos):
		release_target_slot()
		start_delay()
		return
	
	var slot = _farming_layer.farm_slots[_target_farm_slot_pos]
	if slot.watered:
		release_target_slot()
		start_delay()
		return
	
	playback.travel("WaterState")
	slot.water()
	release_target_slot()
	start_delay()

func handle_planting():
	if not _farming_layer or not seed_to_plant or not _farming_layer.farm_slots.has(_target_farm_slot_pos):
		release_target_slot()
		start_delay()
		return
	
	var slot = _farming_layer.farm_slots[_target_farm_slot_pos]
	if slot.seed_item != null or not seed_to_plant.valid_seasons.has(GameManager.season):
		release_target_slot()
		start_delay()
		return
	
	playback.travel("PlantState")
	slot.set_seed(seed_to_plant)
	release_target_slot()
	start_delay()

func handle_harvesting():
	if not _farming_layer or not _farming_layer.farm_slots.has(_target_farm_slot_pos):
		release_target_slot()
		start_delay()
		return
	
	var slot = _farming_layer.farm_slots[_target_farm_slot_pos]
	if slot.seed_item == null or slot.current_stage < slot.max_stage - 1:
		release_target_slot()
		start_delay()
		return
	
	playback.travel("HarvestState")
	slot.harvest()
	release_target_slot()
	start_delay()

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
	var closest_distance := INF
	var found_slot: Node = null
	
	for slot_pos in _farming_layer.farm_slots.keys():
		var slot = _farming_layer.farm_slots[slot_pos]
		if slot.watered or slot.seed_item == null:
			continue
		if slot.get_meta("targeted_by") != null:
			continue
		var slot_world_pos = _farming_layer.map_to_local(slot_pos)
		var slot_area = AreaManager.get_area_under_position(slot_world_pos)
		if _spawn_area and slot_area != _spawn_area:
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
	var closest_distance := INF
	var found_slot: Node = null
	
	for slot_pos in _farming_layer.farm_slots.keys():
		var slot = _farming_layer.farm_slots[slot_pos]
		if slot.seed_item != null:
			continue
		if slot.get_meta("targeted_by") != null:
			continue
		var slot_world_pos = _farming_layer.map_to_local(slot_pos)
		var slot_area = AreaManager.get_area_under_position(slot_world_pos)
		if _spawn_area and slot_area != _spawn_area:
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
	var closest_distance := INF
	var found_slot: Node = null
	
	for slot_pos in _farming_layer.farm_slots.keys():
		var slot = _farming_layer.farm_slots[slot_pos]
		if slot.seed_item == null or slot.current_stage < slot.max_stage - 1 or slot.is_dead:
			continue
		if slot.get_meta("targeted_by") != null:
			continue
		var slot_world_pos = _farming_layer.map_to_local(slot_pos)
		var slot_area = AreaManager.get_area_under_position(slot_world_pos)
		if _spawn_area and slot_area != _spawn_area:
			continue
		var distance = global_position.distance_to(slot_world_pos)
		if distance < closest_distance:
			closest_distance = distance
			closest_slot_pos = slot_pos
			found_slot = slot
	
	if found_slot and claim_slot(found_slot, closest_slot_pos, "moving_to_harvest"):
		return true
	return false

func update_blend_position(direction: Vector2):
	if direction == Vector2.ZERO:
		return
	direction = direction.normalized()
	
	print(direction)
	animation_tree.set("parameters/StateMachine/MoveState/Idle/blend_position", -direction)
	animation_tree.set("parameters/StateMachine/MoveState/Walk/blend_position", direction)
	animation_tree.set("parameters/StateMachine/WaterState/blend_position", direction)
	animation_tree.set("parameters/StateMachine/PlantState/blend_position", direction)
	animation_tree.set("parameters/StateMachine/HarvestState/blend_position", direction)

func interact():
	talk(load("res://zombie.dialogue"))
