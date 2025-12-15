extends Node

var current_scene: PackedScene: 
	set(value):
		if current_scene != null:
			print(AreaManager.previous_area)
			AreaManager.previous_area.queue_free()
			current_scene = value
