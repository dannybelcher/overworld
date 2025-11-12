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
		if not water or not is_instance_valid(water):
			continue
		if not water.is_fishable:
			continue

		var distance = global_position.distance_to(water.get_fishing_position())
		if distance < closest_distance:
			closest_distance = distance
			closest_water = water

	if closest_water:
		if claim_water(closest_water):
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
		
		if _current_fish != null and not _current_fish.is_empty():
			pass
		else:
			_current_fish = null
		
		_current_task = "reeling_fish"
		_action_timer = reeling_time
		if animation_tree and playback:
			playback.travel("ReelState")

func handle_reeling_fish(delta: float):
	_action_timer -= delta
	if _action_timer <= 0.0:
		if _current_fish != null and not _current_fish.is_empty():
			var path = "res://inventory/items/fish/" + _current_fish["name"].to_lower() + ".tres"
			Inventory.add_item(load(path))
		
		release_water()
		_current_fish = null
		start_delay()

func get_random_fish(water_type: int):
	if _fish_data.is_empty():
		return null

	var key = ""
	match water_type:
		Water.WaterType.LAKE: key = "lake"
		Water.WaterType.RIVER: key = "river"
		Water.WaterType.OCEAN: key = "ocean"
		_: return null

	if not _fish_data.has(key):
		return null

	var available_fish = []
	for fish in _fish_data[key]:
		if not _is_fish_available(fish):
			continue
		available_fish.append(fish)

	if available_fish.size() == 0:
		return null
	
	return available_fish.pick_random()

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

	var in_season = fish["seasons"].is_empty() or current_season in fish["seasons"]
	var in_weather = fish["weather"].is_empty() or current_weather in fish["weather"]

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

	var total_minutes = hour * 60 + minute
	return float(total_minutes) / (24.0 * 60.0)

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
