extends Item
class_name Equipment

@export var status_effects: Array[Stats.StatusEffect]
@export var health_effect: int
@export var resonance_effect: int

@export var defense_effect: int:
	get:
		if item_type == ItemType.BOOTS or item_type == ItemType.GLOVES:
			return equipment_set + 1
		elif item_type == ItemType.ARMOR:
			return equipment_set + 2
		return 0

enum EquipmentSet { BRONZE, IRON, GOLD, PLATINUM, MER, FROSTKIN, ELVEN, COSMIC }
@export var equipment_set: EquipmentSet = EquipmentSet.BRONZE

var is_primary_color: bool:
	get:
		return item_type == ItemType.ARMOR
		
const EQUIPMENT_COLORS := {
	EquipmentSet.BRONZE: Color(0.8, 0.5, 0.2),
	EquipmentSet.IRON: Color(0.7, 0.7, 0.7),
	EquipmentSet.GOLD: Color(1.0, 0.84, 0.0),
	EquipmentSet.PLATINUM: Color(0.9, 0.9, 1.0),
	EquipmentSet.MER: Color(0.2, 0.9, 0.75),
	EquipmentSet.FROSTKIN: Color(0.6, 0.8, 1.0),
	EquipmentSet.ELVEN: Color(0.9, 0.3, 0.3),
	EquipmentSet.COSMIC: Color(0.5, 0.35, 0.9)
}

var color: Color:
	get:
		var primary: Color = EQUIPMENT_COLORS.get(equipment_set, Color.WHITE)
		return primary if is_primary_color else primary.darkened(0.25)

func _init() -> void:
	color = color
