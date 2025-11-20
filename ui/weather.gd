extends CanvasLayer

@onready var rain_particles: GPUParticles2D = $RainParticles
@onready var storm_particles: GPUParticles2D = $StormParticles
@onready var snow_particles: GPUParticles2D = $SnowParticles
@onready var blizzard_particles: GPUParticles2D = $BlizzardParticles

var weather_particles = {}

func _ready():
	await get_tree().process_frame
	GameManager.weather_changed.connect(_on_weather_changed)
	
	weather_particles = {
		GameManager.Weather.RAIN: rain_particles,
		GameManager.Weather.STORM: storm_particles,
		GameManager.Weather.SNOW: snow_particles,
		GameManager.Weather.BLIZZARD: blizzard_particles,
	}
	
	_on_weather_changed(GameManager.weather)

func _process(delta):
	if AreaManager.current_area:
		visible = AreaManager.current_area.is_in_group("overworld")

func _on_weather_changed(weather: int):
	for p in weather_particles.values():
		p.emitting = false
		p.visible = false

	if weather_particles.has(weather):
		var p = weather_particles[weather]
		p.visible = true
		p.emitting = true
