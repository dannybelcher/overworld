extends Node

signal crafted(recipe: CraftingRecipe)

@export var recipes: Array[CraftingRecipe]

func _ready() -> void:
	recipes.append(preload("res://inventory/basic_container_recipe.tres"))
	recipes.append(preload("res://inventory/furnace_recipe.tres"))
	
func can_craft(recipe: CraftingRecipe) -> bool:
	for item in recipe.ingredients.keys():
		if not Inventory.has_item(item, recipe.ingredients[item]):
			return false
	return true

func craft(recipe: CraftingRecipe) -> bool:
	if not can_craft(recipe):
		return false
	
	for item in recipe.ingredients.keys():
		print(item)
		Inventory.remove_item(item, recipe.ingredients[item])
	
	for item in recipe.results.keys():
		Inventory.add_item(item, recipe.results[item])
	
	crafted.emit(recipe)
	return true
