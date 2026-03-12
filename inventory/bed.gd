extends ItemPickup
class_name Bed

@onready var time_controller = get_tree().get_first_node_in_group("time")
@onready var fade_rect: FadeRect = get_tree().get_first_node_in_group("fade")

func interact():
	sleep_until_morning()

func use_item():
	sleep_until_morning()

func sleep_until_morning() -> void:
	if not time_controller or not fade_rect:
		return

	GameManager.is_paused = true
	
	await fade_rect.fade_in(2)
	var player = get_tree().get_first_node_in_group("player")
	
	if time_controller.time >= 0.0 and time_controller.time <= 1.0/24.0:
		player.stats.set_stamina(player.stats.max_stamina * .75)
		player.stats.set_resonance(player.stats.resonance + (player.stats.max_resonance * .175))

	elif time_controller.time > 1.0/24.0 and time_controller.time <= 2.0/24.0:
		player.stats.set_stamina(player.stats.max_stamina * .5)
		player.stats.set_resonance(player.stats.resonance + (player.stats.max_resonance * .10))

	else:
		player.stats.set_stamina(player.stats.max_stamina)
		player.stats.set_resonance(player.stats.resonance + (player.stats.max_resonance * .25))

	time_controller.time = time_controller.dawn_start
	time_controller.clock_time = time_controller.time * time_controller.cycle_length
	time_controller.update_clock_display(true)
	time_controller._advance_day()
	
	GameManager.is_paused = false
	
	fade_rect.fade_out(2)
