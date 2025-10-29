extends Control

@onready var camera: Camera2D = $Camera2D
@onready var main_menu: Panel = $MainMenu
@onready var start_game_menu: Panel = $StartGameMenu
@onready var new_game_menu: Panel = $NewGameMenu
@onready var save_buttons: Array = [
	$StartGameMenu/HBoxContainer/VBoxContainer/SaveGame1,
	$StartGameMenu/HBoxContainer/VBoxContainer/SaveGame2,
	$StartGameMenu/HBoxContainer/VBoxContainer/SaveGame3
]
@onready var text_edit: TextEdit = $NewGameMenu/HBoxContainer/VBoxContainer/TextEdit
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const SAVE_FILE_NAMES = [
	"building_layer_data.json",
	"character_data.json",
	"container_data.json",
	"farming_data.json",
	"game_data.json",
	"house_data.json",
	"inventory_data.json"
]
const CHARACTER_MASTER_SHEET = preload("res://base_entities/CHARACTER_MASTER_SHEET.json")

var save_slot_selected = 0
var player_name = ""
var player_race: Stats.Race
var player_skin_tone: Color

func _ready():
	for i in save_buttons.size():
		_update_save_button(save_buttons[i], i + 1)

func _on_start_pressed() -> void:
	_move_camera_to(start_game_menu)

func _on_back_pressed() -> void:
	_move_camera_to(main_menu)

func _on_new_game_back_pressed() -> void:
	_move_camera_to(start_game_menu)

func _show_new_game_menu() -> void:
	_move_camera_to(new_game_menu)

func _on_save_game_pressed(index: int) -> void:
	var slot = index + 1
	if save_buttons[index].text == "Create New Save":
		save_slot_selected = slot
		_show_new_game_menu()
	else:
		GameManager.save_number = slot
		get_tree().change_scene_to_file("res://main.tscn")

func _on_save_game_1_pressed() -> void: _on_save_game_pressed(0)
func _on_save_game_2_pressed() -> void: _on_save_game_pressed(1)
func _on_save_game_3_pressed() -> void: _on_save_game_pressed(2)

func _on_create_character_pressed() -> void:
	if _write_game_data(save_slot_selected) and player_name != "":
		GameManager.save_number = save_slot_selected
		get_tree().change_scene_to_file("res://main.tscn")

func _on_color_picker_button_color_changed(color: Color) -> void:
	animated_sprite_2d.self_modulate = color
	player_skin_tone = color

func _on_text_edit_text_set() -> void:
	player_name = text_edit.text

func _on_text_edit_text_changed() -> void:
	player_name = text_edit.text

func _on_option_button_item_selected(index: int) -> void:
	print(index)
	player_race = index

func _on_delete_save_1_pressed() -> void: _on_delete_game_pressed(0)
func _on_delete_save_2_pressed() -> void: _on_delete_game_pressed(1)
func _on_delete_save_3_pressed() -> void: _on_delete_game_pressed(2)

func _on_delete_game_pressed(i: int):
	var slot = i + 1
	_reset_save_slot(slot)
	_update_save_button(save_buttons[i], slot)

func _update_save_button(button: Button, slot: int) -> void:
	var game_data = _load_json(_get_file_path(slot, "game_data.json"))
	if game_data and game_data.get("player_name", "") != "":
		button.text = "Load Game %d" % slot
	else:
		button.text = "Create New Save"

func _write_game_data(slot: int) -> bool:
	var file_path = _get_file_path(slot, "game_data.json")
	_ensure_directory_exists(file_path.get_base_dir())
	
	var existing_data = _load_json(file_path)
	if not existing_data:
		existing_data = {}
	
	existing_data["player_name"] = player_name
	existing_data["player_skin_tone"] = player_skin_tone.to_html()
	existing_data["player_race"] = player_race
	
	return _save_json(file_path, existing_data)

func _reset_save_slot(slot: int) -> void:
	for file_name in SAVE_FILE_NAMES:
		var file_path = _get_file_path(slot, file_name)
		var content = CHARACTER_MASTER_SHEET.data if file_name == "character_data.json" else {}
		_save_json(file_path, content)

func _load_json(file_path: String) -> Variant:
	if not FileAccess.file_exists(file_path):
		return null
	
	var file = FileAccess.open(file_path, FileAccess.READ)
	if not file:
		return null
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	if json.parse(json_string) == OK and json.data is Dictionary:
		return json.data
	return null

func _save_json(file_path: String, data: Variant) -> bool:
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if not file:
		return false
	
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	return true

func _get_file_path(slot: int, file_name: String) -> String:
	return "res://save_data%d/%s" % [slot, file_name]

func _ensure_directory_exists(dir_path: String) -> void:
	if not DirAccess.dir_exists_absolute(dir_path):
		DirAccess.make_dir_recursive_absolute(dir_path)

func _move_camera_to(panel: Panel) -> void:
	var viewport_width = get_viewport_rect().size.x
	var target_pos = Vector2(panel.position.x + viewport_width / 2, camera.position.y)
	create_tween().tween_property(camera, "position", target_pos, 0.5)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_IN_OUT)


func _on_rotate_button_pressed() -> void:
	var anim = (animated_sprite_2d.animation.to_int() + 1) % 4
	
	if anim == 3:
		animated_sprite_2d.scale.x = -5.0
	else: 
		animated_sprite_2d.scale.x = 5.0

	animated_sprite_2d.play(str(anim))
