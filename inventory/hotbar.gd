extends HBoxContainer
 
var currently_equipped : Item:
	set(value):
		currently_equipped = value
		var player = get_tree().get_first_node_in_group("player")
		if player != null and player is Player:
			player.currently_equipped = value
		equip.emit(value)
 
signal equip(item)
 
var index = 0:
	set(value):
		index = value
		
		for child in get_children():
			child.selector.visible = false
			
		if index >= get_child_count():
			index = 0
		elif index < 0:
			index = get_child_count() - 1
		currently_equipped = get_child(index).item
		get_child(index).selector.visible = true
		
func _input(event):
	if Inventory.initialized:
		if event is InputEvent and event.is_pressed():
			if event.is_action_pressed("hotbar_left"):
				index -= 1
			if event.is_action_pressed("hotbar_right"):
				index += 1
			Inventory.add_item(load("res://inventory/items/wood/birch_log.tres"), 1)
 
func update():
	for child in get_children():
		child.selector.visible = false
		
	currently_equipped = get_child(index).item
	get_child(index).selector.visible = true
	
func use_current():
	get_child(index).amount -= 1

func get_current():
	return get_child(index)
