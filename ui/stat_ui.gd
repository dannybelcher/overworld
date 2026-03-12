extends Control

@onready var health_bar: ProgressBar = %HealthBar 
@onready var mana_bar: ProgressBar = %ManaBar
@onready var stamina_bar: ProgressBar = %StaminaBar
@onready var h_box_container: HBoxContainer = %HBoxContainer
@onready var grid_container: HBoxContainer = $GridContainer

var skill_labels := {}
var player_stats: Stats

var active_effect_icons: Dictionary = {}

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
		player_stats.effect_added.connect(_on_effect_added)  
		player_stats.effect_expired.connect(_on_effect_expired)

		setup_mana_bars()
		update_display()
		update_all_skill_displays()

	else:
		show_placeholder()

func _process(delta: float) -> void:
	if not player_stats:
		return
	for effect_type in active_effect_icons.keys():
		var icon_node = active_effect_icons[effect_type]
		if not is_instance_valid(icon_node):
			continue
		var effect = player_stats._find_active_effect(effect_type)
		if effect.is_empty():
			continue
		var progress: float = effect.time_remaining / effect.duration
		var ring = icon_node.get_node_or_null("Ring")
		if ring:
			ring.progress = progress


func _on_effect_added(effect_type: Item.EffectType, icon: Texture2D, duration: float) -> void:
	if active_effect_icons.has(effect_type):
		return
		
	var container = _create_effect_icon(effect_type, icon, duration)
	grid_container.add_child(container)
	active_effect_icons[effect_type] = container

func _on_effect_expired(effect_type: Item.EffectType) -> void:
	if active_effect_icons.has(effect_type):
		var node = active_effect_icons[effect_type]
		if is_instance_valid(node):
			node.queue_free()
		active_effect_icons.erase(effect_type)

func _create_effect_icon(effect_type: Item.EffectType, icon: Texture2D, duration: float) -> Control:
	var root = Control.new()
	root.custom_minimum_size = Vector2(16, 16)
	root.name = "Effect_%d" % effect_type
	var sprite = TextureRect.new()
	sprite.name = "Icon"
	if icon:
		sprite.texture = icon
	root.add_child(sprite)

	var ring = EffectTimerRing.new()
	ring.name = "Ring"
	ring.progress = 1.0
	root.add_child(ring)

	return root
	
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
