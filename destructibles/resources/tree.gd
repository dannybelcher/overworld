extends DestructibleObject
class_name TreeObject

enum TreeType { PINE, SPRUCE, BIRCH, MAPLE }

@export var tree_type: TreeType = TreeType.MAPLE
@export var is_sapling: bool = false
@export var days_to_mature: int = 28

@onready var pine: Node2D = $Pine
@onready var spruce: Node2D = $Spruce
@onready var birch: Node2D = $Birch
@onready var maple: Node2D = $Maple

var tree_nodes: Dictionary
var is_stump: bool = false
var targeted_by: Node = null

const SPRUCE_TREE_DESTRUCTIBLE = preload("res://destructibles/resources/spruce_tree_destructible.tres")
const BIRCH_TREE_DESTRUCTIBLE = preload("res://destructibles/resources/birch_tree_destructible.tres")
const MAPLE_TREE_DESTRUCTIBLE = preload("res://destructibles/resources/maple_tree_destructible.tres")
const PINE_TREE_DESTRUCTIBLE = preload("res://destructibles/resources/pine_tree_destructible.tres")

const SEASON_LENGTH_WEEKS := 4

func _ready() -> void:
	damage_timer.timeout.connect(_on_damage_timer_timeout)
	match tree_type:
		TreeType.PINE: object_type = PINE_TREE_DESTRUCTIBLE
		TreeType.SPRUCE: object_type = SPRUCE_TREE_DESTRUCTIBLE
		TreeType.BIRCH: object_type = BIRCH_TREE_DESTRUCTIBLE
		TreeType.MAPLE: object_type = MAPLE_TREE_DESTRUCTIBLE
	
	tree_nodes = {
		TreeType.PINE: pine,
		TreeType.SPRUCE: spruce,
		TreeType.BIRCH: birch,
		TreeType.MAPLE: maple
	}
	
	for t in tree_nodes.values():
		t.visible = false
	
	tree_nodes[tree_type].visible = true
	
	GameManager.season_changed.connect(on_season_changed)
	GameManager.week_changed.connect(on_week_changed)
	GameManager.day_changed.connect(on_day_changed)
	
	on_season_changed(GameManager.season)
	on_week_changed(GameManager.week_number)
	
func _hide_all_layers(node: Node) -> void:
	for child in node.get_children():
		if child is TileMapLayer:
			child.visible = false
		if child.get_child_count() > 0:
			_hide_all_layers(child)

func _show_layer_if_exists(tree_node: Node2D, layer_name: String, visible: bool = true) -> void:
	var layer = tree_node.get_node_or_null(layer_name)
	if layer and layer is TileMapLayer:
		layer.visible = visible

func on_destroyed() -> void:
	var bonus = 0
	var player = get_tree().get_first_node_in_group("player") as Player
	
		
	if GameManager.active_favor == Stats.Skill.WOODCUTTING:
		bonus += 2
	if player.stats.has_effect(Item.EffectType.WOODCUTTING):
		bonus += 1

	if object_type:
		var wood_amount := 0
		var exp_amount := 0
		
		if is_stump:
			exp_amount = 1
			wood_amount = object_type.amount
			
		elif is_sapling:
			exp_amount = 7
			wood_amount = object_type.amount * 2
			
		else:
			exp_amount = 15
			wood_amount = randi_range(5, 10)
		
		player.stats.add_experience(Stats.Skill.WOODCUTTING, exp_amount)
		Inventory.add_item(object_type.item, wood_amount + bonus)
		
		
		var hardwood_chance := get_hardwood_chance(player)
		
		if randf() <= hardwood_chance:
			var hardwood_amount := 1
			
			if is_sapling:
				hardwood_amount = randi_range(1, 2)
			elif not is_stump:
				hardwood_amount = randi_range(2, 4)
			
			Inventory.add_item(load("uid://y3j03h85o4mn"), hardwood_amount + bonus)

	if is_stump:
		queue_free()
		return

	is_stump = true
	var selected_tree: Node2D = tree_nodes[tree_type]

	for child in selected_tree.get_children():
		if child is TileMapLayer:
			child.visible = false
		if child.get_child_count() > 0:
			_hide_all_layers(child)

	if is_sapling:
		_show_layer_if_exists(selected_tree, "Sapling/Stump", true)
	else:
		_show_layer_if_exists(selected_tree, "Stump", true)

	health = 5.0

func get_hardwood_chance(player: Player) -> float:
	var axe_tier = player.currently_equipped.tier

	match axe_tier:
		0: return 0.00
		1: return 0.10
		2: return 0.20
		3: return 0.34
		4: return 0.50

	return 0.00


func on_season_changed(new_season: int) -> void:
	if is_stump:
		return
	
	var selected_tree: Node2D = tree_nodes[tree_type]
	if not selected_tree:
		return
	
	_hide_all_layers(selected_tree)
	
	var tree_prefix := "Sapling/" if is_sapling else ""
	
	match new_season:
		GameManager.Season.SPRING:
			_show_layer_if_exists(selected_tree, tree_prefix + "SpringTree")
			_show_layer_if_exists(selected_tree, tree_prefix + "SpringTree2", false)
		GameManager.Season.SUMMER:
			_show_layer_if_exists(selected_tree, tree_prefix + "SummerTree")
			_show_layer_if_exists(selected_tree, tree_prefix + "SummerTree2", false)
		GameManager.Season.FALL:
			_show_layer_if_exists(selected_tree, tree_prefix + "FallTree")
			_show_layer_if_exists(selected_tree, tree_prefix + "FallTree2", false)
		GameManager.Season.WINTER:
			_show_layer_if_exists(selected_tree, tree_prefix + "WinterTree")
			_show_layer_if_exists(selected_tree, tree_prefix + "WinterTree2", false)

func on_week_changed(new_week: int) -> void:
	if is_stump:
		return
	
	var selected_tree: Node2D = tree_nodes[tree_type]
	if not selected_tree:
		return
	
	_hide_all_layers(selected_tree)
	
	var tree_prefix := "Sapling/" if is_sapling else ""
	
	match GameManager.season:
		GameManager.Season.SPRING:
			_show_layer_if_exists(selected_tree, tree_prefix + "SpringTree", new_week <= 3)
			_show_layer_if_exists(selected_tree, tree_prefix + "SpringTree2", new_week == 4)
		
		GameManager.Season.SUMMER:
			if new_week == 1:
				_show_layer_if_exists(selected_tree, tree_prefix + "SpringTree2", randi() % 2 == 0)
				_show_layer_if_exists(selected_tree, tree_prefix + "SummerTree", randi() % 2 == 0)
			elif new_week in [2, 3]:
				_show_layer_if_exists(selected_tree, tree_prefix + "SummerTree", true)
				_show_layer_if_exists(selected_tree, tree_prefix + "SummerTree2", false)
			elif new_week == 4:
				_show_layer_if_exists(selected_tree, tree_prefix + "SummerTree", randi() % 2 == 0)
				_show_layer_if_exists(selected_tree, tree_prefix + "SummerTree2", randi() % 2 == 0)
		
		GameManager.Season.FALL:
			if new_week == 1:
				_show_layer_if_exists(selected_tree, tree_prefix + "SummerTree2", randi() % 2 == 0)
				_show_layer_if_exists(selected_tree, tree_prefix + "FallTree", randi() % 2 == 0)
			elif new_week in [2, 3]:
				_show_layer_if_exists(selected_tree, tree_prefix + "FallTree", randi() % 2 == 0)
				_show_layer_if_exists(selected_tree, tree_prefix + "FallTree2", randi() % 2 == 0)
			elif new_week == 4:
				_show_layer_if_exists(selected_tree, tree_prefix + "FallTree2", true)
				_show_layer_if_exists(selected_tree, tree_prefix + "FallTree", false)
		
		GameManager.Season.WINTER:
			_show_layer_if_exists(selected_tree, tree_prefix + "WinterTree", new_week != 4)
			_show_layer_if_exists(selected_tree, tree_prefix + "WinterTree2", new_week == 4)

func on_day_changed(new_day: int, new_day_of_week: int, new_week: int):
	if is_sapling and not is_stump:
		days_to_mature -= 1
		if days_to_mature <= 0:
			is_sapling = false
			on_season_changed(GameManager.season)
			on_week_changed(GameManager.week_number)

	if is_stump:
		var chance := .22
		if randf() < chance:
			is_sapling = true
			is_stump = false
			days_to_mature = 28
			
			health = 5.0
			
			if SummonManager and self in SummonManager.claimed_trees:
				SummonManager.claimed_trees.erase(self)
			
			var selected_tree: Node2D = tree_nodes[tree_type]
			if selected_tree:
				_hide_all_layers(selected_tree)
				on_season_changed(GameManager.season)
				on_week_changed(GameManager.week_number)
