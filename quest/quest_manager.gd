extends Node

signal update_quests(quests: Array[Quest])

@export var active_quests: Array[Quest]

func add_quest(quest: Quest):
	active_quests.append(quest)
	update_quests.emit(active_quests)

func register_enemy_kill(enemy_name: String) -> void:
	for quest in active_quests:
		if quest.required_enemies.has(enemy_name):
			_update_enemy_progress(quest, enemy_name)

func _update_enemy_progress(quest: Quest, enemy_name: String) -> void:
	if not quest.killed_enemies.has(enemy_name):
		quest.killed_enemies[enemy_name] = 0

	quest.killed_enemies[enemy_name] += 1

	var needed := quest.required_enemies[enemy_name]
	var current := quest.killed_enemies[enemy_name]

	if current >= needed:
		quest.killed_enemies[enemy_name] = needed

	print("Quest update:", quest.title, "-", enemy_name, current, "/", needed)
	update_quests.emit(active_quests)
	
	if current >= needed:
		print("Enemy objective complete:", enemy_name)

	check_quest_complete(quest)
	
func register_item_added(item: Item) -> void:
	for quest in active_quests:
		if quest.required_items.has(item):
			_update_item_progress(quest, item)

func _update_item_progress(quest: Quest, item: Item) -> void:
	if not quest.collected_items.has(item):
		quest.collected_items[item] = 0

	quest.collected_items[item] += 1

	var needed := quest.required_items[item]
	var current := quest.collected_items[item]

	if current >= needed:
		quest.collected_items[item] = needed
		
	print("Quest update:", quest.title, "-", item.name, current, "/", needed)
	update_quests.emit(active_quests)
	
	if current >= needed:
		print("Enemy objective complete:", item.name)

	check_quest_complete(quest)

func check_quest_complete(quest: Quest) -> void:
	for enemy_name in quest.required_enemies:
		var needed := quest.required_enemies[enemy_name]
		var current = quest.killed_enemies.get(enemy_name, 0)
		if current < needed:
			return

	for item in quest.required_items:
		var needed := quest.required_items[item]
		var current = quest.collected_items.get(item, 0)
		if current < needed:
			return
