extends Node

var npcs: Dictionary = {}
var path = ""

var initialized := false

func initialize() -> void:
	if initialized:
		return
	initialized = true
	path = "res://save_data" + str(GameManager.save_number) + "/character_data.json"

	load_npc_data(path)
	GameManager.save_game.connect(save_npc_data)

func load_npc_data(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		push_error("Failed to open NPC JSON: %s" % path)
		return

	var json = JSON.new()
	var parse_result = json.parse(file.get_as_text())
	file.close()

	if parse_result != OK:
		push_error("Failed to parse NPC JSON: Error at line %d: %s" % [json.error_line, json.error_string])
		return

	var raw_data = json.data
	print("Loaded NPC data: ", raw_data.keys())

	for npc_id in raw_data.keys():
		var npc_data = raw_data[npc_id]
		npcs[npc_id] = {
			"name": npc_data.get("name", npc_id.capitalize()),
			"relationship_level": npc_data.get("relationship_level", 0),
			"hearts": 0,
			"has_met": npc_data.get("has_met", false),
			"is_marriageable": npc_data.get("is_marriageable", false),
			"is_married": npc_data.get("is_married", false),
			"has_bouquet": npc_data.get("has_bouquet", false),
			"birthday": npc_data.get("birthday", {}),
			"gift_preferences": npc_data.get("gift_preferences", {}),
			"events": npc_data.get("events", {}),
			"dialogue_resource": npc_data.get("dialogue_resource", "res://dialogue/%s.dialogue" % npc_id),
			"daily_talked": false,
			"gifted_today": npc_data.get("gifted_today", false),
			"gifts_this_week": 0,
			"flags": npc_data.get("flags", {}),
			"mood": npc_data.get("mood", {"current":"neutral","length":0}),
			"social_tags": npc_data.get("social_tags", {}),
			"relationships": npc_data.get("relationships", {"rivals":[],"family":[],"friends":[]}),
			"schedule": npc_data.get("schedule", {})
		}

	print("NPCs loaded: ", npcs.keys())

func save_npc_data() -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file:
		push_error("Failed to open NPC JSON for writing: %s" % path)
		return

	var json_text = JSON.stringify(npcs, "\t")
	file.store_string(json_text)
	file.close()
	print("NPC data saved to: ", path)

# Helper functions for accessing NPC data
func get_npc(npc_id: String) -> Dictionary:
	if npcs.has(npc_id):
		return npcs[npc_id]
	else:
		push_error("NPC not found: " + npc_id)
		return {}

func npc_exists(npc_id: String) -> bool:
	return npcs.has(npc_id)

func get_all_npc_ids() -> Array:
	return npcs.keys()

func get_npcs_by_faction(faction: String) -> Array:
	var result = []
	for npc_id in npcs.keys():
		var npc = npcs[npc_id]
		if npc.has("social_tags") and npc.social_tags.has("factions"):
			if faction in npc.social_tags.factions:
				result.append(npc_id)
	return result

func get_npcs_by_role(role: String) -> Array:
	var result = []
	for npc_id in npcs.keys():
		var npc = npcs[npc_id]
		if npc.has("social_tags") and npc.social_tags.has("roles"):
			if role in npc.social_tags.roles:
				result.append(npc_id)
	return result

func get_marriageable_npcs() -> Array:
	var result = []
	for npc_id in npcs.keys():
		if npcs[npc_id].get("is_marriageable", false):
			result.append(npc_id)
	return result
