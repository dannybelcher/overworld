extends Control

@onready var health_bar: ProgressBar = %HealthBar 
@onready var mana_bar: ProgressBar = %ManaBar
@onready var stamina_bar: ProgressBar = %StaminaBar
@onready var h_box_container: HBoxContainer = %HBoxContainer
@onready var grid_container: GridContainer = $GridContainer

var skill_labels := {}
var player_stats: Stats

func _ready() -> void:
	await get_tree().process_frame
	
	cache_skill_labels()
	var player = get_tree().get_first_node_in_group("player")
	if player and player.stats:
		player_stats = player.stats

		player_stats.health_changed.connect(update_display)
		player_stats.resonance_changed.connect(update_display)
		player_stats.stamina_changed.connect(update_display)
		player_stats.skill_level_changed.connect(update_skill_display)

		setup_mana_bars()
		update_display()
		update_all_skill_displays()

	else:
		show_placeholder()

func cache_skill_labels() -> void:
	pass
	for child in h_box_container.get_children():
		var skill_name = str(child.name)
		var label_node = child.get_child(1)
		skill_labels[skill_name] = label_node

func update_all_skill_displays() -> void:
	if not player_stats: 
		return
	
	for skill_name in skill_labels.keys():
		var skill_enum = get_skill_enum_from_name(skill_name)
		if skill_enum != null:
			var level = player_stats.levels[skill_enum]
			skill_labels[skill_name].text = str(level)

func update_skill_display(skill: Stats.Skill, new_level: int) -> void:
	var skill_name_upper = Stats.Skill.keys()[skill]
	var skill_name_title = skill_name_upper.capitalize()
	
	if skill_labels.has(skill_name_title):
		skill_labels[skill_name_title].text = str(new_level)

	setup_mana_bars()

func get_skill_enum_from_name(skill_name: String) -> Stats.Skill:
	match skill_name:
		"Combat": return Stats.Skill.COMBAT
		"Magic": return Stats.Skill.MAGIC
		"Mining": return Stats.Skill.MINING
		"Foraging": return Stats.Skill.FORAGING
		"Fishing": return Stats.Skill.FISHING
		"Crafting": return Stats.Skill.CRAFTING
		"Farming": return Stats.Skill.FARMING
	return Stats.Skill.COMBAT

func setup_mana_bars() -> void:
	if not player_stats:
		return

	mana_bar.min_value = 0
	mana_bar.max_value = player_stats.max_resonance
	mana_bar.value = player_stats.resonance

	health_bar.min_value = 0
	health_bar.max_value = player_stats.max_health
	health_bar.value = player_stats.health
	
	stamina_bar.min_value = 0
	stamina_bar.max_value = player_stats.max_stamina
	stamina_bar.value = player_stats.stamina

func update_display(_value = null) -> void:
	if not player_stats:
		return
	
	setup_mana_bars()

	health_bar.value = player_stats.health
	mana_bar.value = player_stats.resonance
	stamina_bar.value = player_stats.stamina

func show_placeholder() -> void:
	mana_bar.value = 0
	health_bar.value = 0
	stamina_bar.value = 0
