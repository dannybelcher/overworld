extends Control

@export var label: Label
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var h_box_container: HBoxContainer = $HBoxContainer

# Cache the skill label nodes
var skill_labels := {}
var player_stats: Stats

func _ready() -> void:
	print("[UI] _ready() called")
	await get_tree().process_frame
	
	GameManager.music_mode_changed.connect(update_progress_bar_color)
	update_progress_bar_color(GameManager.music_mode)
	
	# Cache skill label references
	cache_skill_labels()
	
	var player = get_tree().get_first_node_in_group("player")
	if player and player.stats:
		player_stats = player.stats
		print("[UI] Player stats found, connecting signals...")
		player_stats.health_changed.connect(update_display)
		player_stats.resonance_changed.connect(update_display)
		player_stats.skill_level_changed.connect(update_skill_display)
		print("[UI] skill_level_changed signal connected!")
		setup_progress_bar()
		update_display()
		update_all_skill_displays()
	else:
		print("[UI] No player or player.stats found!")
		show_placeholder()

func cache_skill_labels() -> void:
	print("[UI] Caching skill labels...")
	for child in h_box_container.get_children():
		var skill_name = str(child.name)
		var label_node = child.get_child(1)
		skill_labels[skill_name] = label_node
		print("[UI] Cached label for: ", skill_name)
	print("[UI] Total labels cached: ", skill_labels.size())

func update_all_skill_displays() -> void:
	print("[UI] update_all_skill_displays called")
	if not player_stats: 
		print("[UI] No player_stats!")
		return
	
	for skill_name in skill_labels.keys():
		var skill_enum = get_skill_enum_from_name(skill_name)
		if skill_enum != null:
			var level = player_stats.levels[skill_enum]
			skill_labels[skill_name].text = str(level)
			print("[UI] Set ", skill_name, " to level ", level)

func update_skill_display(skill: Stats.Skill, new_level: int) -> void:
	print("[UI] *** update_skill_display called! *** Skill: ", Stats.Skill.keys()[skill], ", New Level: ", new_level)
	var skill_name_upper = Stats.Skill.keys()[skill]
	var skill_name_title = skill_name_upper.capitalize()
	
	if skill_labels.has(skill_name_title):
		skill_labels[skill_name_title].text = str(new_level)
		print("[UI] Updated ", skill_name_title, " label to: ", new_level)
	else:
		print("[UI] WARNING: No label found for ", skill_name_title)
		print("[UI] Available labels: ", skill_labels.keys())

func get_skill_enum_from_name(skill_name: String) -> Stats.Skill:
	match skill_name:
		"Combat": return Stats.Skill.COMBAT
		"Magic": return Stats.Skill.MAGIC
		"Mining": return Stats.Skill.MINING
		"Foraging": return Stats.Skill.FORAGING
		"Fishing": return Stats.Skill.FISHING
		"Crafting": return Stats.Skill.CRAFTING
		"Farming": return Stats.Skill.FARMING
	print("[UI] WARNING: Unknown skill name: ", skill_name)
	return Stats.Skill.COMBAT

func _physics_process(_delta: float) -> void:
	if not player_stats:
		return
	
	# Only handle progress bar color changes here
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
