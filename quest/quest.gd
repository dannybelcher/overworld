extends Resource
class_name Quest

@export var giver: String
@export var title: String
@export var description: String

@export var required_items: Dictionary[Item, int]
@export var required_enemies: Dictionary[String, int]

var collected_items: Dictionary[Item, int] = {}
var killed_enemies: Dictionary[String, int] = {}

@export var reward_gold: int
@export var reward_items: Dictionary[Item, int]
@export var relationship_points: int
@export var time_limit: int
