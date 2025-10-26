extends Node2D

signal bite_occurred(fish_data: Dictionary)
signal bobber_timeout

@onready var sprite: Sprite2D = $Sprite2D if has_node("Sprite2D") else null
@onready var fallback_visual: ColorRect = $FallbackVisual if has_node("FallbackVisual") else null
@onready var bite_timer: Timer = $BiteTimer
@onready var catch_window_timer: Timer = $CatchWindowTimer

var is_biting := false
var shake_intensity := 1.5
var shake_speed := 75.0
var original_position: Vector2
var shake_time := 0.0
var visual_node: Node2D
var current_fish: Dictionary = {}
var water_type: int = 0  # Will be set by player when spawning

func _ready():
	print("Bobber spawned at: ", global_position)
	
	# Connect timer signals
	bite_timer.timeout.connect(_on_bite_timer_timeout)
	catch_window_timer.timeout.connect(_on_catch_window_timer_timeout)
	
	# Use sprite if available, otherwise create a simple visual
	if sprite:
		visual_node = sprite
		original_position = sprite.position
	else:
		# Create a simple colored rectangle as fallback
		var rect = ColorRect.new()
		rect.size = Vector2(16, 16)
		rect.position = Vector2(-8, -8)  # Center it
		rect.color = Color.RED
		add_child(rect)
		visual_node = rect
		original_position = rect.position
		print("Created fallback visual for bobber")
	
	# Random time until fish bites (2-5 seconds)
	bite_timer.wait_time = randf_range(2.0, 5.0)
	print("Fish will bite in: ", bite_timer.wait_time, " seconds")
	bite_timer.start()

func _process(delta: float):
	if is_biting and visual_node:
		shake_time += delta
		# More aggressive shaking pattern
		var shake_offset = Vector2(
			sin(shake_time * shake_speed) * shake_intensity,
			cos(shake_time * shake_speed * 1.5) * shake_intensity
		)
		visual_node.position = original_position + shake_offset

func _on_bite_timer_timeout():
	# Fish bites! Select a random fish based on water type
	var water_type_string = FishingManager.convert_water_type_to_string(water_type)
	current_fish = FishingManager.get_random_fish(water_type_string)
	
	print("FISH IS BITING! A ", current_fish.get("name", "Unknown"), " (", current_fish.get("rarity", "common"), ")")
	is_biting = true
	bite_occurred.emit(current_fish)
	
	# Visual feedback - add color change for emphasis
	if visual_node is Sprite2D:
		visual_node.modulate = Color(1.5, 1.0, 1.0)  # Slight red tint
	
	# Give player a window to react (1.5-2.5 seconds for easier catching)
	catch_window_timer.wait_time = randf_range(1.5, 2.5)
	print("Catch window: ", catch_window_timer.wait_time, " seconds")
	catch_window_timer.start()

func _on_catch_window_timer_timeout():
	# Player missed the window
	print("Player missed the catch window!")
	bobber_timeout.emit()
	queue_free()

func attempt_catch() -> Dictionary:
	if is_biting:
		print("Successful catch! Caught a ", current_fish.get("name", "Unknown"))
		return current_fish
	print("Too early! Fish hasn't bitten yet")
	return {}

func cleanup():
	print("Cleaning up bobber")
	queue_free()
