extends Control

@onready var icon = $Icon
@onready var label = $Amount

func _process(delta):
	position = get_viewport().get_mouse_position() + Vector2(16, 16)
	
	if Inventory.cursor_item:
		icon.texture = Inventory.cursor_item.icon_texture
		label.text = str(Inventory.cursor_amount)
		visible = true
	else:
		visible = false
