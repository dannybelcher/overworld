extends TrapTrigger
class_name TorchTrigger

enum TYPE { WALL, FLOOR }

@export var type: TYPE
@export var is_on: bool = true
@export var flicker_strength: float = 0.15
@export var flicker_speed: float = 15.0

@onready var point_light_2d: PointLight2D = $PointLight2D
@onready var torch_animated: TorchTrigger = $"."

var _flicker_timer: float = 0.0
var _phase_offset: float = 0.0

func _ready() -> void:
	if type == TYPE.FLOOR:
		point_light_2d.position.y = 2.0
	else:
		point_light_2d.position.y = 4.0

	randomize()
	_phase_offset = randf() * TAU
	is_on = !is_on
	_toggle_torch()

func _process(delta: float) -> void:
	point_light_2d.enabled = is_on
	if is_on:
		_apply_flicker(delta)
	_update_visuals()

func _on_hurtbox_hurt(other_hitbox: Hitbox) -> void:
	if other_hitbox.get_parent().stats.type == GameManager.Element.FIRE:
		_toggle_torch()

func on_magic_damage(type: GameManager.Element):
	if type == GameManager.Element.FIRE:
		_toggle_torch()
	
func _toggle_torch() -> void:
	is_on = !is_on
	if is_on:
		emit_signal("triggered")
	else:
		emit_signal("reset")
	_update_visuals()

func _update_visuals() -> void:
	if torch_animated:
		if is_on:
			torch_animated.play("torch_" + str(type))
		else:
			torch_animated.play("torch_" + str(type) + "_off")

func _apply_flicker(delta: float) -> void:
	_flicker_timer += delta * flicker_speed
	var flicker = sin(_flicker_timer + _phase_offset) * 0.5 + 0.5
	var random_variation = randf_range(-0.5, 0.5) * flicker_strength
	point_light_2d.energy = 1.0 + (flicker - 0.5) * flicker_strength + random_variation
