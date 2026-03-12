extends StaticBody2D

func interact():
	DialogueManager.show_dialogue_balloon(load("res://dialogue/telescope.dialogue"), "start")
