class_name Stats
extends Resource

signal no_health
signal health_changed(new_health: int)
signal resonance_changed(new_resonance: int)
signal stamina_changed(new_stamina: int)
signal souls_changed(new_souls: int)
signal damage_changed(new_damage: int)
signal skill_level_changed(skill: Skill, new_level: int)
signal effect_expired(effect_type: Item.EffectType)
signal effect_added(effect_type: Item.EffectType, icon: Texture2D, duration: float)

@export_group("Basic Stats")
@export var name: String = ""
@export var max_health: int = 3: 
	set(value):
		max_health = value
		health_changed.emit(health)

@export var health: int = 3: set = set_health

@export var max_stamina: int = 100: 
	set(value):
		max_stamina = value
		stamina_changed.emit(stamina)
@export var stamina: int = 100

@export var max_souls: int = 100
@export var souls: int = 0: set = set_souls

@export var min_resonance: int = 0
@export var max_resonance: int = 100: 
	set(value):
		max_resonance = value
		resonance_changed.emit(resonance)
@export var resonance: float = 0.0: set = set_resonance
@export var resonance_build: int = 1: set = set_resonance_build
@export var mode_switch_cost: int = 15

@export var damage: int = 1: set = set_damage
@export var knockback: int = 0

@export var speed: int = 30
@export var defense_bonus: int = 0
@export var defense: int = 0

var racial_bonus_health: int = 0
var racial_bonus_resonance: int = 0
var racial_bonus_speed: int = 0
var racial_bonus_damage: int = 0
var racial_bonus_defense: int = 0

@export var gold: int = 0

@export_group("Status & Race")
enum Race { HUMAN, ELF, FROSTKIN, MER, DURN }
@export var race: Race
enum StatusEffect { HOT, COLD, POISON }
@export var current_status_effects: Array[StatusEffect] = []
var active_effects: Array[Dictionary] = []

@export var resistances: Array[GameManager.Element]
@export var weakness: GameManager.Element
@export var type: GameManager.Element: set = set_type
@export var elemental_buff: int = 1: set = set_elemental_buff


@export_group("Skills & XP")
var max_skill_level = 10
enum Skill {
	FARMING,
	WOODCUTTING,
	MINING,
	FISHING,
	FORAGING,
	CRAFTING,
	COMBAT,
	MAGIC,
}

#Heart:   FARMING, FISHING
#Body:    WOODCUTTING, MINING
#Soul:    MAGIC, COMBAT
#Mind:    CRAFTING, FORAGING


var levels := {
	Skill.COMBAT: 1,
	Skill.MAGIC: 1,
	Skill.FORAGING: 1,
	Skill.MINING: 1,
	Skill.FISHING: 1,
	Skill.CRAFTING: 1,
	Skill.FARMING: 1,
	Skill.WOODCUTTING: 1
}

var experience := {
	Skill.COMBAT: 0.0,
	Skill.MAGIC: 0.0,
	Skill.FORAGING: 0.0,
	Skill.MINING: 0.0,
	Skill.FISHING: 0.0,
	Skill.CRAFTING: 0.0,
	Skill.FARMING: 0.0,
	Skill.WOODCUTTING: 0.0
}

var race_xp_modifiers := {
	Race.HUMAN: {Skill.COMBAT:1.05, Skill.MAGIC:1.05, Skill.FORAGING:1.05, Skill.MINING:1.05, Skill.FISHING:1.05, Skill.CRAFTING:1.05, Skill.FARMING:1.05, Skill.WOODCUTTING:1.05},
	Race.ELF: {Skill.COMBAT:1.0, Skill.MAGIC:1.20, Skill.FORAGING:1.0, Skill.MINING:1.0, Skill.FISHING:1.0, Skill.CRAFTING:1.20, Skill.FARMING:1.0, Skill.WOODCUTTING:1.0},
	Race.FROSTKIN: {Skill.COMBAT:1.0, Skill.MAGIC:1.0, Skill.FORAGING:1.20, Skill.MINING:1.0, Skill.FISHING:1.0, Skill.CRAFTING:1.0, Skill.FARMING:1.0, Skill.WOODCUTTING:1.20},
	Race.MER: {Skill.COMBAT:1.20, Skill.MAGIC:1.0, Skill.FORAGING:1.0, Skill.MINING:1.0, Skill.FISHING:1.20, Skill.CRAFTING:1.0, Skill.FARMING:1.0, Skill.WOODCUTTING:1.0},
	Race.DURN: {Skill.COMBAT:1.0, Skill.MAGIC:1.0, Skill.FORAGING:1.0, Skill.MINING:1.20, Skill.FISHING:1.0, Skill.CRAFTING:1.0, Skill.FARMING:1.20, Skill.WOODCUTTING:1.0}
}

@export_group("Enemy Stats")
enum EnemyTier { WEAK, NORMAL, STRONG, ELITE, BOSS } 
@export var is_enemy: bool = false
@export var tier: EnemyTier
@export_range(1, 10, 1.0) var level: float = 1

func set_health(value: int) -> void:
	var old_health = health
	health = clamp(value, 0, max_health)
	if old_health != health:
		health_changed.emit(health)
		if health <= 0:
			no_health.emit()

func set_stamina(value: int) -> void:
	var old_stamina = stamina
	stamina = clamp(value, 0, max_stamina)
	if old_stamina != stamina:
		stamina_changed.emit(stamina)
			
func set_resonance(value: float) -> void:
	var old_resonance = resonance
	resonance = clamp(value, min_resonance, max_resonance)
	if old_resonance != resonance:
		resonance_changed.emit(resonance)

func set_souls(value: int) -> void:
	var old_souls = souls
	souls = clamp(value, 0, max_souls)
	if old_souls != souls:
		souls_changed.emit(souls)
		
func set_resonance_build(value: int) -> void:
	resonance_build = value

func set_type(value: int) -> void:
	type = value

func set_elemental_buff(value: int) -> void:
	elemental_buff = value

func set_damage(value: int) -> void:
	var old_damage = damage
	damage = max(0, value)
	if old_damage != damage:
		damage_changed.emit(damage)

func set_level(value: int) -> void:
	level = max(1, value)
	if is_enemy:
		apply_enemy_stats()

func set_tier(value: int) -> void:
	tier = max(0, value)
	if is_enemy:
		apply_enemy_stats()

func apply_enemy_stats():
	var tier_multiplier = 1.0 + tier * 0.25
	max_health = int(20 * level * tier_multiplier)
	damage = int(5 * level * tier_multiplier)
	defense = int(1  * level * tier_multiplier)
	speed = 30 + int(level * 0.5)
	health = max_health

func get_xp_for_level(level: int) -> int:
	return int(150 * pow(level, 1.7))

func get_xp_modifier(skill: Skill) -> float:
	if GameManager.active_favor == skill:
		return race_xp_modifiers[race][skill] + 0.1
	return race_xp_modifiers[race][skill]

func add_experience(skill: Skill, amount: float) -> void:
	var modifier = get_xp_modifier(skill)
	var adjusted_xp = amount * modifier
	experience[skill] += adjusted_xp
	check_level_up(skill)

func check_level_up(skill: Skill) -> void:
	var current_level = levels[skill]
	var prev_level = current_level
	var xp_needed = get_xp_for_level(current_level)
	while experience[skill] >= xp_needed:
		experience[skill] -= xp_needed
		levels[skill] += 1
		current_level = levels[skill]
		xp_needed = get_xp_for_level(current_level)

	if levels[skill] >= max_skill_level:
		levels[skill] = max_skill_level
	
	if prev_level != current_level:
		build_resonance(15)
		
	calculate_combat_stats()

func get_xp_to_next_level(skill: Skill) -> int:
	return get_xp_for_level(levels[skill]) - experience[skill]

func apply_racial_starting_levels():
	if is_enemy:
		return

	match race:
			Race.HUMAN:
				racial_bonus_health = 20
			Race.ELF:
				racial_bonus_resonance = 20
				add_resistance(GameManager.Element.FIRE)
			Race.FROSTKIN:
				racial_bonus_speed = 5
				add_resistance(GameManager.Element.ICE)
			Race.MER:
				racial_bonus_damage = 2
				add_resistance(GameManager.Element.WATER)
			Race.DURN:
				racial_bonus_defense = 2
				add_resistance(GameManager.Element.LIGHTNING)

func add_resistance(new_type: GameManager.Element):
	if resistances.has(new_type):
		return
	else:
		resistances.append(new_type)

func remove_resistance(new_type: GameManager.Element):
	if race == Race.ELF and new_type == GameManager.Element.FIRE:
		return
	if race == Race.FROSTKIN and new_type == GameManager.Element.ICE:
		return
	if race == Race.MER and new_type == GameManager.Element.WATER:
		return
	if race == Race.DURN and new_type == GameManager.Element.LIGHTNING:
		return 
	if not resistances.has(new_type):
		return
	resistances.erase(new_type)

func calculate_combat_stats() -> void:
	if is_enemy:
		return
	
	max_health = 50 + (10 * levels[Skill.COMBAT])
	max_resonance = 50 + (10 * levels[Skill.MAGIC])
	max_stamina = 50 + (10 * levels[Skill.FARMING])
	speed = 50 + (2 * levels[Skill.FORAGING])

	max_health += racial_bonus_health
	max_resonance += racial_bonus_resonance
	speed += racial_bonus_speed

	health = max_health
	resonance = max_resonance *.25
	stamina = max_stamina
	for skill in Skill.values():
		skill_level_changed.emit(skill, levels[skill])
	
func add_health(i: int) -> void:
	set_health(health + i)

func add_resonance(i: float) -> void:
	set_resonance(resonance + i)

func add_stamina(i: float) -> void:
	set_stamina(stamina + i)

func add_souls(i: int) -> void:
	set_souls(souls + i)

func build_resonance(i: float):
	add_resonance(i * resonance_build)

func add_effect(effect_type: Item.EffectType, amount: float, duration: float, icon: Texture2D = null) -> bool:
	var existing_effect = _find_active_effect(effect_type)
	
	if existing_effect:
		print("cannot stack effects")
		return false
	else:
		var new_effect = {
			"type": effect_type,
			"amount": amount,
			"duration": duration,
			"time_remaining": duration,
			"icon": icon
		}
		active_effects.append(new_effect)
		_apply_effect_modifier(effect_type, amount, true)
		effect_added.emit(effect_type, icon, duration)
		return true
		
func _find_active_effect(effect_type: Item.EffectType) -> Dictionary:
	for effect in active_effects:
		if effect.type == effect_type:
			return effect
	return {}

func has_effect(effect_type: Item.EffectType) -> bool:
	for effect in active_effects:
		if effect.type == effect_type:
			return true
	return false
	
func _apply_effect_modifier(effect_type: Item.EffectType, amount: float, is_adding: bool) -> void:
	var modifier = amount if is_adding else -amount
	match effect_type:
		Item.EffectType.HEALTH:
			add_health(int(modifier))
		Item.EffectType.STAMINA:
			add_stamina(modifier)
		Item.EffectType.RESONANCE:
			add_resonance(modifier)
		Item.EffectType.RESONANCE_BUILD:
			resonance_build += int(modifier)
		Item.EffectType.MAX_HEALTH:
			max_health += int(modifier)
			if not is_adding:
				add_health(0)
		Item.EffectType.MAX_STAMINA:
			max_stamina += int(modifier)
			if not is_adding:
				add_stamina(0)
		Item.EffectType.MAX_RESONANCE:
			max_resonance += int(modifier)
			if not is_adding:
				add_resonance(0)
		Item.EffectType.MAX_SPEED:
			speed += int(modifier)
		Item.EffectType.ATTACK:
			damage += int(modifier)
		Item.EffectType.DEFENSE:
			defense += int(modifier)

func update_effects(delta_time: float) -> void:
	var effects_to_remove: Array[int] = []
	
	for i in range(active_effects.size() - 1, -1, -1):
		var effect = active_effects[i]
		effect.time_remaining -= delta_time

		if effect.time_remaining <= 0:
			_apply_effect_modifier(effect.type, effect.amount, false)
			effect_expired.emit(effect.type)
			active_effects.remove_at(i)

func get_active_effects() -> Array[Dictionary]:
	return active_effects.duplicate()

func remove_effect(effect_type: Item.EffectType) -> bool:
	for i in range(active_effects.size()):
		if active_effects[i].type == effect_type:
			_apply_effect_modifier(effect_type, active_effects[i].amount, false)
			active_effects.remove_at(i)
			effect_expired.emit(effect_type)
			return true
	return false

func clear_all_effects() -> void:
	for effect in active_effects:
		_apply_effect_modifier(effect.type, effect.amount, false)
	active_effects.clear()
