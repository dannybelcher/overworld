extends Node2D

enum Type { UP, DOWN }

@export var type: Type
@onready var up: TileMapLayer = $Up
@onready var down: TileMapLayer = $Down


func _ready() -> void:
	match type:
		Type.UP:
			up.visible = true
			down.visible = false
		Type.DOWN:
			up.visible = false
			down.visible = true
			 
