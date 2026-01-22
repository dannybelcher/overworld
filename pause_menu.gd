extends Control
@onready var tab_container: TabContainer = $TabContainer
const BACKPACK_ICON = preload("uid://be3fn4bai5uqj")
const RELATIONSHIP_ICON = preload("uid://dby4jdx3kcvvx")
const SETTING_ICON = preload("uid://bvhtuue2u2amv")
const SKILL_ICON = preload("uid://6dexhg77ssa5")
const PAPERS_ICON = preload("uid://cgfxx2jt0fnk2")
const SAVE_LOAD_ICON = preload("uid://d0dpvquvb78mr")
const START_SCREEN = preload("uid://cjofx7uarid47")

@onready var load: Button = $TabContainer/SaveLoad/VBoxContainer/Load
@onready var quit_title: Button = $TabContainer/SaveLoad/VBoxContainer/QuitTitle
@onready var quit_desktop: Button = $TabContainer/SaveLoad/VBoxContainer/QuitDesktop
@onready var master_vol: HSlider = $TabContainer/Settings/MasterVol
@onready var music_vol: HSlider = $TabContainer/Settings/MusicVol
@onready var sfx_vol: HSlider = $TabContainer/Settings/SFXVol

func _ready() -> void:
	var tab_bar := tab_container.get_tab_bar()
	tab_bar.theme = null
	
	tab_container.set_tab_icon(0, BACKPACK_ICON)
	tab_container.set_tab_icon(1, RELATIONSHIP_ICON)
	tab_container.set_tab_icon(2, SKILL_ICON)
	tab_container.set_tab_icon(3, PAPERS_ICON)
	tab_container.set_tab_icon(4, SAVE_LOAD_ICON)
	tab_container.set_tab_icon(5, SETTING_ICON)

	
	tab_container.set_tab_title(0, "")
	tab_container.set_tab_title(1, "")
	tab_container.set_tab_title(2, "")
	tab_container.set_tab_title(3, "")
	tab_container.set_tab_title(4, "")
	tab_container.set_tab_title(5, "")

func _on_quit_desktop_pressed() -> void:
	get_tree().quit()

func _on_vol_drag_ended(value_changed: bool) -> void:
	print(master_vol.value)
	print(music_vol.value)
	print(sfx_vol.value)
