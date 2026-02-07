extends Node

signal update_quests(quests: Array[Quest])

@export var active_quests: Array[Quest] = []
var active_quest: Quest
var stats: Stats

func _ready() -> void:
	if Inventory.has_signal("inventory_changed"):
		Inventory.inventory_changed.connect(_on_inventory_changed)
	stats = (get_tree().get_first_node_in_group("player") as Player).stats

func add_quest(quest: Quest) -> void:
	if active_quests.has(quest):
		return

	if quest.collected_items == null:
		quest.collected_items = {}
	if quest.killed_enemies == null:
		quest.killed_enemies = {}

	active_quests.append(quest)

	_sync_items_from_inventory(quest)

	update_quests.emit(active_quests)

func _on_inventory_changed() -> void:
	for quest in active_quests:
		_sync_items_from_inventory(quest)

	update_quests.emit(active_quests)

func _sync_items_from_inventory(quest: Quest) -> void:
	for item in quest.required_items:
		var needed = quest.required_items[item]
		var owned = Inventory.get_item_count(item)

		quest.collected_items[item] = clamp(owned, 0, needed)

	check_quest_complete(quest)
	
func register_enemy_kill(enemy_name: String) -> void:
	for quest in active_quests:
		if quest.required_enemies.has(enemy_name):
			_update_enemy_progress(quest, enemy_name)

func _update_enemy_progress(quest: Quest, enemy_name: String) -> void:
	if not quest.killed_enemies.has(enemy_name):
		quest.killed_enemies[enemy_name] = 0

	var needed := quest.required_enemies[enemy_name]
	var current := quest.killed_enemies[enemy_name]

	current = min(current + 1, needed)
	quest.killed_enemies[enemy_name] = current

	print("Quest update:", quest.title, "-", enemy_name, current, "/", needed)

	update_quests.emit(active_quests)

	if current >= needed:
		print("Enemy objective complete:", enemy_name)

	check_quest_complete(quest)

func check_quest_complete(quest: Quest) -> bool:
	for enemy_name in quest.required_enemies:
		var needed := quest.required_enemies[enemy_name]
		var current = quest.killed_enemies.get(enemy_name, 0)
		if current < needed:
			return false

	for item in quest.required_items:
		var needed := quest.required_items[item]
		var current = quest.collected_items.get(item, 0)
		if current < needed:
			return false

	print("QUEST COMPLETED:", quest.title)
	return true
	
func get_completed_quest_for_npc(npc: String) -> Quest:
	for quest in active_quests:
		if quest.giver == npc and check_quest_complete(quest):
			active_quest = quest
			return quest
	return null

func has_completed_quest_for_npc(npc_id: String) -> bool:
	return get_completed_quest_for_npc(npc_id) != null

func turn_in_active_quest():
	Inventory.add_gold(active_quest.reward_gold)
	
	for item in active_quest.required_items:
		Inventory.remove_item(item, active_quest.required_items[item])
		
	for item in active_quest.reward_items:
		Inventory.add_item(item, active_quest.reward_items[item])
		
	active_quests.remove_at(active_quests.find(active_quest))
	active_quest = null
	update_quests.emit(active_quests)
	stats.build_resonance(7.5)
