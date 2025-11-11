extends Summon
class_name MinerSummon

var _target_ore: DestructibleObject = null
var _respawnable_owner: Respawnable = null

func entity_ready():
	super.entity_ready()
	_spawn_area = AreaManager.get_area_under_position(global_position)

func find_task():
	if not _spawn_area:
		_spawn_area = AreaManager.get_area_under_position(global_position)

	SummonManager.claimed_ores = SummonManager.claimed_ores.filter(
		func(ore): return is_instance_valid(ore)
	)

	var closest_ore: DestructibleObject = null
	var closest_distance := INF
	var closest_respawnable: Respawnable = null

	for respawnable in get_tree().get_nodes_in_group("ore"):
		if not respawnable or not is_instance_valid(respawnable):
			continue

		var ore = respawnable.spawned_object
		if not ore or not is_instance_valid(ore):
			continue
		if ore.health <= 0:
			continue
		if ore in SummonManager.claimed_ores:
			continue

		var ore_area = AreaManager.get_area_under_position(ore.global_position)
		if _spawn_area and ore_area != _spawn_area:
			continue

		var distance = global_position.distance_to(ore.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest_ore = ore
			closest_respawnable = respawnable

	if closest_ore and claim_ore(closest_ore, closest_respawnable):
		_current_task = "moving_to_ore"

func handle_task(delta: float):
	match _current_task:
		"moving_to_ore":
			handle_moving_to_ore(delta)
		"mining_ore":
			handle_mine()

func handle_moving_to_ore(delta: float):
	if not _target_ore or not is_instance_valid(_target_ore):
		release_ore()
		start_delay()
		return

	if nav_agent.is_navigation_finished() or global_position.distance_to(_target_ore.global_position) <= action_range:
		_current_task = "mining_ore"
	else:
		update_blend_position((nav_agent.get_next_path_position() - global_position).normalized())
		move_along_path(delta)

func handle_mine():
	if not _target_ore or not is_instance_valid(_target_ore):
		release_ore()
		start_delay()
		return

	update_blend_position((_target_ore.global_position - global_position).normalized())
	playback.travel("PickaxeState")
	_target_ore.deal_damage(Item.ItemType.PICKAXE, 5.0)

	if _target_ore.health <= 0:
		release_ore()

	start_delay()

func claim_ore(ore: DestructibleObject, respawnable: Respawnable) -> bool:
	if not ore or not is_instance_valid(ore):
		return false

	SummonManager.claimed_ores.append(ore)
	_target_ore = ore
	_respawnable_owner = respawnable
	nav_agent.target_position = ore.global_position
	return true

func release_ore():
	if _target_ore and is_instance_valid(_target_ore):
		if _target_ore in SummonManager.claimed_ores:
			SummonManager.claimed_ores.erase(_target_ore)
	_target_ore = null
	_respawnable_owner = null

func interact():
	talk(load("res://construct.dialogue"))
