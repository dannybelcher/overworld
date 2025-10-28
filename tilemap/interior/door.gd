extends Node2D
class_name Door
@export var entry_point: Marker2D
@export var exit_point: Marker2D
@export var exit_area: Area2D

func _ready():
	await get_tree().process_frame

	if exit_area:
		exit_area.area_entered.connect(on_exit_area_entered)
		exit_area.body_entered.connect(on_exit_body_entered)

		var collision_shapes = exit_area.get_children().filter(func(child): return child is CollisionShape2D)

func interact() -> void:
	enter_interior()
		
func enter_interior():
	var player = get_tree().get_first_node_in_group("player")
	if player and entry_point:
		player.position = entry_point.global_position
		await get_tree().process_frame
		
func exit_interior():
	var player = get_tree().get_first_node_in_group("player")
	if player and exit_point:
		player.position = exit_point.global_position
		await get_tree().process_frame
		
func on_exit_area_entered(area: Area2D) -> void:
	var character = area.get_parent()
	
func on_exit_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		exit_interior()
	elif body is Character:
		body.position = exit_point.global_position
		await get_tree().process_frame
		
func _on_entry_area_entered(area: Area2D) -> void:
	var character = area.get_parent()
	if character is Character and entry_point:
		character.position = entry_point.global_position
		await get_tree().process_frame
		
func _on_entry_area_exited(area: Area2D) -> void:
	var character = area.get_parent()
	
