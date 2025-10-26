extends Resource
class_name ProcessorRecipe

@export var input_item: Item
@export var input_quantity: int = 1

@export var output_item: Item
@export var output_quantity: int = 1

@export var required_fuel: Item
@export var fuel_quantity: int = 1

@export var speed: int = 1
