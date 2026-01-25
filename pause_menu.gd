extends Control
@onready var tab_container: TabContainer = $TabContainer
const BACKPACK_ICON = preload("uid://be3fn4bai5uqj")
const RELATIONSHIP_ICON = preload("uid://dby4jdx3kcvvx")
const SETTING_ICON = preload("uid://bvhtuue2u2amv")
const PAPERS_ICON = preload("uid://cgfxx2jt0fnk2")
const SAVE_LOAD_ICON = preload("uid://d0dpvquvb78mr")
const START_SCREEN = preload("uid://cjofx7uarid47")
const EMPTY_STAR_ICON = preload("uid://cddmy3smdoc55")
const HALF_STAR_ICON = preload("uid://ce38mxmt5782y")
const STAR_ICON = preload("uid://6dexhg77ssa5")

@onready var load: Button = $TabContainer/SaveLoad/VBoxContainer/Load
@onready var quit_title: Button = $TabContainer/SaveLoad/VBoxContainer/QuitTitle
@onready var quit_desktop: Button = $TabContainer/SaveLoad/VBoxContainer/QuitDesktop
@onready var master_vol: HSlider = $TabContainer/Settings/MasterVol
@onready var music_vol: HSlider = $TabContainer/Settings/MusicVol
@onready var sfx_vol: HSlider = $TabContainer/Settings/SFXVol
@onready var farming: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Farming"
@onready var woodcutting: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Woodcutting"
@onready var mining: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Mining"
@onready var fishing: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Fishing"
@onready var foraging: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Foraging"
@onready var crafting: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Crafting"
@onready var combat: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Combat"
@onready var magic: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Magic"
@onready var health: Label = $"TabContainer/Skills and Stats/Stats/HBoxContainer/Health"
@onready var resonance: Label = $"TabContainer/Skills and Stats/Stats/HBoxContainer2/Resonance"
@onready var stamina: Label = $"TabContainer/Skills and Stats/Stats/HBoxContainer3/Stamina"
@onready var speed: Label = $"TabContainer/Skills and Stats/Stats/HBoxContainer4/Speed"
@onready var defense: Label = $"TabContainer/Skills and Stats/Stats/HBoxContainer5/Defense"
@onready var buffs: Label = $"TabContainer/Skills and Stats/Stats/HBoxContainer6/Buffs"
@onready var debuffs: Label = $"TabContainer/Skills and Stats/Stats/HBoxContainer7/Debuffs"
@onready var quest_box: VBoxContainer = %QuestBox


var player: Player
var skill_containers := {}

func initialize() -> void:
	player = (get_tree().get_first_node_in_group("player") as Player)
	player.stats.skill_level_changed.connect(_update_skill_level)
	player.stats.health_changed.connect(_update_health)
	player.stats.resonance_changed.connect(_update_resonance)
	player.stats.stamina_changed.connect(_update_stamina)
	var tab_bar := tab_container.get_tab_bar()
	tab_bar.theme = null
	
	tab_container.set_tab_icon(0, BACKPACK_ICON)
	tab_container.set_tab_icon(1, RELATIONSHIP_ICON)
	tab_container.set_tab_icon(2, STAR_ICON)
	tab_container.set_tab_icon(3, PAPERS_ICON)
	tab_container.set_tab_icon(4, SAVE_LOAD_ICON)
	tab_container.set_tab_icon(5, SETTING_ICON)
	
	tab_container.set_tab_title(0, "")
	tab_container.set_tab_title(1, "")
	tab_container.set_tab_title(2, "")
	tab_container.set_tab_title(3, "")
	tab_container.set_tab_title(4, "")
	tab_container.set_tab_title(5, "")
	
	QuestManager.update_quests.connect(on_quest_update)
	
	setup_skill_stars()
	_update_health(player.stats.health)
	_update_resonance(player.stats.resonance)
	_update_stamina(player.stats.stamina)


func setup_skill_stars() -> void:
	skill_containers = {
		player.stats.Skill.FARMING: farming,
		player.stats.Skill.WOODCUTTING: woodcutting,
		player.stats.Skill.MINING: mining,
		player.stats.Skill.FISHING: fishing,
		player.stats.Skill.FORAGING: foraging,
		player.stats.Skill.CRAFTING: crafting,
		player.stats.Skill.COMBAT: combat,
		player.stats.Skill.MAGIC: magic
	}
	
	for skill in skill_containers.keys():
		create_star_display(skill_containers[skill], skill)

func create_star_display(skill_hbox: HBoxContainer, skill: int) -> void:
	var grid_container: GridContainer = null
	for child in skill_hbox.get_children():
		if child is GridContainer:
			grid_container = child
			break
	
	if not grid_container:
		return
	
	for child in grid_container.get_children():
		child.queue_free()
	
	for i in range(5):
		var star = TextureRect.new()
		star.texture = EMPTY_STAR_ICON
		star.name = "Star" + str(i)
		grid_container.add_child(star)
	
	update_skill_stars(skill)

func update_skill_stars(skill: int) -> void:
	if not player or not skill_containers.has(skill):
		return
	
	var level = player.stats.levels[skill]
	var container = skill_containers[skill]
	
	var grid_container: GridContainer = null
	for child in container.get_children():
		if child is GridContainer:
			grid_container = child
			break
	
	if not grid_container:
		return
	
	var half_stars = level
	
	for i in range(5):
		var star = grid_container.get_node_or_null("Star" + str(i))
		if not star:
			continue
		
		var stars_filled = half_stars - (i * 2)
		
		if stars_filled >= 2:
			star.texture = STAR_ICON
		elif stars_filled == 1:
			star.texture = HALF_STAR_ICON
		else:
			star.texture = EMPTY_STAR_ICON

func _on_quit_desktop_pressed() -> void:
	get_tree().quit()

func _on_vol_drag_ended(value_changed: bool) -> void:
	var music_player := get_tree().get_first_node_in_group("music_manager") as AudioStreamPlayer
	
	if music_player:
		var db := slider_to_db(music_vol.value)
		music_player.volume_db = db
	
func slider_to_db(slider_value: float) -> float:
	var normalized := slider_value / 1200.0
	return linear_to_db(normalized)

func _update_skill_level(skill: Stats.Skill, new_level: int):
	update_skill_stars(skill)

func _update_health(new_health: int):
	health.text = str(player.stats.health) + "/" + str(player.stats.max_health)
func _update_resonance(new_resonance: int):
	resonance.text = str(player.stats.resonance) + "/" + str(player.stats.max_resonance)
func _update_stamina(new_stamina: int):
	stamina.text = str(player.stats.stamina) + "/" + str(player.stats.max_stamina)

func on_quest_update(quests: Array[Quest]) -> void:
	for child in quest_box.get_children():
		child.queue_free()

	for quest in quests:
		var v_box := VBoxContainer.new()

		var quest_giver := Label.new()
		quest_giver.text = quest.giver

		var quest_task := Label.new()
		quest_task.text = ""

		if quest.required_items.size() > 0:
			quest_task.text += "Bring:\n"
			for item in quest.required_items:
				var needed := quest.required_items[item]
				var current = quest.collected_items.get(item, 0)
				quest_task.text += "- %s %d / %d\n" % [
					item.name,
					current,
					needed
				]

		# Enemies
		if quest.required_enemies.size() > 0:
			quest_task.text += "Defeat:\n"
			for enemy_name in quest.required_enemies:
				var needed := quest.required_enemies[enemy_name]
				var current = quest.killed_enemies.get(enemy_name, 0)
				quest_task.text += "- %s %d / %d\n" % [
					enemy_name,
					current,
					needed
				]

		var quest_reward := Label.new()
		quest_reward.text = "Reward: %dG\n\n" % quest.reward_gold

		v_box.add_child(quest_giver)
		v_box.add_child(quest_task)
		v_box.add_child(quest_reward)

		quest_box.add_child(v_box)
