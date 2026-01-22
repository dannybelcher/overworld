extends Control
@onready var tab_container: TabContainer = $TabContainer
const BACKPACK_ICON = preload("uid://be3fn4bai5uqj")
const RELATIONSHIP_ICON = preload("uid://dby4jdx3kcvvx")
const SETTING_ICON = preload("uid://bvhtuue2u2amv")
const PAPERS_ICON = preload("uid://cgfxx2jt0fnk2")
const SAVE_LOAD_ICON = preload("uid://d0dpvquvb78mr")
const START_SCREEN = preload("uid://cjofx7uarid47")
const STAR_ICON = preload("uid://6dexhg77ssa5")

@onready var load: Button = $TabContainer/SaveLoad/VBoxContainer/Load
@onready var quit_title: Button = $TabContainer/SaveLoad/VBoxContainer/QuitTitle
@onready var quit_desktop: Button = $TabContainer/SaveLoad/VBoxContainer/QuitDesktop
@onready var master_vol: HSlider = $TabContainer/Settings/MasterVol
@onready var music_vol: HSlider = $TabContainer/Settings/MusicVol
@onready var sfx_vol: HSlider = $TabContainer/Settings/SFXVol

@onready var farming: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Farming"
@onready var woodcutting: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Woodcutting"
@onready var mining: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Mining"
@onready var fishing: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Fishing"
@onready var foraging: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Foraging"
@onready var crafting: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Crafting"
@onready var combat: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Combat"
@onready var magic: HBoxContainer = $"TabContainer/Skills and Stats/Skills/Magic"

func initialize() -> void:
	print((get_tree().get_first_node_in_group("player") as Player).stats.levels)
	var tab_bar := tab_container.get_tab_bar()
	tab_bar.theme = null
	
	tab_container.set_tab_icon(0, BACKPACK_ICON)
	tab_container.set_tab_icon(1, RELATIONSHIP_ICON)
	tab_container.set_tab_icon(2, STAR_ICON)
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
	var music_player := get_tree().get_first_node_in_group("music_manager") as AudioStreamPlayer
	
	var db := slider_to_db(music_vol.value)
	music_player.volume_db = db
	
func slider_to_db(slider_value: float) -> float:
	var normalized := slider_value / 1200.0
	return linear_to_db(normalized)
