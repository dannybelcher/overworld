extends Resource
class_name Service

@export var service_name: String = "Service"
@export_multiline var description: String = ""
@export var icon: Texture2D

@export var required_items: Dictionary[Item, int] = {}

@export var gold_cost: int = 0

@export var output_items: Dictionary[Item, int] = {}

func can_afford(player_gold: int) -> bool:
	return player_gold >= gold_cost

func has_required_items(inventory) -> bool:
	for item in required_items:
		var amount = required_items[item]
		if not inventory.has_item(item, amount):
			return false
	return true

func get_requirements_text() -> String:
	var text = ""
	
	if required_items.size() > 0:
		text += "Requires:\n"
		for item in required_items:
			var amount = required_items[item]
			text += "  • " + item.name
			if amount > 1:
				text += " x" + str(amount)
			text += "\n"
	
	if gold_cost > 0:
		text += "  • " + str(gold_cost) + " Gold\n"
	
	return text

func get_output_text() -> String:
	var text = "Receive:\n"
	for item in output_items:
		var amount = output_items[item]
		text += "  • " + item.name
		if amount > 1:
			text += " x" + str(amount)
		text += "\n"
	return text
