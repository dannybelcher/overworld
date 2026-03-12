extends Panel
class_name Slot

@export var item: Item = null:
	set(value):
		if value != null and accepted_items.size() > 0 and value.item_type not in accepted_items:
			return
		
		var old_item = item
		item = value
		
		if get_parent() and get_parent().has_method("update"):
			get_parent().update()
		
		if get_parent().name == "Equipment":
			var player = get_tree().get_first_node_in_group("player")
			if old_item != null and old_item != value:
				player.unequip(old_item)
			if value != null:
				player.equip(value)
		
		if value == null:
			$Icon.texture = null
			$Amount.text = ""
			$Icon.self_modulate = Color.WHITE
			quality = -1
			loaded_ammo = null
			loaded_ammo_amount = 0
			$HBoxContainer/AmmoIcon.texture = null
			$HBoxContainer/AmmoAmount.text = ""
			slotted_item = null
			$SlottedItemIcon.texture = null
			return
		
		$Icon.texture = value.icon_texture
		$Amount.visible = value.stackable
		_update_ammo_display()
		_update_slotted_item_display()

@export var amount: int = 0:
	set(value):
		amount = value
		if amount <= 0:
			if item != null:
				item = null
				quality = -1
		else:
			_update_ammo_display()

@export var accepted_items: Array[Item.ItemType] = []
@export var tooltip_label: PanelContainer
@onready var quality_icon: TextureRect = $QualityIcon
@onready var selector: NinePatchRect = $Selector

@export var quality: int = -1:
	set(value):
		quality = value
		if quality >= 0:
			quality_icon.self_modulate = GameManager.QUALITY_COLORS.get(quality, Color.WHITE)
			quality_icon.visible = true
		else:
			quality_icon.visible = false

var loaded_ammo: Item = null
var loaded_ammo_amount: int = 0
var slotted_item: Item = null

func _ready():
	self.mouse_filter = MOUSE_FILTER_STOP
	connect("mouse_entered", Callable(self, "_on_mouse_entered"))
	connect("mouse_exited", Callable(self, "_on_mouse_exited"))
	tooltip_label.visible = false
	selector.visible = false
	quality = -1

func _process(delta):
	if tooltip_label.visible:
		var mouse_pos = get_global_mouse_position() + Vector2(8, 8)
		var viewport_size = get_viewport().get_visible_rect().size
		var tooltip_size = tooltip_label.get_size()
		
		if mouse_pos.x + tooltip_size.x > viewport_size.x:
			mouse_pos.x = viewport_size.x - tooltip_size.x
		if mouse_pos.y + tooltip_size.y > viewport_size.y:
			mouse_pos.y = viewport_size.y - tooltip_size.y
		
		tooltip_label.global_position = mouse_pos

func _update_ammo_display():
	if _is_bow():
		if loaded_ammo != null and loaded_ammo_amount > 0:
			$HBoxContainer/AmmoAmount.text = "x" + str(loaded_ammo_amount)
			$HBoxContainer/AmmoIcon.texture = loaded_ammo.icon_texture
		else:
			$HBoxContainer/AmmoAmount.text = ""
			$HBoxContainer/AmmoIcon.texture = null
	else:
		if amount > 0 or item != null:
			$Amount.text = str(amount)
		else:
			$Amount.text = ""
		$HBoxContainer/AmmoAmount.text = ""
		$HBoxContainer/AmmoIcon.texture = null

func _update_slotted_item_display():
	if slotted_item != null:
		$SlottedItemIcon.texture = slotted_item.icon_texture
		$SlottedItemIcon.visible = true
	else:
		$SlottedItemIcon.texture = null
		$SlottedItemIcon.visible = false

func _on_mouse_entered():
	if item == null:
		return

	tooltip_label.visible = true
	var tooltip_text := item.name

	if item.item_type == Item.ItemType.CONSUMABLE:

		for i in item.effect_types.size():
			var type: Item.EffectType = item.effect_types[i]

			var amount := 0.0
			if i < item.effect_amounts.size():
				amount = item.effect_amounts[i]

			var duration := 0.0
			if i < item.effect_durations.size():
				duration = item.effect_durations[i]

			tooltip_text += "\n%s: +%s (%ss)" % [
				_effect_type_to_string(type),
				str(amount),
				str(duration)
			]

	if loaded_ammo != null and loaded_ammo_amount > 0:
		tooltip_text += "\nAmmo: %s x%s" % [
			loaded_ammo.name,
			str(loaded_ammo_amount)
		]

	if slotted_item != null:
		tooltip_text += "\nSlotted: %s" % slotted_item.name

	tooltip_label.get_child(0).get_child(0).get_child(0).text = tooltip_text

func _on_mouse_exited():
	tooltip_label.visible = false

func set_amount(value: int):
	amount = value
	update()

func add_amount(value: int):
	amount += value
	if amount <= 0:
		item = null
	update()

func _is_bow() -> bool:
	return item != null and "bow" in item.name.to_lower()

func _can_slot_items() -> bool:
	return item != null and item.slotable_items != null and item.slotable_items.size() > 0

func _try_load_ammo_to_bow(ammo_item: Item, ammo_amount: int) -> bool:
	if not _is_bow():
		return false
	if not ammo_item in item.slotable_ammo:
		return false
	
	if loaded_ammo != null:
		if loaded_ammo.resource_path == ammo_item.resource_path:
			var max_stack = ammo_item.max_stack_size
			var space_left = max_stack - loaded_ammo_amount
			var to_add = min(space_left, ammo_amount)
			
			if to_add <= 0:
				return false
			
			loaded_ammo_amount += to_add
			_update_ammo_display()
			update()
			
			if to_add < ammo_amount:
				Inventory.cursor_amount = ammo_amount - to_add
				return false
			return true
		else:
			return false
	else:
		var max_stack = ammo_item.max_stack_size
		var to_add = min(max_stack, ammo_amount)
		
		loaded_ammo = ammo_item
		loaded_ammo_amount = to_add
		_update_ammo_display()
		update()
		
		if to_add < ammo_amount:
			Inventory.cursor_amount = ammo_amount - to_add
			return false
		return true

func _unload_ammo_from_bow() -> bool:
	if not _is_bow() or loaded_ammo == null:
		return false
	
	Inventory.add_item(loaded_ammo, loaded_ammo_amount)
	loaded_ammo = null
	loaded_ammo_amount = 0
	_update_ammo_display()
	update()
	return true

func _try_slot_item(slot_item: Item) -> bool:
	if not _can_slot_items():
		return false
	if not slot_item in item.slotable_items:
		return false
	
	if slotted_item != null:
		return false
	
	slotted_item = slot_item
	_update_slotted_item_display()
	update()
	return true

func _unslot_item() -> bool:
	if not _can_slot_items() or slotted_item == null:
		return false
	
	Inventory.add_item(slotted_item, 1)
	slotted_item = null
	_update_slotted_item_display()
	update()
	return true

func _handle_click(event: InputEventMouseButton):
	var is_shift = Input.is_key_pressed(KEY_SHIFT)
	var is_right = event.button_index == MOUSE_BUTTON_RIGHT
	var is_left = event.button_index == MOUSE_BUTTON_LEFT
	
	# Right-click to unload ammo from bow
	if is_right and Inventory.cursor_item == null and _is_bow() and loaded_ammo != null:
		_unload_ammo_from_bow()
		return
	
	# Right-click with shift to unslot item
	if is_right and is_shift and Inventory.cursor_item == null and _can_slot_items() and slotted_item != null:
		_unslot_item()
		return
	
	if Inventory.cursor_item == null and item != null:
		Inventory.cursor_source = self
		if is_left:
			Inventory.cursor_item = item
			Inventory.cursor_amount = amount
			Inventory.cursor_quality = quality
			Inventory.cursor_loaded_ammo = loaded_ammo
			Inventory.cursor_loaded_ammo_amount = loaded_ammo_amount
			Inventory.cursor_slotted_item = slotted_item
			item = null
			amount = 0
			quality = -1
			loaded_ammo = null
			loaded_ammo_amount = 0
			slotted_item = null
			_clear_cursor_source_if_needed()
			update()
		elif is_right:
			var to_pick = 1
			if is_shift:
				to_pick = int(amount / 2)
			if to_pick <= 0:
				return
			Inventory.cursor_item = item
			Inventory.cursor_amount = to_pick
			Inventory.cursor_quality = quality
			Inventory.cursor_loaded_ammo = loaded_ammo
			Inventory.cursor_loaded_ammo_amount = loaded_ammo_amount
			Inventory.cursor_slotted_item = slotted_item
			add_amount(-to_pick)
			if amount <= 0:
				item = null
				quality = -1
				loaded_ammo = null
				loaded_ammo_amount = 0
				slotted_item = null
			_clear_cursor_source_if_needed()
			update()
		return
	
	if Inventory.cursor_item != null:
		if _is_bow():
			if _try_load_ammo_to_bow(Inventory.cursor_item, Inventory.cursor_amount):
				Inventory.cursor_item = null
				Inventory.cursor_amount = 0
				Inventory.cursor_quality = -1
				Inventory.cursor_source = null
				return
		
		if _can_slot_items():
			if _try_slot_item(Inventory.cursor_item):
				Inventory.cursor_item = null
				Inventory.cursor_amount = 0
				Inventory.cursor_quality = -1
				Inventory.cursor_source = null
				Inventory.cursor_slotted_item = null
				return
		
		if item != null and item == Inventory.cursor_item and item.stackable and quality == Inventory.cursor_quality:
			var max_stack = item.max_stack_size
			var space_left = max_stack - amount
			if is_left:
				var to_add = min(space_left, Inventory.cursor_amount)
				add_amount(to_add)
				Inventory.cursor_amount -= to_add
				if Inventory.cursor_amount <= 0:
					Inventory.cursor_item = null
					Inventory.cursor_quality = -1
					Inventory.cursor_source = null
					Inventory.cursor_slotted_item = null
				update()
			elif is_right and Inventory.cursor_amount > 0:
				add_amount(1)
				Inventory.cursor_amount -= 1
				if Inventory.cursor_amount <= 0:
					Inventory.cursor_item = null
					Inventory.cursor_quality = -1
					Inventory.cursor_source = null
					Inventory.cursor_slotted_item = null
				update()
			return
		
		if item == null:
			if accepted_items.size() > 0 and Inventory.cursor_item.item_type not in accepted_items:
				return
			
			var to_place = Inventory.cursor_amount
			if is_right and is_shift:
				to_place = int(Inventory.cursor_amount / 2)
				if to_place <= 0:
					to_place = 1
			elif is_right:
				to_place = 1
			
			item = Inventory.cursor_item
			amount = to_place
			quality = Inventory.cursor_quality
			loaded_ammo = Inventory.cursor_loaded_ammo
			loaded_ammo_amount = Inventory.cursor_loaded_ammo_amount
			slotted_item = Inventory.cursor_slotted_item
			
			Inventory.cursor_amount -= to_place
			if Inventory.cursor_amount <= 0:
				Inventory.cursor_item = null
				Inventory.cursor_quality = -1
				Inventory.cursor_source = null
				Inventory.cursor_loaded_ammo = null
				Inventory.cursor_loaded_ammo_amount = 0
				Inventory.cursor_slotted_item = null
			update()
			return
		
		# Swap items
		var temp_item = item
		var temp_amount = amount
		var temp_quality = quality
		var temp_ammo = loaded_ammo
		var temp_ammo_amount = loaded_ammo_amount
		var temp_slotted = slotted_item
		
		item = Inventory.cursor_item
		amount = Inventory.cursor_amount
		quality = Inventory.cursor_quality
		loaded_ammo = Inventory.cursor_loaded_ammo
		loaded_ammo_amount = Inventory.cursor_loaded_ammo_amount
		slotted_item = Inventory.cursor_slotted_item
		
		Inventory.cursor_item = temp_item
		Inventory.cursor_amount = temp_amount
		Inventory.cursor_quality = temp_quality
		Inventory.cursor_loaded_ammo = temp_ammo
		Inventory.cursor_loaded_ammo_amount = temp_ammo_amount
		Inventory.cursor_slotted_item = temp_slotted
		Inventory.cursor_source = null
		update()

func update():
	_update_ammo_display()
	_update_slotted_item_display()
	if get_parent() and get_parent().has_method("update"):
		get_parent().update()
	if get_parent() and get_parent().name == "ContainerInventory":
		ContainerManager.set_item()
	if Inventory.cursor_source and Inventory.cursor_source.get_parent() and Inventory.cursor_source.get_parent().name == "ContainerInventory":
		ContainerManager.set_item()

func _clear_cursor_source_if_needed():
	if Inventory.cursor_item == null or Inventory.cursor_amount <= 0:
		Inventory.cursor_item = null
		Inventory.cursor_amount = 0
		Inventory.cursor_source = null
		Inventory.cursor_loaded_ammo = null
		Inventory.cursor_loaded_ammo_amount = 0
		Inventory.cursor_slotted_item = null

func _on_gui_input(event):
	if event is InputEventMouseButton and ShopSystem.mode == ShopSystem.MODE.ON:
		if event.is_pressed():
			var is_right = event.button_index == MOUSE_BUTTON_RIGHT
			if not is_right:
				ShopSystem.sell_item(item, 1, quality)
				if item:
					amount -= 1
			else:
				ShopSystem.sell_item(item, amount, quality)
				if item:
					amount = 0
	elif event is InputEventMouseButton and event.is_pressed():
		_handle_click(event)

func _effect_type_to_string(type: Item.EffectType) -> String:
	match type:
		Item.EffectType.ATTACK: return "Attack"
		Item.EffectType.COMBAT: return "Combat"
		Item.EffectType.CRAFTING: return "Crafting"
		Item.EffectType.DEFENSE: return "Defense"
		Item.EffectType.FARMING: return "Farming"
		Item.EffectType.FIRE_DEF: return "Fire Defense"
		Item.EffectType.FIRE_DMG: return "Fire Damage"
		Item.EffectType.FISHING: return "Fishing"
		Item.EffectType.FORAGING: return "Foraging"
		Item.EffectType.MAX_HEALTH: return "Max Health"
		Item.EffectType.HEALTH: return "Health"
		Item.EffectType.ICE_DEF: return "Ice Defense"
		Item.EffectType.ICE_DMG: return "Ice Damage"
		Item.EffectType.LIGHTNING_DEF: return "Lightning Defense"
		Item.EffectType.LIGHTNING_DMG: return "Lightning Damage"
		Item.EffectType.MAGIC: return "Magic"
		Item.EffectType.MAX_RESONANCE: return "Max Resonance"
		Item.EffectType.RESONANCE_BUILD: return "Resonance Build"
		Item.EffectType.RESONANCE: return "Resonance"
		Item.EffectType.MINING: return "Mining"
		Item.EffectType.NATURE_DEF: return "Nature Defense"
		Item.EffectType.NATURE_DMG: return "Nature Damage"
		Item.EffectType.RELATIONSHIP: return "Relationship"
		Item.EffectType.MAX_SPEED: return "Speed"
		Item.EffectType.MAX_STAMINA: return "Max Stamina"
		Item.EffectType.STAMINA: return "Stamina"
		Item.EffectType.WATER_DEF: return "Water Defense"
		Item.EffectType.WATER_DMG: return "Water Damage"
		Item.EffectType.WOODCUTTING: return "Woodcutting"
		_: return "Unknown"
