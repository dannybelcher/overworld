extends CharacterBody2D

const WALK_SPEED := 40.0
const RUN_SPEED := 50.0

@export var skin_tone: Color

@onready var layers: Array[Sprite2D] = [
	$Sprites/HandSecondary,
	$Sprites/Skin,
	$Sprites/HandPrimary,
	$Sprites/Head,
	$Sprites/Outfit,
	$Sprites/Boots,
	$Sprites/EquippedItem,
	$Sprites/Outline,
]

var last_dir := Vector2.DOWN
var last_anim := ""

func _ready() -> void:
	for layer in layers:
		if layer:
			layer.self_modulate = skin_tone
		
func _physics_process(_delta: float) -> void:
	handle_movement()
	move_and_slide()
	

func handle_movement() -> void:
	var dir := Vector2.ZERO
	if Input.is_action_pressed("left"):
		dir.x = -1
	elif Input.is_action_pressed("right"):
		dir.x = 1
	if Input.is_action_pressed("up"):
		dir.y = -1
	elif Input.is_action_pressed("down"):
		dir.y = 1
	
	if dir != Vector2.ZERO:
		last_dir = dir
		var speed := RUN_SPEED 
		if Input.is_action_pressed("run"):
			layers[7].texture = load("uid://baorh34xxkuu0")
		velocity = dir.normalized() * speed
		print("Speed selected: ", speed)
	else:
		velocity = Vector2.ZERO
