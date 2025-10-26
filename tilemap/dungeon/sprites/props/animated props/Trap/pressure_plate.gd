extends TrapTrigger
class_name PressurePlate

enum TRIGGER_TYPE { PRESSURE_PLATE, BUTTON }
enum MATERIAL { DIRT, STONE, BRICK, WOOD }

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer: Timer = $Timer

@export var type: TRIGGER_TYPE
@export var material_type: MATERIAL
@export var is_resetable: bool = false
@export var needs_to_be_held_down: bool = false
@export var reset_time: float = 2.0

var is_currently_triggered: bool = false
var overlapping_areas: Array = []

func _ready() -> void:
	animated_sprite_2d.play(str(type) + "_" + str(material_type) + "_reset")
	timer.wait_time = reset_time

func _on_area_2d_area_entered(area: Area2D) -> void:
	if area in overlapping_areas:
		return
	overlapping_areas.append(area)

	if not is_currently_triggered:
		_trigger()

	if is_resetable and not needs_to_be_held_down:
		timer.start()

func _on_area_2d_area_exited(area: Area2D) -> void:
	if area in overlapping_areas:
		overlapping_areas.erase(area)

	if needs_to_be_held_down and overlapping_areas.size() == 0:
		_reset()

func _on_timer_timeout() -> void:
	if is_currently_triggered and is_resetable and not needs_to_be_held_down:
		_reset()

func _trigger() -> void:
	is_currently_triggered = true
	animated_sprite_2d.play(str(type) + "_" + str(material_type) + "_trigger")
	emit_signal("triggered")

func _reset() -> void:
	is_currently_triggered = false
	animated_sprite_2d.play(str(type) + "_" + str(material_type) + "_reset")
	timer.stop()
	emit_signal("reset")
