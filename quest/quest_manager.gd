extends Node

signal update_quests(quests: Array[Quest])

@export var active_quests: Array[Quest]

func add_quest(quest: Quest):
	active_quests.append(quest)
	update_quests.emit(active_quests)
