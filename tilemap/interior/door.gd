extends Node2D
class_name Door
@export var new_area: Node2D
@export var entry_point: Marker2D
@export var exit_point: Marker2D
@export var exit_area: Area2D

@export var dungeon_entry: bool
@export var dungeon_exit: bool
func _ready():
	await get_tree().process_frame
	
	if dungeon_entry:
		new_area = get_tree().get_first_node_in_group("dungeon_entry_room")
	if exit_area:
		exit_area.area_entered.connect(on_exit_area_entered)
		exit_area.body_entered.connect(on_exit_body_entered)

		var collision_shapes = exit_area.get_children().filter(func(child): return child is CollisionShape2D)

func interact() -> void:
	if not new_area:
		return
	if AreaManager.override_area == new_area:
		exit_interior()
	else:
		enter_interior()
		
func enter_interior():
	var parent_area = AreaManager.current_area
	AreaManager.previous_area = parent_area
	
	new_area.visible = true
	
	for node in get_tree().get_nodes_in_group("tilemap_area"):
		if node != new_area:
			node.visible = false
	
	AreaManager.override_area = new_area
	AreaManager.current_area = new_area
	print(AreaManager.current_area)

	AreaManager.update_camera_bounds(new_area)
	var player = get_tree().get_first_node_in_group("player")
	if player and entry_point:
		player.position = entry_point.global_position
	
func exit_interior():
	print("exit_interior called")
	var player = get_tree().get_first_node_in_group("player")
	if player and exit_point:
		player.position = exit_point.global_position
		print("Moved player to: ", exit_point.global_position)

	new_area.visible = false

	var area = AreaManager.previous_area
	if area:
		area.visible = true
		AreaManager.set_active_area(area)
		AreaManager.current_area = area
	else:
		for node in get_tree().get_nodes_in_group("tilemap_area"):
			node.visible = true

	AreaManager.override_area = null
	AreaManager.previous_area = null

	print("exit_interior complete")



func on_exit_area_entered(area: Area2D) -> void:
	var character = area.get_parent()
	
func on_exit_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if AreaManager.override_area == new_area:
			exit_interior()
	elif body is Character:
		body.position = exit_point.global_position

func _on_entry_area_entered(area: Area2D) -> void:
	var character = area.get_parent()
	if character is Character and entry_point:
		character.position = entry_point.global_position

func _on_entry_area_exited(area: Area2D) -> void:
	var character = area.get_parent()
	
