extends Equipment
class_name Ammo

@export var is_bolt: bool = false

var damage: int:
	get:
		return (equipment_set + 1) * 2

const AMMO_NAMES := {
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

#sprite_sheet: Texture2D:
	#get:
		#var name = AMMO_NAMES.get(equipment_set, "bronze")
		#var folder := _get_base_folder()
		#var suffix := "_bolt_master_sheet.png" if is_bolt else "_arrow_master_sheet.png"
		#return load(folder + name + suffix)
