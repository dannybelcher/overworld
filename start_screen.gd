extends Control

func _on_new_game_pressed() -> void:
	GameManager.save_number = 1
	get_tree().change_scene_to_file("res://main.tscn")

func _on_load_game_pressed() -> void:
	GameManager.save_number = 1
	get_tree().change_scene_to_file("res://main.tscn")
	pass

func _on_quit_pressed() -> void:
	pass
