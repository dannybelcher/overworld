extends Item
class_name PlaceableItem
enum PLACEABLE_TYPE { FURNITURE, PROCESSOR, CONTAINER } 
@export var type: PLACEABLE_TYPE

@export var container_resource: ContainerResource
@export var processor_resource: Processor
