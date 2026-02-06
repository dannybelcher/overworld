extends Control

var inventory : Dictionary = {
	"grid" : {},
	"hotbar" : {}
}

@export var hotbar : HBoxContainer
@export var grid : GridContainer
@export var equipment : GridContainer
@onready var ui: CanvasLayer = $UI
@onready var hotbar_bg: NinePatchRect = $UI/HotbarBG
@onready var grid_bg: NinePatchRect = $UI/GridBG
@onready var equipment_bg: NinePatchRect = $UI/EquipmentBG
@onready var cursor_icon: Control = $UI/CursorItemDisplay

var cursor_item: Item = null
var cursor_amount: int = 0
var cursor_quality: int = 0
var cursor_loaded_ammo_amount: int = 0
var cursor_loaded_ammo: Item = null
var cursor_slotted_item: Item = null
var cursor_source: Node = null

var SAVE_FILE_PATH = ""
@onready var pause_menu: Control = $UI/GridBG/PauseMenu

signal inventory_changed

var initialized := false

var potions = ["res://inventory/items/crafting/alchemy/standard/attack.tres", "res://inventory/items/crafting/alchemy/standard/combat.tres", "res://inventory/items/crafting/alchemy/standard/crafting.tres", "res://inventory/items/crafting/alchemy/standard/defense.tres", "res://inventory/items/crafting/alchemy/standard/farming.tres", "res://inventory/items/crafting/alchemy/standard/fire_def.tres", "res://inventory/items/crafting/alchemy/standard/fire_dmg.tres", "res://inventory/items/crafting/alchemy/standard/fishing.tres", "res://inventory/items/crafting/alchemy/standard/foraging.tres", "res://inventory/items/crafting/alchemy/standard/health.tres", "res://inventory/items/crafting/alchemy/standard/ice_def.tres", "res://inventory/items/crafting/alchemy/standard/ice_dmg.tres", "res://inventory/items/crafting/alchemy/standard/lightning_def.tres", "res://inventory/items/crafting/alchemy/standard/lightning_dmg.tres", "res://inventory/items/crafting/alchemy/standard/magic.tres", "res://inventory/items/crafting/alchemy/standard/mana.tres", "res://inventory/items/crafting/alchemy/standard/mining.tres", "res://inventory/items/crafting/alchemy/standard/nature_def.tres", "res://inventory/items/crafting/alchemy/standard/nature_dmg.tres", "res://inventory/items/crafting/alchemy/standard/relationship.tres", "res://inventory/items/crafting/alchemy/standard/speed.tres", "res://inventory/items/crafting/alchemy/standard/stamina.tres", "res://inventory/items/crafting/alchemy/standard/water_def.tres", "res://inventory/items/crafting/alchemy/standard/water_dmg.tres", "res://inventory/items/crafting/alchemy/standard/woodcutting.tres","res://inventory/items/crafting/alchemy/major/attack.tres", "res://inventory/items/crafting/alchemy/major/combat.tres", "res://inventory/items/crafting/alchemy/major/crafting.tres", "res://inventory/items/crafting/alchemy/major/defense.tres", "res://inventory/items/crafting/alchemy/major/farming.tres", "res://inventory/items/crafting/alchemy/major/fire_def.tres", "res://inventory/items/crafting/alchemy/major/fire_dmg.tres", "res://inventory/items/crafting/alchemy/major/fishing.tres", "res://inventory/items/crafting/alchemy/major/foraging.tres", "res://inventory/items/crafting/alchemy/major/health.tres", "res://inventory/items/crafting/alchemy/major/ice_def.tres", "res://inventory/items/crafting/alchemy/major/ice_dmg.tres", "res://inventory/items/crafting/alchemy/major/lightning_def.tres", "res://inventory/items/crafting/alchemy/major/lightning_dmg.tres", "res://inventory/items/crafting/alchemy/major/magic.tres", "res://inventory/items/crafting/alchemy/major/mana.tres", "res://inventory/items/crafting/alchemy/major/mining.tres", "res://inventory/items/crafting/alchemy/major/nature_def.tres", "res://inventory/items/crafting/alchemy/major/nature_dmg.tres", "res://inventory/items/crafting/alchemy/major/relationship.tres", "res://inventory/items/crafting/alchemy/major/speed.tres", "res://inventory/items/crafting/alchemy/major/stamina.tres", "res://inventory/items/crafting/alchemy/major/water_def.tres", "res://inventory/items/crafting/alchemy/major/water_dmg.tres", "res://inventory/items/crafting/alchemy/major/woodcutting.tres",
	"res://inventory/items/crafting/alchemy/minor/attack.tres"
	,"res://inventory/items/crafting/alchemy/minor/combat.tres"
	,"res://inventory/items/crafting/alchemy/minor/crafting.tres"
	,"res://inventory/items/crafting/alchemy/minor/defense.tres"
	,"res://inventory/items/crafting/alchemy/minor/farming.tres"
	,"res://inventory/items/crafting/alchemy/minor/fire_def.tres"
	,"res://inventory/items/crafting/alchemy/minor/fire_dmg.tres"
	,"res://inventory/items/crafting/alchemy/minor/fishing.tres"
	,"res://inventory/items/crafting/alchemy/minor/foraging.tres"
	,"res://inventory/items/crafting/alchemy/minor/health.tres"
	,"res://inventory/items/crafting/alchemy/minor/ice_def.tres"
	,"res://inventory/items/crafting/alchemy/minor/ice_dmg.tres"
	,"res://inventory/items/crafting/alchemy/minor/lightning_def.tres"
	,"res://inventory/items/crafting/alchemy/minor/lightning_dmg.tres"
	,"res://inventory/items/crafting/alchemy/minor/magic.tres"
	,"res://inventory/items/crafting/alchemy/minor/mana.tres"
	,"res://inventory/items/crafting/alchemy/minor/mining.tres"
	,"res://inventory/items/crafting/alchemy/minor/nature_def.tres"
	,"res://inventory/items/crafting/alchemy/minor/nature_dmg.tres"
	,"res://inventory/items/crafting/alchemy/minor/relationship.tres"
	,"res://inventory/items/crafting/alchemy/minor/speed.tres"
	,"res://inventory/items/crafting/alchemy/minor/stamina.tres"
	,"res://inventory/items/crafting/alchemy/minor/water_def.tres"
	,"res://inventory/items/crafting/alchemy/minor/water_dmg.tres"
	,"res://inventory/items/crafting/alchemy/minor/woodcutting.tres"
	
]
func _ready() -> void:
	ui.visible = false
	
func initialize() -> void:
	if initialized:
		return
	initialized = true
	SAVE_FILE_PATH = "res://save_data" + str(GameManager.save_number) + "/inventory_data.json"
	ui.visible = true
	grid.visible = false
	equipment.visible = false
	
	if GameManager.has_signal("save_game"):
		if not GameManager.save_game.is_connected(_on_save_game):
			GameManager.save_game.connect(_on_save_game)
	set_gold()
	load_inventory()
	hotbar.update()
	pause_menu.initialize()
	CraftingManager.initialize()

func _on_global_gui_input(event: InputEvent):
	if event is InputEventMouseMotion:
		cursor_icon.position = event.position - (cursor_icon.size / 2)
		
func has_item(item: Item, amount: int = 1) -> bool:
	return get_item_count(item) >= amount

func toggle():
	if initialized and !get_tree().get_first_node_in_group("crafting_menu").visible:
		Inventory.grid.visible = !Inventory.grid.visible
		grid_bg.visible = !grid_bg.visible
		hotbar_bg.visible = !hotbar_bg.visible
		equipment_bg.visible = !equipment_bg.visible
		Inventory.equipment.visible = !Inventory.equipment.visible
		GameManager.set_is_paused(Inventory.grid.visible)
		add_item(load(potions.pick_random()),1)
		
func get_item_count(item: Item) -> int:
	var count := 0
	for slot in hotbar.get_children():
		if slot.item == item:
			count += slot.amount
	for slot in grid.get_children():
		if slot.item == item:
			count += slot.amount
	return count

func remove_item(item: Item, amount: int = 1, quality: int = -1) -> void:
	var to_remove = amount

	for slot in hotbar.get_children():
		if to_remove <= 0:
			break
		if slot.item == item and (quality == -1 or slot.quality == quality):
			var remove_now = min(slot.amount, to_remove)
			slot.amount -= remove_now
			if slot.amount <= 0:
				slot.item = null
				slot.quality = -1
			to_remove -= remove_now

	for slot in grid.get_children():
		if to_remove <= 0:
			break
		if slot.item == item and (quality == -1 or slot.quality == quality):
			var remove_now = min(slot.amount, to_remove)
			slot.amount -= remove_now
			if slot.amount <= 0:
				slot.item = null
				slot.quality = -1
			to_remove -= remove_now

	emit_signal("inventory_changed")
		
func set_gold():
	var player = get_tree().get_first_node_in_group("player")
	if player is Player:
		get_tree().get_first_node_in_group("gold").text = "Gold: " + str(player.stats.gold)

func add_gold(value: int):
	var player = get_tree().get_first_node_in_group("player")
	if player is Player:
		player.stats.gold += value
	set_gold()
	
func add_item(item: Item, amount: int = 1, quality: int = -1) -> bool:
	if not item:
		return false
	
	var remaining = amount
	
	if item.stackable:
		var max_stack = item.max_stack_size
		
		for slot in hotbar.get_children() + grid.get_children():
			if remaining <= 0:
				break
			if slot.item != null \
			and slot.item.resource_path == item.resource_path \
			and slot.quality == quality:
				var space_left = max_stack - slot.amount
				if space_left > 0:
					var to_add = min(space_left, remaining)
					slot.amount += to_add
					remaining -= to_add
		
		while remaining > 0:
			var slot_found = false
			for slot in hotbar.get_children() + grid.get_children():
				if slot.item == null:
					var to_add = min(max_stack, remaining)
					slot.item = item
					slot.amount = to_add
					slot.quality = quality
					remaining -= to_add
					slot_found = true
					break
			
			if not slot_found:
				emit_signal("inventory_changed")
				return false
	else:
		for slot in hotbar.get_children() + grid.get_children():
			if slot.item == null:
				slot.item = item
				slot.amount = amount
				slot.quality = quality
				emit_signal("inventory_changed")
				return true
		
		return false
	
	emit_signal("inventory_changed")
	return true

func use_stackable_item():
	hotbar.update()
	hotbar.use_current()

func _on_save_game():
	save_inventory()

func save_inventory():
	var save_data = serialize_inventory()
	var save_file = FileAccess.open(SAVE_FILE_PATH, FileAccess.WRITE)
	if save_file == null:
		return
	save_file.store_string(JSON.stringify(save_data))
	save_file.close()

func load_inventory():
	if not FileAccess.file_exists(SAVE_FILE_PATH):
		var player = get_tree().get_first_node_in_group("player")
		if player is Player:
			player.stats.gold = 0
		set_gold()
		return

	var save_file = FileAccess.open(SAVE_FILE_PATH, FileAccess.READ)
	if save_file == null:
		return
	var json_string = save_file.get_as_text()
	save_file.close()

	var json = JSON.new()
	if json.parse(json_string) != OK:
		return

	deserialize_inventory(json.data)

func clear_inventory():
	for slot in hotbar.get_children():
		slot.item = null
		slot.amount = 0
		slot.quality = -1
		slot.slotted_item = null
	for slot in grid.get_children():
		slot.item = null
		slot.amount = 0
		slot.quality = -1
		slot.slotted_item = null
	for slot in equipment.get_children():
		slot.item = null
		slot.amount = 0
		slot.quality = -1
		slot.slotted_item = null
	emit_signal("inventory_changed")

func serialize_inventory() -> Dictionary:
	var player = get_tree().get_first_node_in_group("player")
	var gold_amount = 0
	if player is Player:
		gold_amount = player.stats.gold

	var save_data = {
		"hotbar": [],
		"grid": [],
		"equipment": [],
		"gold": gold_amount
	}

	for i in range(hotbar.get_child_count()):
		var slot = hotbar.get_child(i)
		if slot.item != null:
			var slot_data = {
				"index": i,
				"item_resource_path": slot.item.resource_path if slot.item.resource_path != "" else slot.item.template_path,
				"amount": slot.amount,
				"quality": slot.quality
			}
			
			if slot.loaded_ammo != null:
				slot_data["loaded_ammo_path"] = slot.loaded_ammo.resource_path if slot.loaded_ammo.resource_path != "" else slot.loaded_ammo.template_path
				slot_data["loaded_ammo_amount"] = slot.loaded_ammo_amount
			
			if slot.slotted_item != null:
				slot_data["slotted_item_path"] = slot.slotted_item.resource_path if slot.slotted_item.resource_path != "" else slot.slotted_item.template_path
			
			if slot.item.name.to_lower() == "banner":
				slot_data["primary_color"] = var_to_str(slot.item.primary_color)
				slot_data["secondary_color"] = var_to_str(slot.item.secondary_color)
				slot_data["sub_item_type"] = slot.item.sub_item_type
					
			if slot.item.name.to_lower() == "carpet":
				slot_data["primary_color"] = var_to_str(slot.item.primary_color)
				slot_data["secondary_color"] = var_to_str(slot.item.secondary_color)
				slot_data["sub_item_type"] = slot.item.sub_item_type
				slot_data["length"] = slot.item.placement_size.x
				slot_data["width"] = slot.item.placement_size.y
					
			save_data["hotbar"].append(slot_data)

	for i in range(grid.get_child_count()):
		var slot = grid.get_child(i)
		if slot.item != null:
			var slot_data = {
				"index": i,
				"item_resource_path": slot.item.resource_path if slot.item.resource_path != "" else slot.item.template_path,
				"amount": slot.amount,
				"quality": slot.quality
			}
			
			if slot.loaded_ammo != null:
				slot_data["loaded_ammo_path"] = slot.loaded_ammo.resource_path if slot.loaded_ammo.resource_path != "" else slot.loaded_ammo.template_path
				slot_data["loaded_ammo_amount"] = slot.loaded_ammo_amount
			
			if slot.slotted_item != null:
				slot_data["slotted_item_path"] = slot.slotted_item.resource_path if slot.slotted_item.resource_path != "" else slot.slotted_item.template_path
			
			if slot.item.name.to_lower() == "banner":
				slot_data["primary_color"] = var_to_str(slot.item.primary_color)
				slot_data["secondary_color"] = var_to_str(slot.item.secondary_color)
				slot_data["sub_item_type"] = slot.item.sub_item_type
					
			if slot.item.name.to_lower() == "carpet":
				slot_data["primary_color"] = var_to_str(slot.item.primary_color)
				slot_data["secondary_color"] = var_to_str(slot.item.secondary_color)
				slot_data["sub_item_type"] = slot.item.sub_item_type
				slot_data["length"] = slot.item.placement_size.x
				slot_data["width"] = slot.item.placement_size.y				
					
			save_data["grid"].append(slot_data)

	for i in range(equipment.get_child_count()):
		var slot = equipment.get_child(i)
		if slot.item != null:
			var slot_data = {
				"index": i,
				"item_resource_path": slot.item.resource_path if slot.item.resource_path != "" else slot.item.template_path,
				"quality": slot.quality
			}
			
			if slot.loaded_ammo != null:
				slot_data["loaded_ammo_path"] = slot.loaded_ammo.resource_path if slot.loaded_ammo.resource_path != "" else slot.loaded_ammo.template_path
				slot_data["loaded_ammo_amount"] = slot.loaded_ammo_amount
			
			if slot.slotted_item != null:
				slot_data["slotted_item_path"] = slot.slotted_item.resource_path if slot.slotted_item.resource_path != "" else slot.slotted_item.template_path
			
			save_data["equipment"].append(slot_data)

	return save_data

func deserialize_inventory(save_data: Dictionary):
	clear_inventory()

	if "hotbar" in save_data:
		for item_data in save_data["hotbar"]:
			var index = item_data.index
			var item_path = item_data.get("item_resource_path", "")
			var amount = item_data.amount
			var quality = item_data.quality
			
			if index < hotbar.get_child_count() and item_path != "":
				var template_item = load(item_path)
				if template_item != null:
					var item: Item
					
					if item_data.has("primary_color") or item_data.has("secondary_color") or item_data.has("sub_item_type"):
						item = template_item.duplicate(true)
						item.resource_path = template_item.resource_path
						item.template_path = template_item.resource_path
						
						if item_data.has("primary_color"):
							item.primary_color = str_to_var(item_data.primary_color)
						if item_data.has("secondary_color"):
							item.secondary_color = str_to_var(item_data.secondary_color)
						if item_data.has("sub_item_type"):
							item.sub_item_type = item_data.sub_item_type
						if item_data.has("length") and item_data.has("width"):
							item.placement_size = Vector2i(item_data.length, item_data.width)
					else:
						item = template_item
					
					var slot = hotbar.get_child(index)
					slot.item = item
					slot.amount = amount
					slot.quality = quality
					
					if item_data.has("loaded_ammo_path") and item_data.has("loaded_ammo_amount"):
						var ammo_path = item_data["loaded_ammo_path"]
						var ammo_amount = item_data["loaded_ammo_amount"]
						var ammo_item = load(ammo_path)
						if ammo_item != null:
							slot.loaded_ammo = ammo_item
							slot.loaded_ammo_amount = ammo_amount
					
					if item_data.has("slotted_item_path"):
						var slotted_path = item_data["slotted_item_path"]
						var slotted_item = load(slotted_path)
						if slotted_item != null:
							slot.slotted_item = slotted_item
					
					slot.update()
					
	if "grid" in save_data:
		for item_data in save_data["grid"]:
			var index = item_data.index
			var item_path = item_data.get("item_resource_path", "")
			var amount = item_data.amount
			var quality = item_data.quality
			
			if index < grid.get_child_count() and item_path != "":
				var template_item = load(item_path)
				if template_item != null:
					var item: Item
					
					if item_data.has("primary_color") or item_data.has("secondary_color") or item_data.has("sub_item_type"):
						item = template_item.duplicate(true)
						item.resource_path = template_item.resource_path
						item.template_path = template_item.resource_path
						
						if item_data.has("primary_color"):
							item.primary_color = str_to_var(item_data.primary_color)
						if item_data.has("secondary_color"):
							item.secondary_color = str_to_var(item_data.secondary_color)
						if item_data.has("sub_item_type"):
							item.sub_item_type = item_data.sub_item_type
						if item_data.has("placement_size"):
							var sz = item_data.placement_size
							item.placement_size = Vector2i(sz[0], sz[1])
					else:
						item = template_item
					
					var slot = grid.get_child(index)
					slot.item = item
					slot.amount = amount
					slot.quality = quality
					
					if item_data.has("loaded_ammo_path") and item_data.has("loaded_ammo_amount"):
						var ammo_path = item_data["loaded_ammo_path"]
						var ammo_amount = item_data["loaded_ammo_amount"]
						var ammo_item = load(ammo_path)
						if ammo_item != null:
							slot.loaded_ammo = ammo_item
							slot.loaded_ammo_amount = ammo_amount
					
					if item_data.has("slotted_item_path"):
						var slotted_path = item_data["slotted_item_path"]
						var slotted_item = load(slotted_path)
						if slotted_item != null:
							slot.slotted_item = slotted_item
					
					slot.update()
					
	if "equipment" in save_data:
		var player = get_tree().get_first_node_in_group("player")
		for item_data in save_data["equipment"]:
			var index = item_data.index
			var item_path = item_data.get("item_resource_path", "")
			var quality = item_data.quality
			if index < equipment.get_child_count() and item_path != "":
				var item_resource = load(item_path)
				if item_resource != null:
					var slot = equipment.get_child(index)
					slot.item = item_resource
					slot.amount = 1
					slot.quality = quality
					
					if item_data.has("loaded_ammo_path") and item_data.has("loaded_ammo_amount"):
						var ammo_path = item_data["loaded_ammo_path"]
						var ammo_amount = item_data["loaded_ammo_amount"]
						var ammo_item = load(ammo_path)
						if ammo_item != null:
							slot.loaded_ammo = ammo_item
							slot.loaded_ammo_amount = ammo_amount
					
					if item_data.has("slotted_item_path"):
						var slotted_path = item_data["slotted_item_path"]
						var slotted_item = load(slotted_path)
						if slotted_item != null:
							slot.slotted_item = slotted_item
					
					slot.update()

	if "gold" in save_data:
		var player = get_tree().get_first_node_in_group("player")
		if player is Player:
			player.stats.gold = int(save_data["gold"])
			set_gold()

	if hotbar:
		hotbar.update()

	emit_signal("inventory_changed")
