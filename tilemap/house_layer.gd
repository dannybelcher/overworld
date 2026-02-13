extends Node2D
@onready var base: Node2D = $Base
@onready var kitchen: Node2D = $Kitchen
@onready var bedroom_1: Node2D = $Bedroom1

var active_rooms: Array = []
var room_structure_config: Dictionary = {}

func _ready():
	# Configuration: when a room is ACTIVE, what structures should be on/off
	room_structure_config = {
		base: {
			base: {
				"LeftWall": true,
				"LeftWall2": false,
				"RightWall": true,
				"RightWall2": false
			}
		},
		kitchen: {
			base: {
				"LeftWall": false,
				"LeftWall2": true
			},
			kitchen: {
				"Structure": true
			}
		},
		bedroom_1: {
			base: {
				"RightWall": false,
				"RightWall2": true
			},
			bedroom_1: {
				"Structure": true
			}
		}
	}
	
	# Start with base room
	activate_room(base)

func activate_room(room: Node2D):
	if room in active_rooms:
		return  # Already active
	
	active_rooms.append(room)
	room.visible = true
	
	# Apply all structure configurations from all active rooms
	apply_all_room_configs()

func deactivate_room(room: Node2D):
	if room == base:
		return  # Can't remove base
	
	if room not in active_rooms:
		return  # Already inactive
	
	active_rooms.erase(room)
	room.visible = false
	set_structures_active(room, false)
	
	# Reapply structure configurations from remaining active rooms
	apply_all_room_configs()

func apply_all_room_configs():
	# Reset all structures first to get a clean slate
	reset_all_structures()
	
	# Apply configurations from all active rooms in order
	for room in active_rooms:
		if room_structure_config.has(room):
			var config = room_structure_config[room]
			for parent_node in config.keys():
				var structures = config[parent_node]
				for structure_name in structures.keys():
					var should_activate = structures[structure_name]
					set_structure_active(parent_node, structure_name, should_activate)

func reset_all_structures():
	# Get default state from base room config
	if room_structure_config.has(base):
		var config = room_structure_config[base]
		for parent_node in config.keys():
			var structures = config[parent_node]
			for structure_name in structures.keys():
				var should_activate = structures[structure_name]
				set_structure_active(parent_node, structure_name, should_activate)

func set_structures_active(room: Node2D, active: bool):
	for child in room.get_children():
		if "Structure" in child.name:
			set_structure_active_recursive(child, active)

func set_structure_active(parent: Node, structure_name: String, active: bool):
	if parent.has_node(structure_name):
		var structure = parent.get_node(structure_name)
		set_structure_active_recursive(structure, active)

func set_structure_active_recursive(node: Node, active: bool):
	if node is Node2D or node is Node3D:
		node.visible = active
	
	if node is CollisionShape2D or node is CollisionShape3D:
		node.disabled = !active
	elif node is CollisionPolygon2D:
		node.disabled = !active
	
	if node is StaticBody2D or node is StaticBody3D:
		node.set_collision_layer_value(1, active)
		node.set_collision_mask_value(1, active)
	
	for child in node.get_children():
		set_structure_active_recursive(child, active)

# Toggle kitchen on/off
func _on_button_pressed() -> void:
	if kitchen in active_rooms:
		deactivate_room(kitchen)
	else:
		activate_room(kitchen)

func _on_button_2_pressed() -> void:
	print(bedroom_1 in active_rooms)
	if bedroom_1 in active_rooms:
		deactivate_room(bedroom_1)
	else:
		activate_room(bedroom_1)
