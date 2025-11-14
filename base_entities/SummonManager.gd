extends Node

var current_summons: Array[Summon]
var selected_summon: Summon
var claimed_trees: Array = []
var claimed_ores: Array = []
var claimed_livestock: Array = []
var claimed_waters: Array = []
var has_follower := false
func _ready() -> void:
	pass
	#GameManager.day_changed.connect(on_day_changed)
	
func dismiss_selected_summon():
	current_summons.erase(selected_summon)
	selected_summon.queue_free()
	selected_summon = null

func on_day_changed(new_day: int, new_day_of_week: int, new_week: int):
	for s in current_summons:
		current_summons.erase(s)
		s.queue_free()

func follow():
	has_follower = true
	if selected_summon is WispSummon:
		selected_summon.is_follower = true

func unfollow():
	has_follower = false
	if selected_summon is WispSummon:
		selected_summon.is_follower = false
