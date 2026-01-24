extends Resource
class_name Quest

@export var giver: String
@export var description: String
@export var required_items: Array[Item]
@export var reward: int
@export var relationship_points: int
@export var time_limit: int
