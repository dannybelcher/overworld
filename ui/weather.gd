extends CanvasLayer

@onready var weather_rect: TextureRect = $WeatherRect

@export var rain_text: Texture2D
@export var snow_text: Texture2D
@export var blizzard_text: Texture2D
@export var storm_text: Texture2D
@export var wind_text: Texture2D
@export var sun_text: Texture2D

var weather_scroll_speeds = {
	GameManager.Weather.RAIN: Vector2(50, -50),
	GameManager.Weather.SNOW: Vector2(25, -25),
	GameManager.Weather.STORM: Vector2(80, -200),
	GameManager.Weather.WIND: Vector2(50, -10),
	GameManager.Weather.BLIZZARD: Vector2(80, -200),
	GameManager.Weather.SUN: Vector2(0, 0),
}

var weather_textures = {}

func _ready():
	await get_tree().process_frame
	GameManager.weather_changed.connect(_on_weather_changed)

	weather_rect.material = weather_rect.material.duplicate()

	weather_textures = {
		GameManager.Weather.RAIN: rain_text,
		GameManager.Weather.SNOW: snow_text,
		GameManager.Weather.STORM: storm_text,
		GameManager.Weather.WIND: wind_text,
		GameManager.Weather.BLIZZARD: blizzard_text,
		GameManager.Weather.SUN: sun_text
	}
	
	_on_weather_changed(GameManager.weather)
	
func _process(delta):
	weather_rect.visible = AreaManager.current_area.is_in_group("overworld")
		
func _on_weather_changed(weather: int):
	weather_rect.visible = true

	if weather_textures.has(weather):
		weather_rect.texture = weather_textures[weather]

	if weather_scroll_speeds.has(weather):
		weather_rect.material.set("shader_param/scroll_speed", weather_scroll_speeds[weather])
