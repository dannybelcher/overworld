extends Node
# -----------------------------
# Core data structures
# -----------------------------
var max_gifts_per_week: int = 2

# Constants
var MAX_HEARTS: int = 10
var POINTS_PER_HEART: int = 250
var DAILY_TALK_BONUS: int = 10
var BIRTHDAY_MULTIPLIER = 5

# Daily tracking
var current_day: String = ""
var current_npc

func _ready() -> void:
	DialogueManager.dialogue_ended.connect(on_end_dialogue)
	GameManager.day_changed.connect(on_day_changed)
	GameManager.week_changed.connect(on_week_changed)

func start_dialogue(npc_id: String) -> void:
	GameManager.set_is_paused(true)
	var npc_key = npc_id.to_lower()
	if npc_key == "":
		return

	current_npc = NPCManager.npcs[npc_key]
	var dialogue_res = load(current_npc.dialogue_resource)
	var start_title = "main"

	if not current_npc.has_met:
		start_title = "introduction"
	elif QuestManager.has_completed_quest_for_npc(current_npc.name):
		start_title = "quest"
	elif not current_npc.daily_talked:
		start_title = "daily_greeting"
	else:
		start_title = "main"

	DialogueManager.show_dialogue_balloon(dialogue_res, start_title, [], get_portrait_path())


func set_npc_flag(npc_id: String, flag: String, value: bool) -> void:
	var npc_key = npc_id.to_lower()
	if npc_key in NPCManager.npcs:
		# Ensure flags dictionary exists
		if not "flags" in NPCManager.npcs[npc_key]:
			NPCManager.npcs[npc_key]["flags"] = {}
		NPCManager.npcs[npc_key]["flags"][flag] = value

func has_npc_flag(npc_id: String, flag: String) -> bool:
	var npc_key = npc_id.to_lower()
	if npc_key in NPCManager.npcs:
		# Check if flags dictionary exists first
		if "flags" in NPCManager.npcs[npc_key]:
			return NPCManager.npcs[npc_key]["flags"].get(flag, false)
	return false


func give_gift(item: Item, npc_id: String) -> bool:
	var stats = (get_tree().get_first_node_in_group("player") as Player).stats

	if not item.giftable:
		return false
		
	var gift_pref_bonus = 0
	var npc_key = npc_id.to_lower()

	if npc_key == "":
		return false

	current_npc = NPCManager.npcs[npc_key]
	var dialogue_res = load(current_npc.dialogue_resource)
	var start_title = "gift_neutral"
	var prefs = current_npc.gift_preferences

	if item.name in prefs.loves:
		start_title = "gift_love"
		gift_pref_bonus = 50
		stats.build_resonance(7.5)
	elif item.name in prefs.likes:
		start_title = "gift_like"
		gift_pref_bonus = 25
		stats.build_resonance(5)
	elif item.name in prefs.neutral:
		start_title = "gift_neutral"
		gift_pref_bonus = 10
		stats.build_resonance(2)
	elif item.name in prefs.dislikes:
		start_title = "gift_dislike"
		gift_pref_bonus = -10
	elif item.name in prefs.hates:
		start_title = "gift_hate"
		gift_pref_bonus = -25
	else:
		start_title = "gift_neutral"
		gift_pref_bonus = 10

	if int(current_npc.birthday.day) == GameManager.day and \
			current_npc.birthday.season == GameManager.season and \
			not current_npc.gifted_today and\
			current_npc.has_met:
		DialogueManager.show_dialogue_balloon(dialogue_res, "gift_birthday", [], get_portrait_path())
		current_npc.gifted_today = true
		current_npc.relationship_level += gift_pref_bonus * BIRTHDAY_MULTIPLIER
		return true

	if not current_npc.gifted_today and\
			current_npc.gifts_this_week < max_gifts_per_week and\
			current_npc.has_met:
		DialogueManager.show_dialogue_balloon(dialogue_res, start_title, [], get_portrait_path())
		current_npc.gifts_this_week += 1
		current_npc.gifted_today = true
		current_npc.relationship_level += gift_pref_bonus
		return true

	return false

func get_portrait_path(mood: String = "neutral"):
	return load("res://dialogue/portraits/" + current_npc["name"].to_lower() + "/" + mood + ".png")

func set_portrait(mood: String = "neutral"):
	get_tree().get_first_node_in_group("portrait").texture = get_portrait_path(mood)
	
func on_end_dialogue(resource: DialogueResource) -> void:
	GameManager.set_is_paused(false)
	current_npc = {}

func on_day_changed(new_day: int, new_day_of_week: int, new_week: int):
	for npc_id in NPCManager.npcs.keys():
		NPCManager.npcs[npc_id].daily_talked = false
		NPCManager.npcs[npc_id].gifted_today = false

func on_week_changed(week: int):
	for npc_id in NPCManager.npcs.keys():
		NPCManager.npcs[npc_id].gifts_this_week = 0
