extends AnimatedSprite2D

@onready var timer: Timer = $Timer
@onready var hitbox: Hitbox = $Hitbox
@onready var collision_shape_2d: CollisionShape2D = $StaticBody2D/CollisionShape2D
@onready var collision_shape_area_2d: CollisionShape2D = $Hitbox/CollisionShape2D

@export var is_closeable: bool = false
@export var stats: Stats
@export var reopen_delay: float = 1
@export var close_trigger: TrapTrigger

var is_open: bool = false

func _ready() -> void:
	collision_shape_area_2d.disabled = false
	collision_shape_2d.disabled = true
	
	if is_closeable:
		play("spike_open")
		is_open = true
	else:
		play("spike_open")
		is_open = true
		timer.start()
		
	animation_finished.connect(_on_animation_finished)
	
	if close_trigger:
		close_trigger.triggered.connect(_on_trigger_activated)
		close_trigger.reset.connect(_on_trigger_reset)

func _on_timer_timeout() -> void:
	if not is_closeable:
		if is_open:
			play("spike_close")
		else:
			play("spike_open")
		is_open = !is_open

func _input(event: InputEvent) -> void:
	if is_closeable and event.is_action_pressed("ui_accept"):
		if is_open:
			play("spike_close")
		else:
			play("spike_open")
		is_open = !is_open

func _on_animation_finished() -> void:
	if animation == "spike_open":
		collision_shape_area_2d.disabled = false
		if is_closeable:
			collision_shape_2d.disabled = false
	elif animation == "spike_close":
		collision_shape_area_2d.disabled = true
		collision_shape_2d.disabled = true
		if not is_closeable:
			timer.stop()
			timer.start(reopen_delay)

func _on_trigger_activated() -> void:
	if is_closeable and is_open:
		play("spike_close")
		is_open = false

func _on_trigger_reset() -> void:
	if is_closeable and not is_open:
		play("spike_open")
		is_open = true
