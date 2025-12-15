extends Node2D

@export var scene_a: PackedScene
@export var scene_b: PackedScene

func _on_area_entered(area: Area2D) -> void:
	var root = get_tree().get_first_node_in_group("world")
	if not root:
		push_error("No root found in group 'world'")
		return
	
	var prev_resource = AreaManager.previous_area_resource
	var prev_instance = AreaManager.previous_area
	var new_scene: Node2D
	
	# Decide which scene to instantiate
	if prev_resource == scene_a:
		new_scene = scene_b.instantiate()
		AreaManager.previous_area_resource = scene_b
		print("Previous scene was scene_a, switching to scene_b")
	elif prev_resource == scene_b:
		new_scene = scene_a.instantiate()
		AreaManager.previous_area_resource = scene_a
		print("Previous scene was scene_b, switching to scene_a")
	else:
		new_scene = scene_b.instantiate()
		AreaManager.previous_area_resource = scene_b
		print("No previous scene, defaulting to scene_a")
	
	# Debug info
	print("Previous instance:", prev_instance)
	print("Previous resource:", prev_resource)
	print("Instantiating new scene:", new_scene.name)
	
	# Add new scene first
	root.add_child(new_scene)
	
	# Free old scene safely
	if prev_instance:
		print("Freeing previous scene instance:", prev_instance.name)
		prev_instance.queue_free()
	
	# Update reference
	AreaManager.previous_area = new_scene
	print("New previous_area set to:", AreaManager.previous_area.name)
	print("--------------------------------------------------")
