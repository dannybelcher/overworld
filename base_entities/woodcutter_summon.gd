extends Summon
class_name WoodcuttingSummon

@export var tree_search_range: float = 128.0
var _target_tree: DestructibleObject

func find_task():
	var closest_tree: DestructibleObject = null
	var closest_distance := INF

	for tree in get_tree().get_nodes_in_group("trees"):
		if tree.is_stump:
			continue
		var distance = global_position.distance_to(tree.global_position)
		if distance < closest_distance and distance <= tree_search_range:
			closest_distance = distance
			closest_tree = tree
	
	if closest_tree:
		_target_tree = closest_tree
		nav_agent.target_position = closest_tree.global_position
		_current_task = "moving_to_tree"

func handle_task(delta: float):
	match _current_task:
		"moving_to_tree":
			if nav_agent.is_navigation_finished() or global_position.distance_to(_target_tree.global_position) <= action_range:
				_current_task = "chopping_tree"
			else:
				move_along_path(delta)
		"chopping_tree":
			handle_chop()

func handle_chop():
	if not _target_tree or not is_instance_valid(_target_tree):
		start_delay()
		return
	
	update_blend_position((_target_tree.global_position - global_position).normalized())
	playback.travel("AxeState")
	_target_tree.deal_damage(Item.ItemType.AXE, 5.0)
	start_delay()
