extends Control

@onready var banner: Banner = $UI/TabContainer/Banners/Banner
@onready var type: HBoxContainer = $UI/TabContainer/Banners/ScrollContainer/ShopInventory/Type
@onready var primary_color_container: GridContainer = $UI/TabContainer/Banners/ScrollContainer/ShopInventory/PrimaryColor
@onready var secondary_color_container: GridContainer = $UI/TabContainer/Banners/ScrollContainer/ShopInventory/SecondaryColor
@onready var emblem_container: GridContainer = $UI/TabContainer/Banners/ScrollContainer/ShopInventory/Emblem
@onready var emblem_color_container: GridContainer = $UI/TabContainer/Banners/ScrollContainer/ShopInventory/EmblemColor

var type_buttons: Array = []
var emblem_buttons: Array = []
var primary_color_buttons: Array = []
var secondary_color_buttons: Array = []
var emblem_color_buttons: Array = []

var selected_type_index := -1
var selected_primary_index := -1
var selected_secondary_index := -1
var selected_emblem_index := -1
var selected_emblem_color_index := -1

var primary_colors: Array = [
	Color.INDIAN_RED,
	Color.CORAL,
	Color.GOLDENROD,
	Color.SEA_GREEN,
	Color.ROYAL_BLUE,
	Color.MEDIUM_PURPLE,
	Color.SILVER,
	Color.DIM_GRAY,
	Color.CORNSILK
]

var secondary_colors: Array = [
	Color.INDIAN_RED,
	Color.CORAL,
	Color.GOLDENROD,
	Color.SEA_GREEN,
	Color.ROYAL_BLUE,
	Color.MEDIUM_PURPLE,
	Color.SILVER,
	Color.DIM_GRAY,
	Color.CORNSILK
]

var emblem_colors: Array = [
	Color.INDIAN_RED,
	Color.CORAL,
	Color.GOLDENROD,
	Color.SEA_GREEN,
	Color.ROYAL_BLUE,
	Color.MEDIUM_PURPLE,
	Color.SILVER,
	Color.DIM_GRAY,
	Color.CORNSILK
]

func _ready():
	type_buttons = get_buttons_from_hbox(type)
	for i in type_buttons.size():
		type_buttons[i].connect("pressed", Callable(self, "_on_type_button_pressed").bind(i))
	
	# Create primary color buttons
	for i in primary_colors.size():
		var btn = TextureButton.new()
		_set_button_color(btn, primary_colors[i])
		primary_color_container.add_child(btn)
		primary_color_buttons.append(btn)
		btn.connect("pressed", Callable(self, "_on_primary_color_button_pressed").bind(i))
	
	# Create secondary color buttons
	for i in secondary_colors.size():
		var btn = TextureButton.new()
		_set_button_color(btn, secondary_colors[i])
		secondary_color_container.add_child(btn)
		secondary_color_buttons.append(btn)
		btn.connect("pressed", Callable(self, "_on_secondary_color_button_pressed").bind(i))
	
	# Create emblem buttons
	for i in banner.emblems.size():
		var btn = Button.new()
		btn.text = ""
		emblem_container.add_child(btn)
		emblem_buttons.append(btn)
		btn.connect("pressed", Callable(self, "_on_emblem_button_pressed").bind(i))
	
	# Create emblem color buttons
	for i in emblem_colors.size():
		var btn = TextureButton.new()
		_set_button_color(btn, emblem_colors[i])
		emblem_color_container.add_child(btn)
		emblem_color_buttons.append(btn)
		btn.connect("pressed", Callable(self, "_on_emblem_color_button_pressed").bind(i))
	
	# Select first options by default
	_on_primary_color_button_pressed(0)
	_on_secondary_color_button_pressed(0)
	_on_emblem_color_button_pressed(0)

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
	banner.set_type(index)
	selected_type_index = index
	_highlight_buttons(type_buttons, selected_type_index)

func _on_primary_color_button_pressed(index: int):
	banner.set_primary_color(primary_colors[index])
	selected_primary_index = index
	_highlight_buttons(primary_color_buttons, selected_primary_index)

func _on_secondary_color_button_pressed(index: int):
	banner.set_secondary_color(secondary_colors[index])
	selected_secondary_index = index
	_highlight_buttons(secondary_color_buttons, selected_secondary_index)

func _on_emblem_button_pressed(index: int):
	banner.set_emblem(index)
	selected_emblem_index = index
	_highlight_buttons(emblem_buttons, selected_emblem_index)

func _on_emblem_color_button_pressed(index: int):
	banner.set_emblem_color(emblem_colors[index])
	selected_emblem_color_index = index
	_highlight_buttons(emblem_color_buttons, selected_emblem_color_index)

func _highlight_buttons(buttons: Array, selected_index: int) -> void:
	for i in range(buttons.size()):
		buttons[i].scale = Vector2(1, 1)
		if buttons[i] is TextureButton:
			buttons[i].modulate = Color(1, 1, 1)

	if selected_index >= 0 and selected_index < buttons.size():
		var btn = buttons[selected_index]
		btn.scale = Vector2(1.2, 1.2)

func _on_buy_button_pressed() -> void:
	pass
	#check inv for right items
	#remove items
	#add banner item
	#close banner shop
