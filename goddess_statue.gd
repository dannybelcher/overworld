extends StaticBody2D
class_name GoddessStatue

@export var spawn_point: Marker2D
@export var goddess_npc: PackedScene

func interact():
	DialogueManager.show_dialogue_balloon(load("res://dialogue/goddess_statue.dialogue"), "start")

func summon():
	print(9)
	var npc = goddess_npc.instantiate()
	npc.position = spawn_point.position
	add_child(npc)
	
