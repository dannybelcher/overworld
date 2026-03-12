extends Node

var fish_data: Dictionary = {}

var rarity_weights = {
	"common": 60,
	"uncommon": 25,
	"rare": 12,
	"legendary": 3,
	"junk": 20
}

var current_fish

func _ready():
	load_fish_data()

func load_fish_data():
	var file_path = "res://animals/fishing/fish_data.json"
	
	if not FileAccess.file_exists(file_path):
		push_error("Fish data file not found: " + file_path)
		return
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var error = json.parse(json_string)
	
	if error == OK:
		fish_data = json.data
		#print("Fish data loaded successfully!")
	else:
		push_error("Failed to parse fish data JSON")

func get_random_fish(water_type: String) -> Dictionary:
	if not fish_data.has(water_type):
		push_error("Invalid water type: " + water_type)
		return {}
	
	var available_fish = fish_data[water_type]
	if available_fish.is_empty():
		push_error("No fish data for water type: " + water_type)
		return {}
	
	var weighted_fish = []
	for fish in available_fish:
		var fish_rarity = fish.get("rarity", "common")
		
		if fish.get("behavior", "").to_upper() == "JUNK":
			fish_rarity = "JUNK"
		
		var weight = rarity_weights.get(fish_rarity, 50)
		for i in range(weight):
			weighted_fish.append(fish)
	
	if not weighted_fish.size():
		push_error("No fish available in weighted list for water type: " + water_type)
		return {}
	
	var selected_fish = weighted_fish[randi() % weighted_fish.size()]
	current_fish = selected_fish
	return selected_fish.duplicate()

func convert_water_type_to_string(water_type_enum: int) -> String:
	match water_type_enum:
		0: return "lake"
		1: return "river"
		2: return "ocean"
		_: return "lake"
