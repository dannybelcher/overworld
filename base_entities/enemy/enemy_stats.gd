extends Resource
class_name EnemyStats

@export var level: int = 1 :
	set(value):
		level = clamp(value, 1, 8)
		_recalculate_stats()

@export_enum("Weak", "Normal", "Elite", "Boss")
var tier: String = "Normal" :
	set(value):
		tier = value
		_recalculate_stats()

@export var attack: int = 0
@export var defense: int = 0
@export var max_health: int = 0

@export var weakness: GameManager.Element
@export var type: GameManager.Element
@export var elemental_buff: int = 1

@export var knoockback: int = 100

const BASE_ATTACK := 3
const BASE_DEFENSE := 2
const BASE_HEALTH := 25

const LEVEL_MULTIPLIER := {
	1: 1.0,
	2: 1.4,
	3: 1.8,
	4: 2.3,
	5: 3.0,
	6: 3.8,
	7: 4.7,
	8: 6.0,
}

const TIER_MULTIPLIERS := {
	"Weak":  { "attack": 0.8, "defense": 0.8, "hp": 0.8 },
	"Normal":{ "attack": 1.0, "defense": 1.0, "hp": 1.0 },
	"Elite": { "attack": 1.5, "defense": 1.3, "hp": 2.0 },
	"Boss":  { "attack": 2.0, "defense": 1.8, "hp": 2.5 }
}

func _init(_level: int = 1, _tier: String = "Normal"):
	level = clamp(_level, 1, 8)
	tier = _tier
	_recalculate_stats()

func _recalculate_stats() -> void:
	var lvl_mult = LEVEL_MULTIPLIER.get(level, 1.0)
	var tier_mult = TIER_MULTIPLIERS.get(tier, TIER_MULTIPLIERS["Normal"])

	attack = int(BASE_ATTACK * lvl_mult * tier_mult["attack"])
	defense = int(BASE_DEFENSE * lvl_mult * tier_mult["defense"])
	max_health = int(BASE_HEALTH * pow(lvl_mult, 1.2) * tier_mult["hp"])

func get_damage_taken(attacker_atk: int) -> int:
	return max(1, attacker_atk - int(defense * 0.5))
