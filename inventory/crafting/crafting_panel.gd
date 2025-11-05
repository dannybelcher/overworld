extends Control
class_name CraftingPanel

@export var slot_scene: PackedScene
@onready var recipe_list: GridContainer = $VBoxContainer

var slots: Array[CraftingSlot] = []

func _ready() -> void:
	visible = false

	Inventory.inventory_changed.connect(_on_inventory_changed)
	if CraftingManager:
		CraftingManager.crafted.connect(_on_crafted)

	_build_slots()
	GameManager.toggle_crafting.connect(toggle)
func toggle() -> void:
	visible = not visible
	if visible:
		_update_slots()
		
	GameManager.set_is_paused(visible)

func _build_slots() -> void:
	for recipe in CraftingManager.recipes:
		var slot: CraftingSlot = slot_scene.instantiate()
		recipe_list.add_child(slot)
		slots.append(slot)

		slot.button.pressed.connect(func():
			_on_craft_button_pressed(slot)
		)

		slot.set_meta("recipe", recipe)

	_update_slots()

func _update_slots() -> void:
	for slot in slots:
		var recipe: CraftingRecipe = slot.get_meta("recipe")
		if not recipe:
			continue

		slot.button.disabled = not CraftingManager.can_craft(recipe)

		for result_item in recipe.results.keys():
			slot.button.icon = result_item.icon_texture
			slot.button.text = "x" + str(recipe.results[result_item])

		for ingredient_item in recipe.ingredients.keys():
			#slot.ingredient_sprite.texture = ingredient_item.icon
			#var have = Inventory.get_item_count(ingredient_item)
			#var need = recipe.ingredients[ingredient_item]
			#slot.ingredient_quantity.text = "%d/%d" % [have, need]
			break  # only show first ingredient for now

func _on_craft_button_pressed(slot: CraftingSlot) -> void:
	var recipe: CraftingRecipe = slot.get_meta("recipe")
	if CraftingManager.craft(recipe):
		print("Crafted: ", recipe.name)
		_update_slots()

func _on_inventory_changed() -> void:
	_update_slots()

func _on_crafted(recipe: CraftingRecipe) -> void:
	_update_slots()
