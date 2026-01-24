extends StaticBody2D

@export var quests: Array[Quest]
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var tab_container: TabContainer = $BoardUI/TabContainer

func _ready() -> void:
	tab_container.visible = false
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
	tab_container.visible = !tab_container.visible
	pass
