extends AudioStreamPlayer

var music: Dictionary = {
	"Beach": preload("uid://cml3r58jev4kp"),
	"Cliffs": preload("uid://cdguu38b0v2bl"),
	"CliffPath": preload("uid://cdguu38b0v2bl"),
	"Farm": preload("uid://cml3r58jev4kp"),
	"Forest": preload("uid://e18umplk64cp"),
	"DarkForest": preload("uid://e18umplk64cp"),
	"TownPath": preload("uid://cdguu38b0v2bl"),
	"Town": preload("uid://cdguu38b0v2bl"),
	"Guild": preload("uid://caq0r0hfdbbjs"),
}

var fade_duration: float = 1.0
var is_transitioning: bool = false

func _ready():
	stream = music["Beach"]
	volume_db = 0
	play()
	AreaManager.changed_area.connect(on_area_changed)

func on_area_changed(new_area: String) -> void:
	if not music.has(new_area):
		return
	if stream == music[new_area]:
		return
	
	if is_transitioning:
		return
	
	change_music(music[new_area])

func change_music(new_stream: AudioStream) -> void:
	is_transitioning = true
	
	var tween = create_tween()
	tween.tween_property(self, "volume_db", -80, fade_duration)
	await tween.finished
	
	stop()
	stream = new_stream
	play()
	
	tween = create_tween()
	tween.tween_property(self, "volume_db", 0, fade_duration)
	await tween.finished
	
	is_transitioning = false
