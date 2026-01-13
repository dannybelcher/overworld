extends StaticBody2D

func use():
	DialogueManager.show_dialogue_balloon(load("res://dialogue/telescope.dialogue"), "start")
