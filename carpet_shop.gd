extends Control

@onready var carpet: Carpet = $Carpet
@onready var type: HBoxContainer = $ScrollContainer/ShopInventory/Type
@onready var primary_color_container: GridContainer = $ScrollContainer/ShopInventory/PrimaryColor
@onready var length: HBoxContainer = $ScrollContainer/ShopInventory/Length
@onready var width: HBoxContainer = $ScrollContainer/ShopInventory/Width

const BANNER_ITEM = preload("res://inventory/items/placeables/furniture/carpet1.tres")

var type_buttons: Array = []
var length_buttons: Array = []
var width_buttons: Array = []
var primary_color_buttons: Array = []

var selected_type_index := -1
var selected_primary_index := -1

var primary_colors: Array = [
	Color.CRIMSON,           # Deep red
	Color.DARK_RED,          # Rich burgundy
	Color.SADDLE_BROWN,      # Warm brown
	Color.MIDNIGHT_BLUE,     # Deep navy
	Color.DARK_SLATE_BLUE,   # Royal purple-blue
	Color.DARK_OLIVE_GREEN,  # Muted olive
	Color.DARK_GOLDENROD,    # Mustard gold
	Color.INDIAN_RED,        # Terracotta
	Color.PERU,              # Warm tan
	Color.DARK_SLATE_GRAY,   # Charcoal gray
	Color.MAROON,            # Deep wine
	Color.TEAL,              # Deep teal
	Color.FOREST_GREEN,      # Rich green
	Color.CHOCOLATE,         # Chocolate brown
	Color.SIENNA,            # Burnt orange
	Color(0.6, 0.3, 0.5),    # Mauve/dusty rose
	Color(0.4, 0.5, 0.6),    # Slate blue
	Color(0.7, 0.5, 0.3),    # Camel/tan
	Color(0.5, 0.4, 0.3),    # Warm taupe
	Color(0.3, 0.4, 0.5),    # Stormy blue
]

func _ready():
	carpet.set_type(0)
	carpet.set_primary_color(Color.CORNSILK)
	carpet.set_size_x(3)
	carpet.set_size_y(3)
	
	type_buttons = get_buttons_from_hbox(type)
	for i in type_buttons.size():
		type_buttons[i].connect("pressed", Callable(self, "_on_type_button_pressed").bind(i))
	
	length_buttons = get_buttons_from_hbox(length)
	for i in length_buttons.size():
		length_buttons[i].connect("pressed", Callable(self, "_on_length_button_pressed").bind(i))
	
	width_buttons = get_buttons_from_hbox(width)
	for i in width_buttons.size():
		width_buttons[i].connect("pressed", Callable(self, "_on_width_button_pressed").bind(i))
	
	for i in primary_colors.size():
		var btn = TextureButton.new()
		_set_button_color(btn, primary_colors[i])
		primary_color_container.add_child(btn)
		primary_color_buttons.append(btn)
		btn.connect("pressed", Callable(self, "_on_primary_color_button_pressed").bind(i))
	
	_on_type_button_pressed(0)
	_on_primary_color_button_pressed(primary_colors.size() - 1)

func get_buttons_from_hbox(hbox: HBoxContainer) -> Array:
	var buttons: Array = []
	for child in hbox.get_children():
		if child is Button:
			buttons.append(child)
	return buttons

func _set_button_color(button: TextureButton, color: Color) -> void:
	var size := 24
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	var center := Vector2(size / 2, size / 2)
	var radius := 8.0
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

func _on_type_button_pressed(index: int):
	carpet.set_type(index)
	selected_type_index = index
	_highlight_buttons(type_buttons, selected_type_index)

func _on_length_button_pressed(index: int):
	carpet.set_size_x(index + 1)

func _on_width_button_pressed(index: int):
	carpet.set_size_y(index + 1)
	
func _on_primary_color_button_pressed(index: int):
	carpet.set_primary_color(primary_colors[index])
	selected_primary_index = index
	_highlight_buttons(primary_color_buttons, selected_primary_index)

func _highlight_buttons(buttons: Array, selected_index: int) -> void:
	for i in range(buttons.size()):
		buttons[i].scale = Vector2(1, 1)
		if buttons[i] is TextureButton:
			buttons[i].modulate = Color(1, 1, 1)

	if selected_index >= 0 and selected_index < buttons.size():
		var btn = buttons[selected_index]
		btn.scale = Vector2(1.2, 1.2)

func _on_buy_button_pressed() -> void:
	var item: Item = BANNER_ITEM.duplicate(true)
	
	item.template_path = BANNER_ITEM.resource_path
	item.primary_color = carpet.primary_color
	item.secondary_color = carpet.secondary_color
	item.sub_item_type = carpet.type
	item.placement_size = Vector2i(carpet.length, carpet.width)
	Inventory.add_item(item, 1)

	print("Created banner item:",
		"\n  primary =", item.primary_color,
		"\n  secondary =", item.secondary_color,
	)
	#check inv for right items
	#remove items
	#add banner item
