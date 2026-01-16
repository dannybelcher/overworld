extends StaticBody2D
class_name GoddessStatue

@export var spawn_point: Marker2D
@export var goddess_npc: PackedScene

var is_summoned: bool = false
var goddess_ref: Node2D
func interact():
	DialogueManager.show_dialogue_balloon(load("res://dialogue/goddess_statue.dialogue"), str(is_summoned))

func summon():
	if !is_summoned:
		goddess_ref = goddess_npc.instantiate()
		goddess_ref.initialize()
		goddess_ref.position = spawn_point.position
		add_child(goddess_ref)
		is_summoned = true

func dismiss():
	goddess_ref.queue_free()
	is_summoned = false
