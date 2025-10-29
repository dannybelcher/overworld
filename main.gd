extends Node2D

func _ready() -> void:
	GameManager.initialize()
	AreaManager.initialize()
	Inventory.initialize()
	ContainerManager.initialize()
	BuildingManager.initialize()
	NPCManager.initialize()
