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
			return

		$Icon.texture = value.icon_texture
		$Amount.visible = value.stackable

		if item is Equipment:
			$Icon.self_modulate = item.color
			
@export var amount: int = 0:
	set(value):
		amount = value
		$Amount.text = str(value)
		if amount <= 0:
			item = null
			quality = -1

@export var accepted_items: Array[Item.ItemType] = []

@export var tooltip_label: Panel
@onready var quality_icon: TextureRect = $QualityIcon

@export var quality: int = -1:
	set(value):
		quality = value
		if quality >= 0:
			quality_icon.self_modulate = GameManager.QUALITY_COLORS.get(quality, Color.WHITE)
			quality_icon.visible = true
		else:
			quality_icon.visible = false
			

func _ready():
	self.mouse_filter = MOUSE_FILTER_STOP
	connect("mouse_entered", Callable(self, "_on_mouse_entered"))
	connect("mouse_exited", Callable(self, "_on_mouse_exited"))
	tooltip_label.visible = false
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
		
func _on_mouse_entered():
	if item != null:
		tooltip_label.visible = true
		tooltip_label.get_child(0).text = item.name 
		#tooltip_label.get_child(1).text = item.description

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

func _handle_click(event: InputEventMouseButton):
	var is_shift = Input.is_key_pressed(KEY_SHIFT)
	var is_right = event.button_index == MOUSE_BUTTON_RIGHT
	var is_left = event.button_index == MOUSE_BUTTON_LEFT

	# If cursor is empty and slot has an item → pick it up
	if Inventory.cursor_item == null and item != null:
		Inventory.cursor_source = self
		if is_left:
			# Pick up full stack
			Inventory.cursor_item = item
			Inventory.cursor_amount = amount
			Inventory.cursor_quality = quality
			item = null
			amount = 0
			quality = -1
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
			add_amount(-to_pick)
			if amount <= 0:
				item = null
				quality = -1
			_clear_cursor_source_if_needed()
			update()
		return

	# If cursor has an item
	if Inventory.cursor_item != null:
		# If same item and stackable → add to slot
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
				update()
			elif is_right and Inventory.cursor_amount > 0:
				add_amount(1)
				Inventory.cursor_amount -= 1
				if Inventory.cursor_amount <= 0:
					Inventory.cursor_item = null
					Inventory.cursor_quality = -1
					Inventory.cursor_source = null
				update()
			return

		# If slot empty → place item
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
			Inventory.cursor_amount -= to_place
			if Inventory.cursor_amount <= 0:
				Inventory.cursor_item = null
				Inventory.cursor_quality = -1
				Inventory.cursor_source = null
			update()
			return

		var temp_item = item
		var temp_amount = amount
		var temp_quality = quality

		item = Inventory.cursor_item
		amount = Inventory.cursor_amount
		quality = Inventory.cursor_quality

		Inventory.cursor_item = temp_item
		Inventory.cursor_amount = temp_amount
		Inventory.cursor_quality = temp_quality
		Inventory.cursor_source = null
		update()


func update():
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

func _on_gui_input(event):
	if event is InputEventMouseButton and ShopSystem.mode == ShopSystem.MODE.ON:
		if event.is_pressed():
			var is_right = event.button_index == MOUSE_BUTTON_RIGHT
			if not is_right:
				ShopSystem.sell_item(item)
				if item:
					amount -= 1
			else:
				ShopSystem.sell_all_item(item, amount)
				if item:
					amount = 0
	elif event is InputEventMouseButton and event.is_pressed():
		_handle_click(event)
