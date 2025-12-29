extends Equipment
class_name Ammo

@export var is_bolt: bool = false

var damage: int:
	get:
		var type_damage = 4 if not is_bolt else 8
		return type_damage + ((equipment_set) * 10)

const AMMO_NAMES := {
	EquipmentSet.STONE: "stone",
	EquipmentSet.BRONZE: "bronze",
	EquipmentSet.STEEL: "steel",
	EquipmentSet.GOLD: "gold",
	EquipmentSet.PLATINUM: "platinum",
	EquipmentSet.ORICHALCUM: "orichalcum",
	EquipmentSet.MYTHRIL: "mythril",
	EquipmentSet.ADAMANTITE: "adamantite",
	EquipmentSet.COSMIC: "cosmic"
}

func _get_base_folder() -> String:
	if is_bolt:
		return "res://assets/Base Character/Equipment/weapons/crossbows/bolts/"
	else:
		return "res://assets/Base Character/Equipment/weapons/bows/arrows/"

var texture: Texture2D:
	get:
		var name = AMMO_NAMES.get(equipment_set, "bronze")
		var folder := _get_base_folder()
		var suffix := "_bolt.png" if is_bolt else "_arrow.png"
		return load(folder + name + suffix)

func get_icon():
	var name = AMMO_NAMES.get(equipment_set, "bronze")
	var suffix := "_bolt.png" if is_bolt else "_arrow.png"
	return load("res://icons/" + name + suffix)
