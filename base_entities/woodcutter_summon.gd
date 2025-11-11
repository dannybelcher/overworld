extends Summon
class_name WoodcutterSummon

var _target_tree: DestructibleObject = null

func entity_ready():
	super.entity_ready()
	_spawn_area = AreaManager.get_area_under_position(global_position)

func find_task():
	if not _spawn_area:
		_spawn_area = AreaManager.get_area_under_position(global_position)
	
	SummonManager.claimed_trees = SummonManager.claimed_trees.filter(
		func(tree): return is_instance_valid(tree) and not tree.is_stump
	)
	
	var closest_tree: DestructibleObject = null
	var closest_distance := INF
	
	for tree in get_tree().get_nodes_in_group("tree"):
		if not tree or not is_instance_valid(tree):
			continue
		if tree.is_stump:
			continue
		if tree in SummonManager.claimed_trees:
			continue
		
		var tree_area = AreaManager.get_area_under_position(tree.global_position)
		if _spawn_area and tree_area != _spawn_area:
			continue
		
		var distance = global_position.distance_to(tree.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest_tree = tree
	
	if closest_tree and claim_tree(closest_tree):
		_current_task = "moving_to_tree"
		
func handle_task(delta: float):
	match _current_task:
		"moving_to_tree":
			handle_moving_to_tree(delta)
		"chopping_tree":
			handle_chop()

func handle_moving_to_tree(delta: float):
	if not _target_tree or not is_instance_valid(_target_tree):
		release_tree()
		start_delay()
		return

	if nav_agent.is_navigation_finished() or global_position.distance_to(_target_tree.global_position) <= action_range:
		_current_task = "chopping_tree"
	else:
		update_blend_position((nav_agent.get_next_path_position() - global_position).normalized())
		move_along_path(delta)

func handle_chop():
	if not _target_tree or not is_instance_valid(_target_tree):
		release_tree()
		start_delay()
		return

	update_blend_position((_target_tree.global_position - global_position).normalized())
	playback.travel("AxeState")
	_target_tree.deal_damage(Item.ItemType.AXE, 5.0)

	if _target_tree.is_stump or _target_tree.health <= 0:
		release_tree()
	start_delay()

func claim_tree(tree: DestructibleObject) -> bool:
	if not tree:
		return false

	SummonManager.claimed_trees.append(tree)
	_target_tree = tree
	nav_agent.target_position = tree.global_position
	return true

func release_tree():
	if _target_tree in SummonManager.claimed_trees:
		SummonManager.claimed_trees.erase(_target_tree)
	_target_tree = null

func interact():
	talk(load("res://dryad.dialogue"))
