extends Button

@onready var title: Label = $Title

@export var item : Item:
	set(value):
		item = value
		$Icon.texture = value.icon_texture
		#if item is Equipment:
			#$Icon.self_modulate = item.color
		title.text = item.name
		
@export var amount: int = 1:
	set(value):
		amount = value
		$Amount.text = str(value)
		if amount <= 0:
			queue_free()
			
@export var price: int:
	set(value):
		print(value)
		$Price.text = "$" + str(value)
		
func add_amount(value: int):
	amount += value

func _on_pressed() -> void:
	if ShopSystem.buy_item(item, price):
		Inventory.add_item(item, 1)
		add_amount(-1)
