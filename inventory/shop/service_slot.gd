extends Button

@export var service: Service
@onready var title: Label = $Title
@onready var texture_rect: TextureRect = $TextureRect
@onready var cost: Label = $Cost

func set_service(service_data: Service):
	service = service_data
	
	title.text = service_data.service_name
	texture_rect.texture = service.output_items.keys()[0].icon_texture
	cost.text = "$" + str(service.gold_cost)
	update_button_state()

func update_button_state():
	var player = get_tree().get_first_node_in_group("player")
	var can_use = service.can_afford(player.stats.gold) and service.has_required_items(Inventory)
	
	disabled = not can_use
	
	if disabled:
		queue_free()

func _on_pressed() -> void:
	if ShopSystem.use_service(service):
		update_button_state()
