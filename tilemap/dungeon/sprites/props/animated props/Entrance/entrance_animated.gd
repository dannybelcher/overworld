extends AnimatedSprite2D
enum TYPE { ONE, TWO, THREE, FOUR }
@export var type: TYPE

@export var is_open: bool = false
@onready var collision_shape_2d: CollisionShape2D = $StaticBody2D/CollisionShape2D
@export var close_trigger: TrapTrigger
@onready var static_body_2d: StaticBody2D = $StaticBody2D

func _ready():
	if not is_open:
		close()
	else:
		open()
		
	if close_trigger:
		close_trigger.triggered.connect(_on_trigger_activated)
		close_trigger.reset.connect(_on_trigger_reset)
		
func open():
	play("entrance_" + str(type + 1) + "_0")
	is_open = true
	collision_shape_2d.disabled = true
	static_body_2d.collision_layer = 0
	
func close():
	play("entrance_" + str(type + 1) + "_1")
	is_open = false
	collision_shape_2d.disabled = false
	static_body_2d.collision_layer = 1

func _on_trigger_activated() -> void:
	if not is_open:
		open()

func _on_trigger_reset() -> void:
	if is_open:
		close()
