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

	await fade_rect.fade_in(2)
	
	GameManager.advance_day()
	GameManager.is_paused = true

	time_controller.time = time_controller.dawn_start
	time_controller.clock_time = time_controller.time * time_controller.cycle_length
	time_controller.update_clock_display(true)
	GameManager.is_paused = false
	
	fade_rect.fade_out(2)
