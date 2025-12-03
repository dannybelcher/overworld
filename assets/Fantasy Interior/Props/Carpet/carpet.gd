extends ItemPickup

func interact():
	pickup(get_tree().get_first_node_in_group("carpet_layer"))
