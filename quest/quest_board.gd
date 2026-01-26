extends StaticBody2D

@export var quests: Array[Quest] = []

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var panel: Panel = $BoardUI/TabContainer

@onready var panels: Array[PanelContainer] = [
	$BoardUI/TabContainer/Panel,
	$BoardUI/TabContainer/Panel2,
	$BoardUI/TabContainer/Panel3
]

var titles = {
	"neutral":[
		"Help needed",
		"Help wanted",
		"Help requested",
		"Seeking help",
		"Seeking support",
		"Assistance required",
		"Assistance requested",
		"Request for aid",
		"Request posted",
		"Notice",
		"Public request",
		"Open request",
		"Job available",
		"Work available",
		"Task available",
	]
}

func _ready() -> void:
	panel.visible = false

	quests.resize(panels.size())

	setup_quest_board()
	refresh_board()
	update_sprite()

func interact() -> void:
	panel.visible = !panel.visible
	get_tree().get_first_node_in_group("player").can_move = !panel.visible
func setup_quest_board() -> void:
	quests[0] = create_quest("Test description", 100, "Tester", 
	{
		preload("uid://4j5pcjiogb45"): 10, 
		preload("uid://dg3e7kd33a733"): 10,
		preload("uid://y3j03h85o4mn"): 10
	})
	quests[1] = create_quest("To anyone reading this, I would be extremely thankful if someone could bring me 5 things of basil and get rid of the goblins that have been terrorizing the mines behind my house.", 225, "Tester 2", {preload("uid://d0lxkivgn3sbe"): 5}, {"Goblin": 10})
	quests[2] = create_quest("Test description 3", 445, "Tester 3", {preload("uid://4j5pcjiogb45"): 10})

func create_quest(desc: String, reward: int, giver: String, required_items: Dictionary[Item, int] = {}, required_enemies: Dictionary[String, int] = {}) -> Quest:
	var q := Quest.new()
	q.description = desc
	q.reward_gold = reward
	q.giver = giver
	
	if required_enemies != {}:
		q.required_enemies = required_enemies
	if required_items != {}:
		q.required_items = required_items
		
	q.title = titles["neutral"].pick_random()
	return q

func refresh_board() -> void:
	for i in panels.size():
		if quests[i] == null:
			panels[i].visible = false
		else:
			populate_panel(panels[i], quests[i])

func populate_panel(panel: PanelContainer, quest: Quest) -> void:
	panel.visible = true

	var content = panel.get_child(0)
	content.get_child(0).text = quest.title
	content.get_child(1).text = quest.description
	content.get_child(2).text = "- " + quest.giver
	content.get_child(3).get_child(2).text = str(quest.reward_gold) + "G"

func _on_accept_pressed(panel_num: int) -> void:
	if panel_num < 0 or panel_num >= quests.size():
		return

	var quest := quests[panel_num]
	if quest == null:
		return

	QuestManager.add_quest(quest)
	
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
