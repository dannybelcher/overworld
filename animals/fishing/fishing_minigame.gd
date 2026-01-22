extends Control

@onready var marker = $UI/Panel/Marker
@onready var sweet_zone = $UI/Panel/SweetZone
@onready var progress = $UI/CatchProgress
@onready var fish_timer = $FishMoveTimer
@onready var play_area = $UI/Panel
@onready var sprite_2d: Sprite2D = $UI/Panel/Marker/Sprite2D

enum FishBehavior { MIXED, SMOOTH, LEFTY, RIGHTY, DART }
@export var current_fish_behavior: FishBehavior = FishBehavior.MIXED
@export var difficulty_level: int = 1 
@export var rod_level: int = 1
@export var using_bait: bool = false

var velocity := 0.0
var player_control := 200.0     
var drag := 150.0                
var fish_pull := 0.0             

var left_hold_time := 0.0         
var right_hold_time := 0.0        
var max_acceleration := 3.0        
var acceleration_buildup := 2.0    

var current_fish_direction := 0.0  
var fish_hold_time := 0.0         
var fish_max_acceleration := 2.5  
var fish_acceleration_buildup := 1.5
var fish_pull_range := 80.0
var fish_timer_min := 0.8
var fish_timer_max := 2.0
var catch_rate := 45.0
var escape_rate := 40.0
var fish_behaviors = {
	FishBehavior.MIXED: {
		"name": "Mixed",
		"description": "Basic movement pattern",
		"base_pull_range": 100.0,
		"timer_min": 0.8,
		"timer_max": 2.0,
		"movement_style": "standard"
	},
	FishBehavior.SMOOTH: {
		"name": "Smooth",
		"description": "Steady, predictable movement",
		"base_pull_range": 100.0, 
		"timer_min": 1.0,             
		"timer_max": 2.5,
		"movement_style": "smooth"
	},
	FishBehavior.LEFTY: {
		"name": "Lefty", 
		"description": "Pulls strongly to the left",
		"base_pull_range": 100.0,
		"timer_min": 0.6,
		"timer_max": 1.4,
		"movement_style": "left_bias"
	},
	FishBehavior.RIGHTY: {
		"name": "Righty",
		"description": "Pulls strongly to the right", 
		"base_pull_range": 100.0,
		"timer_min": 0.6,
		"timer_max": 1.4,
		"movement_style": "right_bias"
	},
	FishBehavior.DART: {
		"name": "Dart",
		"description": "Erratic, high-amplitude movements",
		"base_pull_range": 120.0,    
		"timer_min": 0.3,             
		"timer_max": 0.8,
		"movement_style": "erratic"
	}
}

func _ready():
	GameManager.set_is_paused(true)
	setup_fish_behavior()
	progress.value = 50
	place_marker()
	set_sweet_spot_size()
	fish_timer.start(randf_range(fish_timer_min, fish_timer_max))
	var behavior_info = fish_behaviors[current_fish_behavior]

func set_sweet_spot_size():
	match rod_level:
		1:
			sweet_zone.size.y = 16
			sweet_zone.position.y = 52
		2:
			sweet_zone.size.y = 24
			sweet_zone.position.y = 48
		3:
			sweet_zone.size.y = 32
			sweet_zone.position.y = 44
	
func place_marker():
	var sweet_rect = sweet_zone.get_rect()
	var margin = 10.0
	if randf() < 0.5:
		marker.position.y = sweet_rect.position.y - marker.size.y - margin
	else:
		marker.position.y = sweet_rect.position.y + sweet_rect.size.y + margin

func setup_fish_behavior():
	var behavior = fish_behaviors[current_fish_behavior]
	
	if(using_bait):
		difficulty_level = clamp(difficulty_level - 2, 1, 5)
		
	var difficulty_multiplier = 0.5 + (difficulty_level * 0.15)
	
	fish_pull_range = behavior["base_pull_range"] * difficulty_multiplier
	fish_timer_min = behavior["timer_min"] / difficulty_multiplier
	fish_timer_max = behavior["timer_max"] / difficulty_multiplier
	
	if current_fish_behavior == FishBehavior.DART:
		var dart_multiplier = 1.0 + (difficulty_level * 0.2)
		fish_pull_range *= dart_multiplier

func _process(delta: float):
	var input_force = 0.0
	
	if Input.is_action_pressed("ui_up"):
		left_hold_time += delta
		right_hold_time = 0.0
		
		var accel_multiplier = 1.0 + min(left_hold_time * acceleration_buildup, max_acceleration - 1.0)
		input_force -= player_control * accel_multiplier
		
	elif Input.is_action_pressed("ui_down"):
		right_hold_time += delta
		left_hold_time = 0.0
		
		var accel_multiplier = 1.0 + min(right_hold_time * acceleration_buildup, max_acceleration - 1.0)
		input_force += player_control * accel_multiplier
		
	else:
		left_hold_time = 0.0
		right_hold_time = 0.0
	
	var fish_force = 0.0
	if abs(fish_pull) > 0.1:
		var new_direction = sign(fish_pull)
		
		if abs(current_fish_direction - new_direction) > 0.5:
			fish_hold_time = 0.0
			current_fish_direction = new_direction
		else:
			fish_hold_time += delta
		
		var fish_accel_multiplier = 1.0 + min(fish_hold_time * fish_acceleration_buildup, fish_max_acceleration - 1.0)
		fish_force = fish_pull * fish_accel_multiplier * delta
	else:
		current_fish_direction = 0.0
		fish_hold_time = 0.0
		fish_force = 0.0
	
	velocity += input_force * delta

	var player_moving_left = input_force < 0
	var player_moving_right = input_force > 0
	var fish_pulling_left = fish_force < 0
	var fish_pulling_right = fish_force > 0
	
	if (player_moving_left and fish_pulling_left) or (player_moving_right and fish_pulling_right):
		velocity += fish_force * 0.5
		
	velocity += fish_force
	
	velocity = velocity * (1.0 - drag * delta / 1000.0)
	
	marker.position.y += velocity * delta
	
	#if velocity > 10.0:
		#sprite_2d.flip_h = true
	#elif velocity < -10.0:
		#sprite_2d.flip_h = false
		
	var panel_rect = play_area.get_rect()
	var margin = 5.0
	
	if marker.position.y < margin:
		marker.position.y = margin
		velocity = 0
	elif marker.position.y > panel_rect.size.y - marker.size.y - margin:
		marker.position.y = panel_rect.size.y - marker.size.y - margin
		velocity = 0
	
	if marker.get_global_rect().intersects(sweet_zone.get_global_rect()):
		progress.value += catch_rate * delta
	else:
		progress.value -= escape_rate * delta
	
	if progress.value >= progress.max_value:
		end_minigame(true)
	elif progress.value <= progress.min_value:
		end_minigame(false)

func _on_fish_move_timer_timeout():
	var behavior = fish_behaviors[current_fish_behavior]
	
	match behavior["movement_style"]:
		"standard":
			fish_pull = randf_range(-fish_pull_range, fish_pull_range)
			
		"smooth":
			var target_pull = randf_range(-fish_pull_range * 0.7, fish_pull_range * 0.7)
			fish_pull = lerp(fish_pull, target_pull, 0.6)
			
		"left_bias":
			if randf() < 0.7:
				fish_pull = randf_range(-fish_pull_range, -fish_pull_range * 0.3)
			else:
				fish_pull = randf_range(-fish_pull_range * 0.5, fish_pull_range * 0.8)
				
		"right_bias":
			if randf() < 0.7:
				fish_pull = randf_range(fish_pull_range * 0.3, fish_pull_range)
			else:
				fish_pull = randf_range(-fish_pull_range * 0.8, fish_pull_range * 0.5)
				
		"erratic":
			fish_pull = randf_range(-fish_pull_range, fish_pull_range)
			if randf() < 0.3:
				fish_pull *= 1.5
	
	fish_timer.start(randf_range(fish_timer_min, fish_timer_max))

func get_fishing_xp(fish_data: Dictionary) -> int:
	var difficulty_xp = 5 + (fish_data["difficulty"] * 5)
	
	var rarity_mult = get_rarity_multiplier(fish_data["rarity"])
	
	return max(3, int(difficulty_xp * rarity_mult))

func get_rarity_multiplier(rarity: String) -> float:
	match rarity:
		"junk": return 0.3
		"common": return 1.0
		"uncommon": return 1.3
		"rare": return 1.6
		_: return 1.0

func end_minigame(success: bool):
	var behavior_name = fish_behaviors[current_fish_behavior]["name"]
	if success:
		var path = "res://inventory/items/fish/" + FishingManager.current_fish["name"].to_lower() + ".tres"
		Inventory.add_item(load(path))
		
		var fish_xp = get_fishing_xp(FishingManager.current_fish)
		(get_tree().get_first_node_in_group("player") as Player).stats.add_experience(Stats.Skill.FISHING, fish_xp)
	queue_free()
	GameManager.set_is_paused(false)
	
func set_fish_behavior(behavior: FishBehavior, difficulty: int = 5):
	current_fish_behavior = behavior
	difficulty_level = clamp(difficulty, 1, 5)
	if is_inside_tree():
		setup_fish_behavior()
