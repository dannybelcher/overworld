extends Node

signal crafted(recipe: CraftingRecipe)

@export var recipes: Array[CraftingRecipe]

var alchemy_xp = [
	10,
	15,
	25,
	40
]
var recipe_list = [
	"res://inventory/crafting/recipes/alchemy/major_max_health_potion.tres",
	"res://inventory/crafting/recipes/alchemy/major_max_mana_potion.tres",
	"res://inventory/crafting/recipes/alchemy/minor_max_health_potion.tres",
	"res://inventory/crafting/recipes/alchemy/minor_max_mana_potion.tres",
	"res://inventory/crafting/recipes/alchemy/standard_max_health_potion.tres",
	"res://inventory/crafting/recipes/alchemy/standard_max_mana_potion.tres",
	"res://inventory/crafting/recipes/alchemy/major_max_stamina_potion.tres", 
	"res://inventory/crafting/recipes/alchemy/minor_max_stamina_potion.tres", 
	"res://inventory/crafting/recipes/alchemy/standard_max_stamina_potion.tres"
]
func initialize() -> void:
	for r in recipe_list:
		recipes.append(load(r))
		
	get_tree().get_first_node_in_group("crafting_panel").initialize()
		
func can_craft(recipe: CraftingRecipe) -> bool:
	for item in recipe.ingredients.keys():
		if not Inventory.has_item(item, recipe.ingredients[item]):
			return false
	return true

func craft(recipe: CraftingRecipe) -> bool:
	var stats = get_tree().get_first_node_in_group("player").stats
	var total_quality := 0

	if not can_craft(recipe):
		return false

	for ingredient in recipe.ingredients.keys():
		var amt := recipe.ingredients[ingredient]
		total_quality += Inventory.remove_item_by_quality(ingredient, amt, false)
	
	for item in recipe.results.keys():
		var crafted_item: Item = item.duplicate()
		stats.add_experience(Stats.Skill.CRAFTING, alchemy_xp[item.tier])
		if recipe.type == CraftingRecipe.Type.ALCHEMY:
			var durations: Array[float] = []
			var amounts: Array[float] = []
			
			var bonus = 0
			if GameManager.active_favor == Stats.Skill.CRAFTING:
				bonus += 5
			if GameManager.star_phase == GameManager.StarPhase.NEUTRAL:
				bonus += 5
			bonus = (randi_range(0 + bonus, 10 + bonus) * .01)
			
			if item.effect_durations.size():
				for dur in item.effect_durations:
					
					if dur > 0:
						durations.append(round(dur + ((total_quality + stats.levels[Stats.Skill.CRAFTING]) * (1 + bonus))))
					else:
						durations.append(0)
			
			if item.effect_amounts.size():
				for am in item.effect_amounts:
					amounts.append(round(am + ((total_quality + stats.levels[Stats.Skill.CRAFTING]) * (1 + bonus))))
				
			crafted_item.effect_durations = durations
			crafted_item.effect_amounts = amounts
			
		Inventory.add_item(crafted_item, recipe.results[item])
	
	crafted.emit(recipe)
	return true

func add_recipe(recipe: CraftingRecipe):
	recipes.append(recipe)
	get_tree().get_first_node_in_group("crafting_panel")._update_slots()
	
