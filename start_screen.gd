extends Control

@onready var camera: Camera2D = $Camera2D
@onready var main_menu: Panel = $MainMenu
@onready var start_game_menu: Panel = $StartGameMenu
@onready var new_game_menu: Panel = $NewGameMenu

var current_panel := 0

func _on_start_pressed() -> void:
	var viewport_width = get_viewport_rect().size.x
	var target_pos = Vector2(start_game_menu.position.x + viewport_width / 2, camera.position.y)

	var tween = create_tween()
	tween.tween_property(camera, "position", target_pos, 0.5)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
	
func _on_save_game_1_pressed() -> void:
	GameManager.save_number = 1 
	get_tree().change_scene_to_file("res://main.tscn")

func _on_save_game_2_pressed() -> void:
	GameManager.save_number = 2
	get_tree().change_scene_to_file("res://main.tscn")

func _on_save_game_3_pressed() -> void:
	var viewport_width = get_viewport_rect().size.x
	var target_pos = Vector2(new_game_menu.position.x + viewport_width / 2, camera.position.y)

	var tween = create_tween()
	tween.tween_property(camera, "position", target_pos, 0.5)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
		
func _on_back_pressed() -> void:
	var viewport_width = get_viewport_rect().size.x
	var target_pos = Vector2(main_menu.position.x + viewport_width / 2, camera.position.y)

	var tween = create_tween()
	tween.tween_property(camera, "position", target_pos, 0.5)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)

	current_panel = 0

func _on_new_game_back_pressed() -> void:
	var viewport_width = get_viewport_rect().size.x
	var target_pos = Vector2(start_game_menu.position.x + viewport_width / 2, camera.position.y)

	var tween = create_tween()
	tween.tween_property(camera, "position", target_pos, 0.5)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)
