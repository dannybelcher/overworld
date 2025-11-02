class_name Stats
extends Resource

signal no_health
signal health_changed(new_health: int)
signal resonance_changed(new_resonance: int)
signal damage_changed(new_damage: int)
signal skill_level_changed(skill: Skill, new_level: int)

@export_group("Basic Stats")
@export var name: String = ""
@export var max_health: int = 3
@export var health: int = 3: set = set_health

@export var min_resonance: int = 0
@export var max_resonance: int = 100
@export var resonance: float = 0.0: set = set_resonance
@export var resonance_build: int = 1: set = set_resonance_build
@export var mode_switch_cost: int = 15

@export var damage: int = 1: set = set_damage
@export var knockback: int = 0

@export var speed: int = 30
@export var defense: int = 0
@export var attack: int = 0

@export var weakness: GameManager.Element
@export var type: GameManager.Element: set = set_type
@export var elemental_buff: int = 1: set = set_elemental_buff

@export var gold: int = 0

@export_group("Status & Race")
enum StatusEffect { HOT, COLD, POISON, HOT_RESIST, COLD_RESIST, POISON_RESIST }
@export var current_status_effects: Array[StatusEffect] = []

enum Race { HUMAN, ELF, FROSTKIN, MER, DURN }
@export var race: Race

@export_group("Skills & XP")
var max_skill_level = 10
enum Skill {
	COMBAT,
	MAGIC,
	FORAGING,
	MINING,
	FISHING,
	CRAFTING,
	FARMING,
	WOODCUTTING
}

var levels := {
	Skill.COMBAT: 0,
	Skill.MAGIC: 0,
	Skill.FORAGING: 0,
	Skill.MINING: 0,
	Skill.FISHING: 0,
	Skill.CRAFTING: 0,
	Skill.FARMING: 0,
	Skill.WOODCUTTING: 0
}

var experience := {
	Skill.COMBAT: 0,
	Skill.MAGIC: 0,
	Skill.FORAGING: 0,
	Skill.MINING: 0,
	Skill.FISHING: 0,
	Skill.CRAFTING: 0,
	Skill.FARMING: 0,
	Skill.WOODCUTTING: 0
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
@export_range(1, 10, 1.0) var level: int = 1

# --- Methods ---
func set_health(value: int) -> void:
	var old_health = health
	health = clamp(value, 0, max_health)
	if old_health != health:
		health_changed.emit(health)
		if health <= 0:
			no_health.emit()

func set_resonance(value: float) -> void:
	var old_resonance = resonance
	resonance = clamp(value, min_resonance, max_resonance)
	if old_resonance != resonance:
		resonance_changed.emit(resonance)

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
	attack = int(5 * level * tier_multiplier)
	defense = int(3 * level * tier_multiplier)
	speed = 20 + int(level * 0.5)
	damage = attack
	health = max_health

func get_xp_for_level(level: int) -> int:
	return int(150 * pow(level, 1.7))

func get_xp_modifier(skill: Skill) -> float:
	return race_xp_modifiers[race][skill]

func add_experience(skill: Skill, amount: int) -> void:
	var modifier = get_xp_modifier(skill)
	var adjusted_xp = round(amount * modifier)
	experience[skill] += adjusted_xp
	check_level_up(skill)

func check_level_up(skill: Skill) -> void:
	var current_level = levels[skill]
	var xp_needed = get_xp_for_level(current_level)
	while experience[skill] >= xp_needed:
		experience[skill] -= xp_needed
		levels[skill] += 1
		current_level = levels[skill]
		xp_needed = get_xp_for_level(current_level)

	if levels[skill] >= max_skill_level:
		levels[skill] = max_skill_level

	calculate_combat_stats()

func get_xp_to_next_level(skill: Skill) -> int:
	return get_xp_for_level(levels[skill]) - experience[skill]

func apply_racial_starting_levels():
	if is_enemy:
		return
	match race:
		Race.HUMAN:
			for skill in Skill.values():
				levels[skill] += 2
		Race.ELF:
			levels[Skill.MAGIC] += 8
			levels[Skill.CRAFTING] += 8
		Race.FROSTKIN:
			levels[Skill.WOODCUTTING] += 8
			levels[Skill.FORAGING] += 8
		Race.MER:
			levels[Skill.COMBAT] += 8
			levels[Skill.FISHING] += 8
		Race.DURN:
			levels[Skill.MINING] += 8
			levels[Skill.FARMING] += 8
		   
func calculate_combat_stats() -> void:
	if is_enemy:
		return
	attack = int(levels[Skill.COMBAT] * 1.0 + levels[Skill.CRAFTING] * 0.5)
	defense = int(levels[Skill.MINING] * 1.0 + levels[Skill.WOODCUTTING] * 0.5)
	speed = 30 + int(levels[Skill.FORAGING] * 1.0 + levels[Skill.FISHING] * 0.5)
	max_resonance = 100 + int(levels[Skill.MAGIC] * 1.5 + levels[Skill.FARMING] * 0.5)

	for skill in Skill.values():
		skill_level_changed.emit(skill, levels[skill])

func debug_print():
	print("Enemy L", level, " (", tier, ") => ATK:", attack, " DEF:", defense, " HP:", max_health)

func add_health(i: int) -> void:
	set_health(health + i)

func add_resonance(i: float) -> void:
	set_resonance(resonance + i)
