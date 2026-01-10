extends Control

@export var weapon_slot: Slot
@export var modifier_slot: Slot

@onready var ui: CanvasLayer = $UI
enum MODE {
	ON,
	OFF
}
var mode = MODE.OFF

var initialized := false

func _ready() -> void:
	ui.hide()

func initialize() -> void:
	if initialized:
		return
	initialized = true
	
	ui.hide()
	
func _on_combine_button_pressed() -> void:
	if weapon_slot.item and modifier_slot.item:
		weapon_slot.item.equipment_set = 2
		modifier_slot.amount -= 1

func open_upgrade_station():
	mode = MODE.ON
	ui.show()
	Inventory.grid.show()
	Inventory.equipment.show()
	GameManager.set_is_paused(true)
	
func de_activate():
	if weapon_slot.item != null:
		Inventory.add_item(weapon_slot.item, weapon_slot.amount)
		weapon_slot.item = null
	if modifier_slot.item != null:
		Inventory.add_item(modifier_slot.item, modifier_slot.amount)
		modifier_slot.item = null
	mode = MODE.OFF
	ui.hide()
	Inventory.grid.hide()
	Inventory.equipment.hide()
	GameManager.set_is_paused(false)
		
func _input(event):
	if event is InputEventKey and event.is_pressed():
		if event.keycode == KEY_U:
			if mode == MODE.ON:
				de_activate()
