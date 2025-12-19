extends Item
class_name WeaponItem

enum WeaponClass { DAGGER, SWORD, SPEAR, BOW, CROSSBOW, HAMMER, WAND }
@export var damage: float:
	get:
		return (weapon_class * 2) + ((equipment_set + 1) * 10)
@export var resonance_build: float
@export var speed: float:
	get:
		match weapon_class:
			WeaponClass.DAGGER: 
				return 5 #1
			WeaponClass.SWORD: 
				return 4 #2
			WeaponClass.SPEAR:
				return 3 #3
			WeaponClass.HAMMER:
				return 2.5 #2
			WeaponClass.BOW:
				return 2 #10
		return 4
@export var element_modifier: ElementModifier
@export var knockback: float = 100.0
@export var sprite_sheet: Texture2D
@export var equipment_set: Equipment.EquipmentSet
@export var weapon_class: WeaponClass
@export var hitbox_size: Vector2i
