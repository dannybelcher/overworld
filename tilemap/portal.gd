extends Area2D

@export var target_marker: Marker2D
var can_teleport := true

func _ready():
	area_entered.connect(_on_area_entered)

func _on_area_entered(other: Area2D):
	if not can_teleport:
		return
	if other.get_parent().name == "Player":
		var player: Player = other.get_parent()
		var target = target_marker
		if target:
			player.global_position = target.global_position
			#player.can_move = false
			#player.update_blend_position(Vector2.UP)

func _enable_teleport():
	can_teleport = true
