extends Control

@onready var canvas_modulate: CanvasModulate = $CanvasModulate
@onready var time_label: Label = %TimeLabel
@onready var date_label: Label = %DateLabel

enum StartPhase { DAY, NIGHT, DAWN, DUSK }
@export var start_phase: StartPhase = StartPhase.DAY
@export var cycle_length: float = 30.0
@export var use_24hr_time: bool = false
@export var stop_time: bool = false

var time: float = 0.0
var clock_time: float = 0.0
var str_time: String = "" 
var last_displayed_minutes: int = -1
var day_tracked: int = 0

var day_color   = Color(1.0, 1.0, 1.0)
var dawn_orange = Color(1.0, 0.65, 0.5)
var dusk_orange = Color(1.0, 0.55, 0.5)
var night_color = Color(0.45, 0.45, 0.05)

var dawn_start  = 0.25
var day_start   = 0.375
var dusk_start  = 0.75
var night_start = 0.875

var triggered_sleep: bool = false

func _ready() -> void:
	match start_phase:
		StartPhase.DAY:
			time = day_start
		StartPhase.NIGHT:
			time = night_start
		StartPhase.DAWN:
			time = dawn_start
		StartPhase.DUSK:
			time = dusk_start

	clock_time = time * cycle_length
	update_clock_display(true)
	day_tracked = 0


func smooth_ease(t: float) -> float:
	return t * t * (3.0 - 2.0 * t)


func update_clock_display(force: bool = false) -> void:
	var total_hours = (clock_time / cycle_length) * 24.0
	total_hours = fmod(total_hours, 24.0)
	var hours = int(total_hours)
	var minutes = int(round((total_hours - hours) * 60.0))

	if minutes >= 60:
		minutes = 0
		hours = (hours + 1) % 24

	if hours == 2 and minutes == 0 and not triggered_sleep:
		triggered_sleep = true
		stop_time = true

		time = 2.0 / 24.0
		clock_time = time * cycle_length
		update_clock_display(true)

		var player = get_tree().get_first_node_in_group("player")
		if player and player.has_method("sleep_no_bed"):
			player.sleep_no_bed()

	var current_slot = int(minutes / 10)
	var last_slot = int(last_displayed_minutes / 10)

	if not force and current_slot == last_slot:
		return

	last_displayed_minutes = minutes

	if use_24hr_time:
		str_time = str(hours).pad_zeros(2) + ":" + str(minutes).pad_zeros(2)
	else:
		var period = "AM"
		var display_hour = hours
		if hours >= 12:
			period = "PM"
		if hours == 0:
			display_hour = 12
		elif hours > 12:
			display_hour = hours - 12
		str_time = str(display_hour) + ":" + str(minutes).pad_zeros(2) + " " + period

	GameManager.time = str_time
	GameManager.float_time = time


func _process(delta: float) -> void:
	if GameManager.is_paused:
		return

	var player = get_tree().get_first_node_in_group("player")
	if player and player.stats:
		player.stats.update_effects(delta)
		
	if not stop_time:
		time += delta / cycle_length

	if time >= 1.0:
		time = fmod(time, 1.0)
		#_advance_day()

	clock_time = time * cycle_length

	if time < dawn_start:
		canvas_modulate.color = night_color
	elif time < day_start:
		var f = smooth_ease((time - dawn_start) / (day_start - dawn_start))
		if f < 0.5:
			canvas_modulate.color = night_color.lerp(dawn_orange, f / 0.5)
		else:
			canvas_modulate.color = dawn_orange.lerp(day_color, (f - 0.5) / 0.5)
	elif time < dusk_start:
		canvas_modulate.color = day_color
	elif time < night_start:
		var f = smooth_ease((time - dusk_start) / (night_start - dusk_start))
		if f < 0.5:
			canvas_modulate.color = day_color.lerp(dusk_orange, f / 0.5)
		else:
			canvas_modulate.color = dusk_orange.lerp(night_color, (f - 0.5) / 0.5)
	else:
		canvas_modulate.color = night_color

	update_clock_display()
	set_ui()


func _advance_day() -> void:
	triggered_sleep = false
	GameManager.advance_day()
	stop_time = false

func set_ui():
	time_label.text = GameManager.time
	date_label.text = str(GameManager.Season.keys()[GameManager.season].capitalize()) + " " + str(GameManager.day) + " " + GameManager.DayOfWeek.keys()[GameManager.day_of_week].capitalize()
