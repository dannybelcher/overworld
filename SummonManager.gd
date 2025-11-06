extends Node

var current_summons: Array[BaseEntity]
var selected_summon: Summon

func dismiss_selected_summon():
	current_summons.erase(selected_summon)
	selected_summon.queue_free()
	selected_summon = null
