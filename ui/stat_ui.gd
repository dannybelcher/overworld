extends Control

@export var label: Label
@onready var progress_bar: ProgressBar = $ProgressBar

var player_stats: Stats

func _ready() -> void:
	await get_tree().process_frame
	
	GameManager.music_mode_changed.connect(update_progress_bar_color)
	update_progress_bar_color(GameManager.music_mode)

	var player = get_tree().get_first_node_in_group("player")
	if player and player.stats:
		player_stats = player.stats
		player_stats.health_changed.connect(update_display)
		player_stats.resonance_changed.connect(update_display)
		setup_progress_bar()
		update_display()
	else:
		show_placeholder()

func _physics_process(_delta: float) -> void:
	if not player_stats:
		return
	
	if progress_bar.value >= progress_bar.max_value:
		set_progress_bar_color(GameManager.surge_color)
	else:
		# Use current music mode color
		match GameManager.music_mode:
			GameManager.MusicMode.MAJOR:
				set_progress_bar_color(GameManager.major_color)
			GameManager.MusicMode.MINOR:
				set_progress_bar_color(GameManager.minor_color)
# Helpers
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
			# Safe fallback to current fill bg color if it's a StyleBoxFlat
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
