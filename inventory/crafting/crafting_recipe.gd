extends Resource
class_name CraftingRecipe

@export var name: String
@export var description: String
@export var icon: Texture2D

@export var ingredients: Dictionary[Item, int]

@export var results: Dictionary[Item, int]
