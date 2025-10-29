class_name Stats
extends Resource

# --- Signals ---
signal no_health
signal health_changed(new_health: int)
signal resonance_changed(new_resonance: int)
signal damage_changed(new_damage: int)

# --- Exports ---
@export var name: String = ""
@export var max_health: int = 3
@export var health: int = 3: set = set_health

@export var min_resonance: = 0
@export var max_resonance: = 100
@export var resonance = 0.0: set = set_resonance
@export var resonance_build: = 1: set = set_resonance_build
@export var mode_switch_cost: = 15

@export var damage: int = 1: set = set_damage
@export var knockback: int = 0

@export var speed: int = 0
@export var defense: int = 0
@export var attack: int = 0

@export var weakness: GameManager.Element
@export var type: GameManager.Element: set = set_type
@export var elemental_buff: int = 1: set = set_elemental_buff

@export var gold: int

enum StatusEffect { HOT, COLD, POISON, HOT_RESIST, COLD_RESIST, POISON_RESIST}
@export var current_status_effects: Array[StatusEffect] = []

enum Race { HUMAN, ELF, FROSTKIN, MER }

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

func add_health(i: int):
	var old_health = health
	health = clamp(health + i, 0, max_health)
	if old_health != health:
		health_changed.emit(health)
		if health <= 0:
			no_health.emit()
			
func add_resonance(i: float) -> void:
	set_resonance(resonance + i)
