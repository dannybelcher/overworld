@tool
extends Node2D

@export var tree_scene: PackedScene
@export var brush_radius := 100
@export var trees_per_click := 10

func _ready():
	if Engine.is_editor_hint():
		set_process_input(true)
		randomize()  # for varied tree placement

# Editor only: draw brush preview
func _draw():
	draw_circle(Vector2.ZERO, brush_radius, Color(0, 1, 0, 0.3))

func _input(event):
	if Engine.is_editor_hint() and event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			var local_mouse = to_local(get_global_mouse_position())
			paint_trees(local_mouse)

func paint_trees(pos: Vector2) -> void:
	if not tree_scene:
		return
	for i in range(trees_per_click):
		var angle = randf() * TAU
		var radius = randf() * brush_radius
		var offset = Vector2(cos(angle), sin(angle)) * radius
		var tree_instance = tree_scene.instantiate()
		tree_instance.position = pos + offset
		add_child(tree_instance)
		
		# Mark the editor scene as changed so trees persist
		if Engine.is_editor_hint():
			tree_instance.owner = self.owner  # VERY important!
			# Optional: for Godot 4, update the scene tree
			# get_tree().edited_scene_root.property_list_changed_notify()
