extends Summon
class_name FisherSummon

@export var fishing_range: float = 64.0
@export var cast_time: float = 2.0
@export var reeling_time: float = 3.0
@export var delay_after_catch: float = 1.5
@export var fish_data_path: String = "res://animals/fishing/fish_data.json"

var _target_water: Water = null
var _fish_data = {}
var _current_fish = null
var _action_timer: float = 0.0

const RARITY_WEIGHTS = {
	Tier.ONE: {
		"common": 70,
		"uncommon": 20,
		"rare": 8,
		"legendary": 2,
		"junk": 30
	},
	Tier.TWO: {
		"common": 60,
		"uncommon": 30,
		"rare": 15,
		"legendary": 5,
		"junk": 20
	},
	Tier.THREE: {
		"common": 50,
		"uncommon": 35,
		"rare": 25,
		"legendary": 10,
		"junk": 10
	}
}

func entity_ready():
	super.entity_ready()
	load_fish_data()

func load_fish_data():
	if FileAccess.file_exists(fish_data_path):
		var file = FileAccess.open(fish_data_path, FileAccess.READ)
		var json_text = file.get_as_text()
		file.close()
		var parsed = JSON.parse_string(json_text)
		if parsed:
			_fish_data = parsed
		else:
			push_error("[FisherSummon] Failed to parse fish data JSON")

func find_task():
	var closest_water: Water = null
	var closest_distance := INF
	var water_nodes = get_tree().get_nodes_in_group("fishable_water")
	
	for water in water_nodes:
		if not water or not is_instance_valid(water) or not water.is_fishable:
			continue
		var distance = global_position.distance_to(water.get_fishing_position())
		if distance < closest_distance:
			closest_distance = distance
			closest_water = water

	if closest_water and claim_water(closest_water):
		_current_task = "moving_to_water"

func handle_task(delta: float):
	match _current_task:
		"moving_to_water":
			handle_moving_to_water(delta)
		"casting_line":
			handle_casting_line(delta)
		"reeling_fish":
			handle_reeling_fish(delta)

func handle_moving_to_water(delta: float):
	if not _target_water or not is_instance_valid(_target_water):
		release_water()
		start_delay()
		return

	if nav_agent.is_navigation_finished():
		nav_agent.target_position = _target_water.get_fishing_position()

	var next_pos = nav_agent.get_next_path_position()
	var direction = (next_pos - global_position).normalized()
	update_blend_position(direction)
	move_along_path(delta)

	_current_task = "casting_line"
	_action_timer = cast_time
	update_blend_position((_target_water.get_fishing_position() - global_position).normalized())
	if animation_tree and playback:
		playback.travel("CastState")

func handle_casting_line(delta: float):
	if not _target_water or not is_instance_valid(_target_water):
		start_delay()
		_current_task = "idle"
		return

	_action_timer -= delta
	if _action_timer <= 0.0:
		_current_fish = get_random_fish(_target_water.water_type)
		_current_task = "reeling_fish"
		_action_timer = reeling_time
		if animation_tree and playback:
			playback.travel("ReelState")

func handle_reeling_fish(delta: float):
	_action_timer -= delta
	if _action_timer <= 0.0:
		if _current_fish != null:
			var path = "res://inventory/items/fish/" + _current_fish["name"].to_lower() + ".tres"
			Inventory.add_item(load(path))
		release_water()
		_current_fish = null
		start_delay()

func get_random_fish(water_type_enum: int):
	var key = convert_water_type_to_string(water_type_enum)
	if not _fish_data.has(key):
		return null

	var available_fish = []
	for fish in _fish_data[key]:
		if _is_fish_available(fish):
			available_fish.append(fish)

	if available_fish.size() == 0:
		return null

	var tier_weights = RARITY_WEIGHTS.get(tier, RARITY_WEIGHTS[Tier.ONE])
	var weighted_fish = []
	
	for fish in available_fish:
		var fish_rarity = fish.get("rarity", "common")
		var weight = tier_weights.get(fish_rarity, 50)
		for i in range(weight):
			weighted_fish.append(fish)

	return weighted_fish[randi() % weighted_fish.size()]

func _is_fish_available(fish: Dictionary) -> bool:
	if not fish.has("time_range") or not fish.has("seasons") or not fish.has("weather"):
		return false

	var current_season = GameManager.season
	var current_weather = GameManager.weather
	var current_time = GameManager.float_time

	var start_time = _time_to_normalized(fish["time_range"][0])
	var end_time = _time_to_normalized(fish["time_range"][1])

	var in_time_range = (
		(start_time <= end_time and current_time >= start_time and current_time <= end_time)
		or (start_time > end_time and (current_time >= start_time or current_time <= end_time))
	)

	var seasons_int = []
	for s in fish["seasons"]:
		seasons_int.append(int(s))
	
	var weather_int = []
	for w in fish["weather"]:
		weather_int.append(int(w))

	var in_season = seasons_int.is_empty() or current_season in seasons_int
	var in_weather = weather_int.is_empty() or current_weather in weather_int

	return in_time_range and in_season and in_weather
	
func _time_to_normalized(time_str: String) -> float:
	var parts = time_str.split(" ")
	var hm = parts[0].split(":")
	var hour = int(hm[0])
	var minute = int(hm[1])
	var is_pm = parts.size() > 1 and parts[1] == "PM"

	if is_pm and hour < 12:
		hour += 12
	elif not is_pm and hour == 12:
		hour = 0

	return float(hour * 60 + minute) / (24.0 * 60.0)

func convert_water_type_to_string(water_type_enum: int) -> String:
	match water_type_enum:
		Water.WaterType.LAKE: return "lake"
		Water.WaterType.RIVER: return "river"
		Water.WaterType.OCEAN: return "ocean"
		_: return "lake"

func claim_water(water: Water) -> bool:
	if not water:
		return false
	if not water.has_meta("targeted_by"):
		water.set_meta("targeted_by", null)
	if water.get_meta("targeted_by") != null:
		return false
	water.set_meta("targeted_by", self)
	_target_water = water
	nav_agent.target_position = water.get_fishing_position()
	return true

func release_water():
	if _target_water and is_instance_valid(_target_water):
		if _target_water.has_meta("targeted_by") and _target_water.get_meta("targeted_by") == self:
			_target_water.set_meta("targeted_by", null)
	_target_water = null

func update_blend_position(direction_vector: Vector2) -> void:
	if animation_tree:
		animation_tree.set("parameters/Idle/blend_position", direction_vector)
		animation_tree.set("parameters/Walk/blend_position", direction_vector)
		animation_tree.set("parameters/CastState/blend_position", direction_vector)
		animation_tree.set("parameters/ReelState/blend_position", direction_vector)
