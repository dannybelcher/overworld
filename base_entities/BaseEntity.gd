# BaseEntity.gd
class_name BaseEntity
extends CharacterBody2D

# --- Exports ---
@export var stats: Stats
@export var SPEED: float = 40.0
@export var RUN_MULTIPLIER: float = 1.5
@export var FRICTION: float = 500.0
@export var OUTLINE_COLOR: Color

@export var glove_sprites: Array[Sprite2D]
@export var armor_sprites: Array[Sprite2D]
@export var boots_sprites: Array[Sprite2D]
@export var skin_tone: Color
# --- Nodes ---
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = animation_tree.get("parameters/StateMachine/playback")
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hitbox: Hitbox = $Hitbox
@onready var effect_animation_player: AnimationPlayer = $EffectAnimationPlayer
@onready var collision_shape_2d: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

# --- Input Variables ---
var debug_add_resonance: bool = false
var debug_subtract_resonance: bool = false
var can_move: bool = true


# --- Built-in Methods ---
func _ready() -> void:
	setup_material()
	setup_stats()
	setup_connections()
	entity_ready() # Virtual method for child classes

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event = event as InputEventKey
		if key_event.keycode == KEY_BACKSPACE:
			debug_add_resonance = key_event.pressed
		elif key_event.keycode == KEY_TAB:
			debug_subtract_resonance = key_event.pressed

func _physics_process(delta: float) -> void:
	# Handle debug input
	if debug_add_resonance:
		stats.add_resonance(5)
	if debug_subtract_resonance:
		stats.add_resonance(-5)
	
	handle_health_check()
	handle_state_machine(delta)

# --- Setup Methods ---
func setup_material() -> void:
	print("SKIN:" + get_parent().name)
	sprite_2d.self_modulate = skin_tone
	for sprite in glove_sprites:
		sprite.self_modulate = skin_tone
	for sprite in armor_sprites:
		sprite.self_modulate = skin_tone
	for sprite in boots_sprites:
		sprite.self_modulate = skin_tone

func setup_stats() -> void:
	stats = stats.duplicate()

func setup_connections() -> void:
	if hurtbox:
		hurtbox.hurt.connect(take_hit.call_deferred)
	stats.no_health.connect(on_no_health)

# --- Color Management ---
func set_outline_color(color: Color) -> void:
	OUTLINE_COLOR = color
	if sprite_2d and sprite_2d.material:
		sprite_2d.material.set_shader_parameter("color", OUTLINE_COLOR)

# --- Virtual Methods (Override in child classes) ---
func entity_ready() -> void:
	pass

func handle_state_machine(delta: float) -> void:
	var state = playback.get_current_node()
	match state:
		"IdleState", "MoveState":
			handle_idle_move_state(delta)
		"ChaseState":
			handle_chase_state(delta)
		"AttackState":
			handle_attack_state(delta)
		"AxeState":
			handle_axe_state(delta)
		"JumpState":
			handle_jump_state(delta)
		"HitState":
			handle_hit_state(delta)

func handle_idle_move_state(delta: float) -> void:
	apply_friction(delta)

func handle_chase_state(delta: float) -> void:
	pass # Override in child classes

func handle_attack_state(delta: float) -> void:
	pass # Override in child classes

func handle_jump_state(delta: float) -> void:
	pass # Override in child classes

func handle_axe_state(delta: float) -> void:
	pass # Override in child classes
	
func handle_hit_state(delta: float) -> void:
	apply_friction(delta)

# --- Common State Behaviors ---
func apply_friction(delta: float) -> void:
	if velocity != Vector2.ZERO:
		update_blend_position(velocity.normalized())
	velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
	move_and_slide()

func handle_health_check() -> void:
	if stats.health <= 0:
		on_no_health()

# --- Combat & Damage ---
func take_hit(other_hitbox: Hitbox) -> void:
	print("----------------")

	print(other_hitbox.get_parent())
	if stats.health > 0:
		var damage_to_deal: float = other_hitbox.get_parent().stats.damage
		if(stats.weakness != GameManager.Element.NORMAL and stats.weakness == other_hitbox.get_parent().stats.type):
			damage_to_deal += other_hitbox.get_parent().stats.elemental_buff
		
		stats.health -= damage_to_deal
		effect_animation_player.play("blink")
		print(damage_to_deal)
		if GameManager.music_mode == GameManager.MusicMode.MAJOR:
			stats.add_resonance(stats.resonance_build)
		else:
			stats.add_resonance(stats.resonance_build * 2)
		
		print(other_hitbox.get_parent().stats.knockback)
		if stats.health > 0:
			velocity = other_hitbox.knockback_direction * other_hitbox.get_parent().stats.knockback
			playback.start("HitState")
		else: 
			velocity = other_hitbox.knockback_direction * other_hitbox.get_parent().stats.knockback / 2
			on_no_health()

func on_no_health() -> void:
	playback.travel("DeathState")
	collision_shape_2d.disabled = true
	handle_death() # Virtual method for additional death behavior

func handle_death() -> void:
	pass # Override in child classes

# --- Helpers ---
func get_player() -> Player:
	return get_tree().get_first_node_in_group("player")

# --- Animation Helpers ---
func update_blend_position(direction_vector: Vector2) -> void:
	# Basic implementation - override in child classes for specific needs
	pass
