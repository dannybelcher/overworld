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
 
		if index >= get_child_count():
			index = 0
		elif index < 0:
			index = get_child_count() - 1
		queue_redraw()
		currently_equipped = get_child(index).item
 
func _draw():
	draw_rect(Rect2( get_child(index).position, get_child(index).size), Color.WHITE, false, 1)
 
func _input(event):
	if Inventory.initialized:
		if event is InputEvent and event.is_pressed():
			if event.is_action_pressed("hotbar_left"):
				index -= 1
			if event.is_action_pressed("hotbar_right"):
				index += 1
 
func update():
	currently_equipped = get_child(index).item
	#index = index
 
func use_current():
	get_child(index).amount -= 1

func get_current():
	return get_child(index)
