extends Control

@export var label: Label
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var h_box_container: HBoxContainer = $HBoxContainer

var skill_labels := {}
var player_stats: Stats

func _ready() -> void:
	await get_tree().process_frame
	
	GameManager.music_mode_changed.connect(update_progress_bar_color)
	update_progress_bar_color(GameManager.music_mode)
	
	cache_skill_labels()
	
	var player = get_tree().get_first_node_in_group("player")
	if player and player.stats:
		player_stats = player.stats

		player_stats.health_changed.connect(update_display)
		player_stats.resonance_changed.connect(update_display)
		player_stats.skill_level_changed.connect(update_skill_display)

		setup_progress_bar()
		update_display()
		update_all_skill_displays()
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

	setup_progress_bar()
	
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

func _physics_process(_delta: float) -> void:
	if not player_stats:
		return
	
	if progress_bar.value >= progress_bar.max_value:
		set_progress_bar_color(GameManager.surge_color)
	else:
		match GameManager.music_mode:
			GameManager.MusicMode.MAJOR:
				set_progress_bar_color(GameManager.major_color)
			GameManager.MusicMode.MINOR:
				set_progress_bar_color(GameManager.minor_color)

func setup_progress_bar() -> void:
	if not player_stats: return
	progress_bar.min_value = player_stats.min_resonance
	progress_bar.max_value = player_stats.max_resonance
	progress_bar.value = player_stats.resonance

func update_display(_value = null) -> void:
	if not player_stats: return
	label.text = "Health: %d" % player_stats.health
	progress_bar.value = player_stats.resonance

func update_progress_bar_color(music_mode: int) -> void:
	var fill_color: Color
	match music_mode:
		GameManager.MusicMode.MAJOR:
			fill_color = GameManager.major_color
		GameManager.MusicMode.MINOR:
			fill_color = GameManager.minor_color
		_:
			var sb := progress_bar.get_theme_stylebox("fill")
			fill_color = (sb as StyleBoxFlat).bg_color if sb is StyleBoxFlat else Color.WHITE
	set_progress_bar_color(fill_color)

func set_progress_bar_color(color: Color) -> void:
	var fill_style = progress_bar.get_theme_stylebox("fill")
	if fill_style is StyleBoxFlat:
		fill_style.bg_color = color

func show_placeholder() -> void:
	label.text = "Health: --"
	progress_bar.value = 0
