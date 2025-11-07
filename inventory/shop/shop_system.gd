extends Control

@export var shop_slot_node : PackedScene = preload("res://inventory/shop/shop_slot.tscn")
@export var service_slot_node : PackedScene = preload("res://inventory/shop/service_slot.tscn")
@export var shop_container : VBoxContainer
@export var services_container : VBoxContainer

var shop_items : Dictionary[Item, int] = {}
var services : Array[Service] = []
var current_merchant: Character = null
var player: Player
enum MODE {
	ON,
	OFF
}

var mode : MODE = MODE.OFF:
	set(value):
		mode = value
		if value == MODE.OFF:
			$UI.hide()
			Inventory.grid.hide()
			GameManager.set_is_paused(false)
			if current_merchant:
				current_merchant.inventory.inventory.clear()
				for item in shop_items:
					current_merchant.inventory.inventory[item] = shop_items[item]
				current_merchant = null
		elif value == MODE.ON:
			$UI.show()
			Inventory.grid.show()
			GameManager.set_is_paused(true)

var initialized := false

func _ready() -> void:
	$UI.hide()

func initialize() -> void:
	if initialized:
		return
	initialized = true
	
	player = get_tree().get_first_node_in_group("player")

func _input(event):
	if event is InputEventKey and event.is_pressed():
		if event.keycode == KEY_U:
			if mode == MODE.ON:
				mode = MODE.OFF

func open_shop(merchant: Character):
	current_merchant = merchant
	set_shop_inventory(merchant.inventory.inventory.duplicate(true))
	var new_services = merchant.services.duplicate(true)
	services = new_services.services
	load_services()
	
	mode = MODE.ON

func sell_item(item : Item):
	if item == null:
		return
	
	Inventory.add_gold(item.value)
	if shop_items.has(item):
		shop_items[item] += 1
	else:
		shop_items[item] = 1
	
	for shop_slot in shop_container.get_children():
		if shop_slot.item == item:
			shop_slot.add_amount(1)
			return
	
	var shop_slot = shop_slot_node.instantiate()
	shop_container.add_child(shop_slot)
	shop_slot.item = item
	shop_slot.amount = 1

func sell_all_item(item : Item, amount: int):
	if item == null:
		return
	
	Inventory.add_gold(item.value * amount)
	if shop_items.has(item):
		shop_items[item] += amount
	else:
		shop_items[item] = amount
	
	for shop_slot in shop_container.get_children():
		if shop_slot.item == item:
			shop_slot.add_amount(amount)
			return
	
	var shop_slot = shop_slot_node.instantiate()
	shop_container.add_child(shop_slot)
	shop_slot.item = item
	shop_slot.amount = amount

func buy_item(item : Item) -> bool:
	if item == null:
		return false
	if item.value > player.stats.gold:
		return false
	if not shop_items.has(item) or shop_items[item] <= 0:
		return false

	Inventory.add_gold(-item.value)
	shop_items[item] -= 1
	if shop_items[item] <= 0:
		shop_items.erase(item)

	for shop_slot in shop_container.get_children():
		if shop_slot.item == item:
			if shop_items.get(item, 0) <= 0:
				shop_slot.queue_free()
			break

	return true

func use_service(service: Service) -> bool:
	if not service.can_afford(player.stats.gold):
		show_service_message("Not enough gold!")
		return false
	
	if not service.has_required_items(Inventory):
		show_service_message("Missing required items!")
		return false
	
	for item in service.required_items:
		var amount = service.required_items[item]
		Inventory.remove_item(item, amount)
	
	Inventory.add_gold(-service.gold_cost)
	
	for item in service.output_items:
		var amount = service.output_items[item]
		Inventory.add_item(item, amount)
	
	show_service_message("Service completed!")
	return true

func show_service_message(message: String):
	print(message)

func load_services():
	if services_container == null:
		return
	
	for slot in services_container.get_children():
		slot.queue_free()
	
	for service in services:
		var service_slot = service_slot_node.instantiate()
		services_container.add_child(service_slot)
		service_slot.set_service(service)

func free_previous_slots():
	for slot in shop_container.get_children():
		slot.free()

func load_shop_inventory():
	for item in shop_items:
		var shop_slot = shop_slot_node.instantiate()
		shop_container.add_child(shop_slot)
		shop_slot.item = item
		shop_slot.amount = shop_items[item]

func set_shop_inventory(list : Dictionary[Item, int]):
	free_previous_slots()
	shop_items = list
	load_shop_inventory()
