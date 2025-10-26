extends Resource
class_name Processor

@export var title: String
@export var item_recipes: Array[ProcessorRecipe] = []
@export var speed_multiplier: float = 1.0
@export var size: Vector2i = Vector2i(16,16)
@export var placed_item: Item
