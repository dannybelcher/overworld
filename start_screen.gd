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
@onready var skin_buttons = [
	$NewGameMenu/HBoxContainer/VBoxContainer/HBoxContainer/ButtonSkin1,
	$NewGameMenu/HBoxContainer/VBoxContainer/HBoxContainer/ButtonSkin2,
	$NewGameMenu/HBoxContainer/VBoxContainer/HBoxContainer/ButtonSkin3,
	$NewGameMenu/HBoxContainer/VBoxContainer/HBoxContainer/ButtonSkin4
]
@onready var option_button: OptionButton = $NewGameMenu/HBoxContainer/VBoxContainer/OptionButton
@onready var pronoun_options: OptionButton = $NewGameMenu/HBoxContainer/VBoxContainer/PronounOptions

const SAVE_FILE_NAMES = [
	"building_layer_data.json",
	"carpet_layer.json",
	"character_data.json",
	"container_data.json",
	"farming_data.json",
	"game_data.json",
	"inventory_data.json",
	"instrument_data.json"
]

const CHARACTER_MASTER_SHEET = preload("res://base_entities/CHARACTER_MASTER_SHEET.json")
const default_inventory = preload("res://base_entities/default_inventory.json")

var save_slot_selected = 0
var player_name = ""
var player_race: Stats.Race
var player_skin_tone: Color
var selected_skin_index := -1
var highlight_tween: Tween

const SKIN_TONES := {
	0: [Color("#f5d6c6"), Color("#d2a679"), Color("#8d5524"), Color("#5c4033")],
	1: [Color("#f8b79f"),Color("#f4947a"), Color("#f17256"), Color("#d95a3f")],
	2: [Color("#b5e3f6"), Color("#89c3f9"), Color("#6a8ee8"), Color("#7b7ed9")],
	3: [Color("#d5e7a0"), Color("#9ed9a0"), Color("#6cc4a0"), Color("#3ba58c")],
	4: [Color("#b0a89d"), Color("#8f867d"), Color("#6f675f"), Color("#625c56")]
}

func _ready():
	for i in save_buttons.size():
		_update_save_button(save_buttons[i], i + 1)

	for i in range(skin_buttons.size()):
		skin_buttons[i].connect("pressed", Callable(self, "_on_skin_button_pressed").bind(i))
	
	text_edit.text = "Player"
	option_button.select(0)
	pronoun_options.select(0)
	_update_skin_tone_buttons()
	_on_skin_button_pressed(0)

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

func _on_text_edit_text_set() -> void:
	player_name = text_edit.text

func _on_text_edit_text_changed() -> void:
	player_name = text_edit.text

func _on_option_button_item_selected(index: int) -> void:
	player_race = index
	_update_skin_tone_buttons()
	_on_skin_button_pressed(0)
	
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
		var content = {} 
		
		if file_name == "character_data.json":
			content = CHARACTER_MASTER_SHEET.data
		if file_name == "inventory_data.json":
			content = default_inventory.data
			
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

func _update_skin_tone_buttons() -> void:
	var tones = SKIN_TONES.get(player_race, [])
	for i in range(skin_buttons.size()):
		if i < tones.size():
			skin_buttons[i].show()
			_set_button_color(skin_buttons[i], tones[i])
		else:
			skin_buttons[i].hide()

func _set_button_color(button: TextureButton, color: Color) -> void:
	var size := 32
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var center := Vector2(size / 2, size / 2)
	var radius := 13.0
	var outline_thickness := 1.0

	for y in range(size):
		for x in range(size):
			var dist := center.distance_to(Vector2(x, y))
			if dist <= radius:
				if dist >= radius - outline_thickness:
					img.set_pixel(x, y, Color(1, 1, 1))
				else:
					img.set_pixel(x, y, color)

	var tex := ImageTexture.create_from_image(img)
	button.texture_normal = tex
	button.texture_hover = tex
	button.texture_pressed = tex
	button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	button.custom_minimum_size = Vector2(size, size)
	button.modulate = Color.WHITE

func _on_skin_button_pressed(index: int) -> void:
	var tones = SKIN_TONES.get(player_race, [])
	if index >= tones.size():
		return

	player_skin_tone = tones[index]
	animated_sprite_2d.self_modulate = player_skin_tone
	selected_skin_index = index
	_highlight_selected_skin_button()

func _highlight_selected_skin_button() -> void:
	for i in range(skin_buttons.size()):
		skin_buttons[i].scale = Vector2(1, 1)
		skin_buttons[i].modulate = Color(1, 1, 1)

	if selected_skin_index >= 0:
		var btn = skin_buttons[selected_skin_index]
		btn.scale = Vector2(1.2, 1.2)
