extends Node2D

signal season_changed(new_season: int)
signal music_mode_changed(new_mode: int)
signal weather_changed(new_weather: int)
signal week_changed(new_week: int)
signal day_changed(new_day: int, new_day_of_week: int, new_week: int)
signal save_game()

enum Season { SPRING, SUMMER, FALL, WINTER }
var season: int = Season.SPRING
var day: int = 1
var week_number: int = 1

enum DayOfWeek { SUNDAY, MONDAY, TUESDAY, WEDNESDAY, THURSDAY, FRIDAY, SATURDAY }
var day_of_week: DayOfWeek = DayOfWeek.SUNDAY
var time: String = ""
var float_time: float = 0

enum Weather { SUN, RAIN, SNOW, WIND, STORM, BLIZZARD }
var weather: Weather = Weather.SUN

enum MoonPhase { NEW, WAXING, FULL, WANING }
var moon_phase: MoonPhase = MoonPhase.NEW

enum StarPhase { NEUTRAL, WATER, FIRE, ICE, NATURE, LIGHTNING }
var star_phase: StarPhase = StarPhase.NEUTRAL

var season_precip_chance := {
	Season.SPRING: 0.15,
	Season.SUMMER: 0.20,
	Season.FALL:   0.15,
	Season.WINTER: 0.20,
}

var season_storm_chance := {
	Season.SPRING: 0.15,
	Season.SUMMER: 0.20,
	Season.FALL:   0.20,
	Season.WINTER: 0.15,
}

var season_wind_chance:= {
	Season.SPRING: 0.25,
	Season.SUMMER: 0.20,
	Season.FALL:   0.25,
	Season.WINTER: 0.20,
}

enum MusicMode { MAJOR, MINOR }
var music_mode: int = MusicMode.MAJOR

enum Element { NORMAL, WATER, FIRE, ICE, NATURE, LIGHTNING }
enum Tier { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }
enum Quality {BRONZE, SILVER, GOLD, PLATINUM }
const QUALITY_COLORS = {
	Quality.BRONZE: Color(0.8, 0.5, 0.2),
	Quality.SILVER: Color(0.7, 0.7, 0.7),
	Quality.GOLD: Color(1.0, 0.84, 0.0),
	Quality.PLATINUM: Color(0.9, 0.9, 1.0),
}
var normal_color = Color.BEIGE
var water_color = Color.SKY_BLUE
var earth_color = Color.ROSY_BROWN
var air_color = Color.LIGHT_GRAY
var fire_color = Color.ORANGE_RED
var major_color = Color.GOLD
var minor_color = Color.MEDIUM_PURPLE
var surge_color = Color.WHITE_SMOKE

var player_name: String
var player_skin_tone: Color
var player_race: Stats.Race

var is_paused: bool = false
var save_number = 0
var save_path = ""
var pending_player_stats = null

enum SkinTone {
	HUMAN_TONE_1,
	HUMAN_TONE_2,
	HUMAN_TONE_3,
	HUMAN_TONE_4,

	ELF_TONE_1,
	ELF_TONE_2,
	ELF_TONE_3,
	ELF_TONE_4,

	FROSTKIN_TONE_1,
	FROSTKIN_TONE_2,
	FROSTKIN_TONE_3,
	FROSTKIN_TONE_4,

	MER_TONE_1,
	MER_TONE_2,
	MER_TONE_3,
	MER_TONE_4,

	DURN_TONE_1,
	DURN_TONE_2,
	DURN_TONE_3,
	DURN_TONE_4
}

const SKIN_TONES: Array[Color] = [
	# Human
	Color("#f5d6c6"),
	Color("#d2a679"),
	Color("#8d5524"),
	Color("#5c4033"),

	# ELF
	Color("#f8b79f"),
	Color("#f4947a"),
	Color("#f17256"),
	Color("#d95a3f"),

	# FROSTKIN
	Color("#b5e3f6"),
	Color("#89c3f9"),
	Color("#6a8ee8"),
	Color("#7b7ed9"),

	# MER
	Color("#d5e7a0"),
	Color("#9ed9a0"),
	Color("#6cc4a0"),
	Color("#3ba58c"),

	# DURN
	Color("#b0a89d"),
	Color("#8f867d"),
	Color("#6f675f"),
	Color("#625c56")
]

var active_favor: Stats.Skill = -1

var initialized := false
	
func initialize() -> void:
	if initialized:
		return
	initialized = true
	save_path = "res://save_data" + str(save_number) + "/game_data.json"
	if not load_from_json():
		set_season(Season.SPRING)
		set_music_mode(MusicMode.MAJOR)
		set_weather(Weather.SUN)
		emit_signal("day_changed", day, day_of_week, week_number)

func save_to_json():
	var player = get_tree().get_first_node_in_group("player")
	var player_stats_data = {}

	if player and player.stats:
		player_stats_data = {
			"max_health": player.stats.max_health,
			"health": player.stats.health,
			"resonance": player.stats.resonance,
			"max_resonance": player.stats.max_resonance,
			"stamina": player.stats.stamina,
			"max_stamina": player.stats.max_stamina,
			"souls": player.stats.souls,
			"max_souls": player.stats.max_souls,
			"race": int(player.stats.race),
			"levels": player.stats.levels,
			"experience": player.stats.experience,
			
		}

	var save_data = {
		"season": season,
		"day": day,
		"weather": weather,
		"music_mode": music_mode,
		"player_name": player_name,
		"player_race": player_race,
		"player_skin_tone": player_skin_tone.to_html(),
		"player_stats": player_stats_data
	}

	var json_string = JSON.stringify(save_data, "\t")
	var file = FileAccess.open(save_path, FileAccess.WRITE)

	if file:
		file.store_string(json_string)
		file.close()
		
	emit_signal("save_game")

func load_from_json():
	if not FileAccess.file_exists(save_path):
		return false

	var file := FileAccess.open(save_path, FileAccess.READ)
	if not file:
		return false

	var json_string := file.get_as_text()
	file.close()

	var json := JSON.new()
	var parse_result := json.parse(json_string)
	if parse_result != OK:
		return false

	var save_data = json.data

	player_skin_tone = Color(save_data.get("player_skin_tone", player_skin_tone))
	player_race = save_data.get("player_race", player_race)
	player_name = save_data.get("player_name", player_name)

	season = save_data.get("season", season)
	day = save_data.get("day", day)
	weather = save_data.get("weather", weather)
	music_mode = save_data.get("music_mode", music_mode)
	day_of_week = (day - 1) % DayOfWeek.size()
	week_number = int((day - 1) / 7) + 1

	emit_signal("season_changed", season)
	emit_signal("music_mode_changed", music_mode)
	emit_signal("weather_changed", weather)
	emit_signal("week_changed", week_number)
	emit_signal("day_changed", day, day_of_week, week_number)

	if save_data.has("player_stats"):
		pending_player_stats = save_data["player_stats"]
	else:
		pending_player_stats = null

	return true

func set_season(i: int):
	season = i
	day = 1
	week_number = 1
	day_of_week = DayOfWeek.SUNDAY
	emit_signal("season_changed", season)

func set_music_mode(i: int):
	music_mode = i
	emit_signal("music_mode_changed", music_mode)

func set_weather(i: int):
	weather = i
	emit_signal("weather_changed", weather)

func try_switch_music_mode() -> bool:
	var player = get_tree().get_first_node_in_group("player")
	if not player or not player.stats:
		return false
	
	if player.stats.resonance >= player.stats.mode_switch_cost:
		set_music_mode((music_mode + 1) % MusicMode.size())
		player.stats.set_resonance(player.stats.resonance - player.stats.mode_switch_cost)
		return true
	return false
	
func advance_day():
	day += 1
	
	if day > 28:
		day = 1
		season = (season + 1) % Season.size()
		emit_signal("season_changed", season)
	
	day_of_week = (day - 1) % DayOfWeek.size()
	var new_week_number = int((day - 1) / 7) + 1
	
	if new_week_number != week_number:
		week_number = new_week_number
		emit_signal("week_changed", week_number)
	
	emit_signal("day_changed", day, day_of_week, week_number)
	
	var precip_chance = season_precip_chance.get(season, 0.1)
	var storm_chance = season_storm_chance.get(season, 0.1)
	var wind_chance = season_wind_chance.get(season, 0.1)
	
	if randf() < precip_chance:
		if season == Season.WINTER:
			if randf() < storm_chance:
				set_weather(Weather.BLIZZARD)
			else:
				set_weather(Weather.SNOW)
		else:
			if randf() < storm_chance:
				set_weather(Weather.STORM)
			else:
				set_weather(Weather.RAIN)
	else:
		if randf() < wind_chance:
			set_weather(Weather.WIND)
		else:
			set_weather(Weather.SUN)
			
	save_to_json()

func set_is_paused(is_paused: bool):
	GameManager.is_paused = is_paused

func parse_time_string(time_str: String) -> int:
	var parts = time_str.split(" ")
	if parts.size() != 2:
		push_error("Invalid time string: " + time_str)
		return 0

	var hm = parts[0].split(":")
	var hours = int(hm[0])
	var minutes = int(hm[1])
	var period = parts[1].to_upper()

	if period == "PM" and hours < 12:
		hours += 12
	elif period == "AM" and hours == 12:
		hours = 0

	return hours * 60 + minutes

func _unhandled_input(event: InputEvent):
	if Inventory.initialized and AreaManager.initialized:
		if event.is_action_pressed("change_season"):
			Inventory.add_gold(100)
			set_season((season + 1) % Season.size())
		if event.is_action_pressed("switch_mode"):
			try_switch_music_mode()
		if event.is_action_pressed("save_game"):
			save_to_json()
		if event.is_action_pressed("toggle_inventory"):
			var player = get_tree().get_first_node_in_group("player")
			player.stats.add_souls(10)
			if ShopSystem.mode != ShopSystem.MODE.ON and ContainerManager.mode != ContainerManager.MODE.ON:
				Inventory.toggle()

func apply_pending_player_stats():
	var player = get_tree().get_first_node_in_group("player")
	if not player or not player.stats:
		return

	player.stats.race = player_race

	if pending_player_stats == null:
		player.stats.max_health = 100
		player.stats.health = 100
		player.stats.max_resonance = 100
		player.stats.resonance = 100
		player.stats.max_stamina = 100
		player.stats.stamina = 100
		player.stats.max_souls = 100
		player.stats.souls = 0
		player.stats.calculate_combat_stats()
		return

	var pstats = pending_player_stats

	player.stats.max_health = int(pstats.get("max_health", player.stats.max_health))
	player.stats.max_resonance = int(pstats.get("max_resonance", player.stats.max_resonance))

	var saved_max_stamina = pstats.get("max_stamina", player.stats.max_stamina)
	player.stats.max_stamina = int(saved_max_stamina)

	player.stats.max_souls = int(pstats.get("max_souls", player.stats.max_souls))

	player.stats.health = clampi(int(pstats.get("health", player.stats.health)), 0, player.stats.max_health)
	player.stats.resonance = clampi(int(pstats.get("resonance", player.stats.resonance)), 0, player.stats.max_resonance)
	player.stats.stamina = clampi(int(pstats.get("stamina", player.stats.stamina)), 0, player.stats.max_stamina)
	player.stats.souls = clampi(int(pstats.get("souls", player.stats.souls)), 0, player.stats.max_souls)

	var saved_levels = pstats.get("levels", {})
	var saved_experience = pstats.get("experience", {})

	for k in saved_levels.keys():
		var key_int = int(k)
		if player.stats.levels.has(key_int):
			player.stats.levels[key_int] = int(saved_levels[k])

	for k in saved_experience.keys():
		var key_int = int(k)
		if player.stats.experience.has(key_int):
			player.stats.experience[key_int] = saved_experience[k]

	player.stats.calculate_combat_stats()
	pending_player_stats = null
