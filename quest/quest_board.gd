extends StaticBody2D

@export var quests: Array[Quest]
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var panel: Panel = $BoardUI/TabContainer

func _ready() -> void:
	panel.visible = false
	var new_quest = Quest.new()
	new_quest.description = ""
	
	quests.append(new_quest)
	if not quests.size():
		animated_sprite_2d.play("empty")
	else:
		animated_sprite_2d.play("full")
		animated_sprite_2d.stop()
		animated_sprite_2d.frame = randi() % 4


func _process(delta: float) -> void:
	if not quests.size():
		animated_sprite_2d.play("empty")

func interact():
	panel.visible = !panel.visible
	pass
