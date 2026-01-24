extends StaticBody2D

# Each index = a physical slot on the board
@export var quests: Array[Quest] = []

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var panel: Panel = $BoardUI/TabContainer

@onready var panels: Array[Panel] = [
	$BoardUI/TabContainer/Panel,
	$BoardUI/TabContainer/Panel2,
	$BoardUI/TabContainer/Panel3
]

var titles := [
	"Help needed",
	"Help wanted",
	"Support needed",
	"Support wanted",
	"Seeking help",
	"Seeking support",
]

func _ready() -> void:
	panel.visible = false

	quests.resize(panels.size())

	setup_quest_board()
	refresh_board()
	update_sprite()


func interact() -> void:
	panel.visible = !panel.visible

func setup_quest_board() -> void:
	quests[0] = create_quest("Test description", 100, "Tester")
	quests[1] = create_quest("Test description 2", 225, "Tester 2")
	# quests[2] intentionally left empty


func create_quest(desc: String, reward: int, giver: String) -> Quest:
	var q := Quest.new()
	q.description = desc
	q.reward = reward
	q.giver = giver
	return q

func refresh_board() -> void:
	for i in panels.size():
		if quests[i] == null:
			panels[i].visible = false
		else:
			populate_panel(panels[i], quests[i])


func populate_panel(panel: Panel, quest: Quest) -> void:
	panel.visible = true

	var content = panel.get_child(0)
	content.get_child(0).text = titles.pick_random()
	content.get_child(1).text = quest.description
	content.get_child(2).text = "- " + quest.giver
	content.get_child(3).get_child(2).text = str(quest.reward) + "G"

func _on_accept_pressed(panel_num: int) -> void:
	if panel_num < 0 or panel_num >= quests.size():
		return

	var quest := quests[panel_num]
	if quest == null:
		return

	print("Added quest: %s from %s (%dG)"
		% [quest.description, quest.giver, quest.reward])

	quests[panel_num] = null
	panels[panel_num].visible = false

	update_sprite()

func update_sprite() -> void:
	var has_any_quest := false

	for q in quests:
		if q != null:
			has_any_quest = true
			break

	if has_any_quest:
		animated_sprite_2d.play("full")
		animated_sprite_2d.stop()
		animated_sprite_2d.frame = randi() % 4
	else:
		animated_sprite_2d.play("empty")
