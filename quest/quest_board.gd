extends StaticBody2D

@export var quests: Array[Quest]
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var panel: Panel = $BoardUI/TabContainer
@onready var panel_1: Panel = $BoardUI/TabContainer/Panel
@onready var panel_2: Panel = $BoardUI/TabContainer/Panel2
@onready var panel_3: Panel = $BoardUI/TabContainer/Panel3

func _ready() -> void:
	panel.visible = false

	
	setup_quest_board()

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

func setup_quest_board():
	var new_quest = Quest.new()
	new_quest.description = "Test description"
	new_quest.reward = 100
	new_quest.giver = "Tester"
	quests.append(new_quest)
	
	var new_quest_2 = Quest.new()

	new_quest_2.description = "Test description 2"
	new_quest_2.reward = 225
	new_quest_2.giver = "Tester 2"
	quests.append(new_quest_2)
	
	match quests.size():
		1:
			panel_1.visible = true
			panel_1.get_child(0).get_child(1).text = quests[0].description
			panel_1.get_child(0).get_child(2).text = "- " + quests[0].giver
			panel_1.get_child(0).get_child(3).get_child(2).text = str(quests[0].reward) + "G"
			return
		2: 
			panel_1.visible = true
			panel_1.get_child(0).get_child(1).text = quests[0].description
			panel_1.get_child(0).get_child(2).text = "- " + quests[0].giver
			panel_1.get_child(0).get_child(3).get_child(2).text = str(quests[0].reward) + "G"
			panel_2.visible = true
			panel_2.get_child(0).get_child(1).text = quests[1].description
			panel_2.get_child(0).get_child(2).text = "- " + quests[1].giver
			panel_2.get_child(0).get_child(3).get_child(2).text = str(quests[1].reward) + "G"
			return
		3: 
			panel_1.visible = true
			panel_1.get_child(0).get_child(1).text = quests[0].description
			panel_1.get_child(0).get_child(2).text = "- " + quests[0].giver
			panel_1.get_child(0).get_child(3).get_child(2).text = str(quests[0].reward) + "G"
			panel_2.visible = true
			panel_2.get_child(0).get_child(1).text = quests[1].description
			panel_2.get_child(0).get_child(2).text = "- " + quests[1].giver
			panel_2.get_child(0).get_child(3).get_child(2).text = str(quests[1].reward) + "G"
			panel_3.visible = true
			panel_3.get_child(0).get_child(1).text = quests[2].description
			panel_3.get_child(0).get_child(2).text = "- " + quests[2].giver
			panel_3.get_child(0).get_child(3).get_child(2).text = str(quests[2].reward) + "G"
			return
