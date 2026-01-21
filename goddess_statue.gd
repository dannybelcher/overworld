extends StaticBody2D
class_name GoddessStatue

@export var spawn_point: Marker2D
@export var goddess_npc: PackedScene

var is_summoned: bool = false
var goddess_ref: Node2D
var has_granted_favor: bool = false

var favor: int:
	set (value):
		favor = value
		grant_favor(value)
		
func _ready() -> void:
	GameManager.day_changed.connect(on_day_changed)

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
	if is_summoned: 
		goddess_ref.queue_free()
		is_summoned = false

func grant_favor(favor: int):
	if !has_granted_favor:
		has_granted_favor = true
		GameManager.active_favor = favor

func on_day_changed(new_day: int, new_day_of_week: int, new_week: int):
	has_granted_favor = false
	GameManager.active_favor = -1
	dismiss()
