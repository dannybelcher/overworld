extends Control

@onready var health_bar: ProgressBar = $HealthBar 
@onready var mana_bar: ProgressBar = $ManaBar
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var h_box_container: HBoxContainer = $HBoxContainer

var skill_labels := {}
var player_stats: Stats

func _ready() -> void:
	await get_tree().process_frame
	
	cache_skill_labels()
	health_bar.add_theme_stylebox_override("fill", health_bar.get_theme_stylebox("fill").duplicate())
	mana_bar.add_theme_stylebox_override("fill", mana_bar.get_theme_stylebox("fill").duplicate())
	stamina_bar.add_theme_stylebox_override("fill", mana_bar.get_theme_stylebox("fill").duplicate())
	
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

		set_health_bar_color(Color.RED)
		set_mana_bar_color(Color.BLUE)
		set_stamina_bar_color(Color.GREEN)

	else:
		show_placeholder()

func cache_skill_labels() -> void:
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

func update_display(_value = null) -> void:
	if not player_stats:
		return

	health_bar.value = player_stats.health
	mana_bar.value = player_stats.resonance
	stamina_bar.value = player_stats.stamina

	set_health_bar_color(Color.RED)
	set_mana_bar_color(Color.BLUE)
	set_stamina_bar_color(Color.GREEN)

func set_health_bar_color(color: Color) -> void:
	var fill_style = health_bar.get_theme_stylebox("fill")
	if fill_style is StyleBoxFlat:
		fill_style.bg_color = color

func set_mana_bar_color(color: Color) -> void:
	var fill_style = mana_bar.get_theme_stylebox("fill")
	if fill_style is StyleBoxFlat:
		fill_style.bg_color = color

func set_stamina_bar_color(color: Color) -> void:
	var fill_style = stamina_bar.get_theme_stylebox("fill")
	if fill_style is StyleBoxFlat:
		fill_style.bg_color = color

func show_placeholder() -> void:
	mana_bar.value = 0
	health_bar.value = 0
	stamina_bar.value = 0
