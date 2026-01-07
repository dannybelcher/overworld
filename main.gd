extends Node2D

const BaseEntity = preload("res://base_entities/BaseEntity.gd")

func _ready() -> void:
	GameManager.initialize()
	AreaManager.initialize()
	ContainerManager.initialize()
	BuildingManager.initialize()
	ShopSystem.initialize()
	
	for entity in get_all_entities():
		entity.initialize()
	
	if get_tree().get_first_node_in_group("farming_layer"):
		get_tree().get_first_node_in_group("farming_layer").initialize()
	if get_tree().get_first_node_in_group("house_layer"):
		get_tree().get_first_node_in_group("house_layer").initialize()
	if get_tree().get_first_node_in_group("carpet_layer"):
		get_tree().get_first_node_in_group("carpet_layer").initialize()
	if get_tree().get_first_node_in_group("wall_decor_layer"):
		get_tree().get_first_node_in_group("wall_decor_layer").initialize()
	
	Inventory.initialize()
	NPCManager.initialize()

func get_all_entities() -> Array:
	var result = []
	var root = get_tree().get_root()
	_collect_entities(root, result)
	return result

func _collect_entities(node: Node, result: Array) -> void:
	if node is BaseEntity:
		result.append(node)
	for child in node.get_children():
		_collect_entities(child, result)
