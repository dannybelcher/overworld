extends Summon
class_name BeastkeeperSummon

@export var feed_item_name: String = "wheat"

var _target_livestock: Node = null

func entity_ready():
	super.entity_ready()
	_spawn_area = AreaManager.get_area_under_position(global_position)

func find_task():
	if not _spawn_area:
		_spawn_area = AreaManager.get_area_under_position(global_position)

	SummonManager.claimed_livestock = SummonManager.claimed_livestock.filter(
		func(l): return is_instance_valid(l)
	)

	var closest: Node = null
	var closest_distance := INF

	for animal in get_tree().get_nodes_in_group("livestock"):
		if not animal or not is_instance_valid(animal):
			continue
		if animal in SummonManager.claimed_livestock:
			continue

		var area = AreaManager.get_area_under_position(animal.global_position)
		if _spawn_area and area != _spawn_area:
			continue

		if animal.is_fed and (not animal.is_mature or animal.livestock.days_to_harvest > 0):
			continue

		var dist = global_position.distance_to(animal.global_position)
		if dist < closest_distance:
			closest_distance = dist
			closest = animal

	if closest and claim_livestock(closest):
		_current_task = "moving_to_livestock"

func handle_task(delta: float):
	match _current_task:
		"moving_to_livestock":
			handle_moving_to_livestock(delta)
		"interacting":
			handle_interaction()
		_:
			pass

func handle_moving_to_livestock(delta: float):
	if not _target_livestock or not is_instance_valid(_target_livestock):
		release_livestock()
		start_delay()
		return

	if nav_agent.is_navigation_finished() or global_position.distance_to(_target_livestock.global_position) <= action_range:
		_current_task = "interacting"
	else:
		update_blend_position((nav_agent.get_next_path_position() - global_position).normalized())
		move_along_path(delta)

func handle_interaction():
	if not _target_livestock or not is_instance_valid(_target_livestock):
		release_livestock()
		start_delay()
		return

	var animal = _target_livestock
	update_blend_position((animal.global_position - global_position).normalized())
	playback.travel("UseState")

	if not animal.is_fed:
		#var player = get_tree().get_first_node_in_group("player")
		#if player and Inventory.has_item_named(feed_item_name):
			#Inventory.use_stackable_item_named(feed_item_name)
		animal.is_fed = true
	elif animal.is_mature and animal.livestock.days_to_harvest == 0:
		var harvested_item = animal._get_random_harvest_item()
		if harvested_item:
			Inventory.add_item(harvested_item, 1)
			animal.livestock.days_to_harvest = animal.base_harvest_time
			animal._update_animation()

	release_livestock()
	start_delay()

func claim_livestock(animal: Node) -> bool:
	if not animal or not is_instance_valid(animal):
		return false
	SummonManager.claimed_livestock.append(animal)
	_target_livestock = animal
	nav_agent.target_position = animal.global_position
	return true

func release_livestock():
	if _target_livestock and is_instance_valid(_target_livestock):
		if _target_livestock in SummonManager.claimed_livestock:
			SummonManager.claimed_livestock.erase(_target_livestock)
	_target_livestock = null
