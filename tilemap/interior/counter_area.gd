extends Area2D
class_name CounterArea

var player_inside: Player = null

func _on_area_entered(area: Area2D) -> void:
	var potential_player = area.get_parent()
	if potential_player is Player:
		player_inside = potential_player

func _on_area_exited(area: Area2D) -> void:
	var potential_player = area.get_parent()
	if potential_player == player_inside:
		player_inside.raycast_length = 16
		player_inside = null


func _process(delta: float) -> void:
	if player_inside:
		if player_inside.last_input_vector == Vector2(0, -1):
			player_inside.raycast_length = 32
		else:
			player_inside.raycast_length = 16
