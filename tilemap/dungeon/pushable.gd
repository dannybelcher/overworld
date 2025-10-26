extends RigidBody2D
class_name Pushable

@export var grab_distance: float = 100.0
@export var pull_strength: float = 10.0
@export var stop_range: float = 16.0

var grabbed := false
var player_ref: Node2D

func _ready():
	gravity_scale = 0
	lock_rotation = true
	
func pull():
	var player = get_tree().get_first_node_in_group("player")
	var distance = global_position.distance_to(player.global_position)

	if distance <= grab_distance:
		if not grabbed:
			grabbed = true
			player_ref = player
		
		var dir = (global_position - player.global_position).normalized()
		
		var dist = global_position.distance_to(player.global_position)
		if dist > stop_range:
			var force = (player.global_position - global_position).normalized() * pull_strength * dist
			apply_central_force(force)
		else:
			linear_velocity = Vector2.ZERO
