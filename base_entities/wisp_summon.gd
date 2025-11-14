extends Summon
class_name WispSummon

@export var is_follower: bool = true
@export var circle_radius: float = 24.0
@export var circle_speed: float = 2.0
@export var float_amplitude: float = 5.0
@export var float_speed: float = 3.0
@export var follow_distance: float = 40.0
@export var light_intensity: float = 1.0

@export var flicker_strength: float = 0.05
@export var flicker_speed: float = 0.05
var _flicker_timer: float = 0.0
var _phase_offset: float = 0.0

var player: CharacterBody2D = null
var circle_angle: float = 0.0
var float_offset: float = 0.0
var spawn_position: Vector2 = Vector2.ZERO

@onready var light: PointLight2D = $PointLight2D if has_node("PointLight2D") else null
@onready var sprite: Sprite2D = $Sprite2D if has_node("Sprite2D") else null
@onready var particles: GPUParticles2D = $GPUParticles2D if has_node("GPUParticles2D") else null
@onready var wisp_area: CollisionShape2D = $Area2D/CollisionShape2D

func entity_ready() -> void:
	super.entity_ready()
	move_speed = 1500.0
	player = get_tree().get_first_node_in_group("player")
	
	circle_angle = randf() * TAU
	float_offset = randf() * TAU
	spawn_position = global_position
	
	if light:
		light.energy = light_intensity
		light.texture_scale = tier + 1
	
	wisp_area.shape.radius = (tier + 1) * 40
	
	if SummonManager:
		SummonManager.current_summons.append(self)
	
func _physics_process(delta: float) -> void:	
	if is_follower and player and is_instance_valid(player):
		handle_follow_behavior(delta)
	else:
		handle_idle_behavior(delta)
	
	apply_float_animation(delta)
	apply_flicker(delta)

	move_and_slide()
	
func handle_follow_behavior(delta: float) -> void:
	var distance_to_player = global_position.distance_to(player.global_position)
	
	circle_angle += circle_speed * delta
	if circle_angle > TAU:
		circle_angle -= TAU
	
	var circle_offset = Vector2(
		cos(circle_angle) * circle_radius,
		sin(circle_angle) * circle_radius
	)
	
	var target_position = player.global_position + circle_offset
	
	if distance_to_player > follow_distance:
		var direction = (target_position - global_position).normalized()
		velocity = direction * move_speed
	else:
		var direction = (target_position - global_position).normalized()
		var speed_mult = clamp(global_position.distance_to(target_position) / circle_radius, 0.0, 1.0)
		velocity = direction * move_speed * speed_mult

func handle_idle_behavior(delta: float) -> void:
	circle_angle += circle_speed * delta
	if circle_angle > TAU:
		circle_angle -= TAU

	var dynamic_radius = circle_radius + sin(Time.get_ticks_msec() / 2000.0) * 2.0
	var circle_offset = Vector2(
		cos(circle_angle) * dynamic_radius,
		sin(circle_angle) * dynamic_radius
	)

	var target_position = spawn_position + circle_offset
	global_position = global_position.lerp(target_position, 3.0 * delta)
	velocity = Vector2.ZERO
	
func apply_float_animation(delta: float) -> void:
	float_offset += float_speed * delta
	var float_y = sin(float_offset) * float_amplitude
	
	if sprite:
		sprite.position.y = float_y

func set_follower(follow: bool) -> void:
	is_follower = follow

func apply_flicker(delta: float) -> void:
	_flicker_timer += delta * flicker_speed
	var flicker = sin(_flicker_timer + _phase_offset) * 0.5 + 0.5
	var random_variation = randf_range(-0.5, 0.5) * flicker_strength
	if light:
		light.energy = light_intensity + (flicker - 0.5) * flicker_strength + random_variation

func interact():
	talk(load("res://wisp.dialogue"))
