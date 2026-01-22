extends Control
@onready var tab_container: TabContainer = $TabContainer
const BACKPACK_ICON = preload("uid://be3fn4bai5uqj")
const RELATIONSHIP_ICON = preload("uid://dby4jdx3kcvvx")
const SETTING_ICON = preload("uid://bvhtuue2u2amv")
const SKILL_ICON = preload("uid://6dexhg77ssa5")
const PAPERS_ICON = preload("uid://cgfxx2jt0fnk2")
const SAVE_LOAD_ICON = preload("uid://d0dpvquvb78mr")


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
