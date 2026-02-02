extends GridContainer
class_name CraftingPanel

@export var slot_scene: PackedScene

var slots: Array[CraftingSlot] = []
var current_type: CraftingRecipe.Type

func initialize() -> void:
	Inventory.inventory_changed.connect(_on_inventory_changed)
	if CraftingManager:
		CraftingManager.crafted.connect(_on_crafted)

	_build_slots()

func build_slots_type(t: CraftingRecipe.Type) -> void:
	current_type = t
	_apply_filter()
	_update_slots()

func _apply_filter() -> void:
	for slot in slots:
		var recipe: CraftingRecipe = slot.get_meta("recipe")
		if recipe == null:
			continue

		# show only matching type
		slot.visible = (recipe.type == current_type)

func _build_slots() -> void:
	# build all recipe slots once
	for recipe in CraftingManager.recipes:
		var slot: CraftingSlot = slot_scene.instantiate()
		add_child(slot)
		slots.append(slot)

		slot.set_meta("recipe", recipe)
		slot.button.pressed.connect(func(): _on_craft_button_pressed(slot))

	_update_slots()

func _update_slots() -> void:
	for slot in slots:
		if not slot.visible:
			continue

		var recipe: CraftingRecipe = slot.get_meta("recipe")
		if recipe == null:
			continue

		slot.button.disabled = not CraftingManager.can_craft(recipe)

		for result_item in recipe.results.keys():
			slot.button.icon = result_item.icon_texture
			slot.button.text = "x" + str(recipe.results[result_item])

func _on_craft_button_pressed(slot: CraftingSlot) -> void:
	var recipe: CraftingRecipe = slot.get_meta("recipe")
	if CraftingManager.craft(recipe):
		print("Crafted: ", recipe.name)
		_update_slots()

func _on_inventory_changed() -> void:
	_update_slots()

func _on_crafted(recipe: CraftingRecipe) -> void:
	_update_slots()
