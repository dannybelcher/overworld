extends Control

@onready var banner: Banner = $UI/TabContainer/Banners/Banner
@onready var type: HBoxContainer = $UI/TabContainer/Banners/ScrollContainer/ShopInventory/Type
@onready var primary_color_container: HBoxContainer = $UI/TabContainer/Banners/ScrollContainer/ShopInventory/PrimaryColor
@onready var secondary_color_container: HBoxContainer = $UI/TabContainer/Banners/ScrollContainer/ShopInventory/SecondaryColor

var type_buttons: Array = []

var primary_colors: Array = [
	Color.RED,
	Color.ROYAL_BLUE,
	Color.SEA_GREEN,
	Color.SILVER,
	Color.CORAL,
	Color.GOLD,
]

var secondary_colors: Array = [
	Color.RED,
	Color.ROYAL_BLUE,
	Color.SEA_GREEN,
	Color.SILVER,
	Color.CORAL,
	Color.GOLD 
]

func _ready():
	type_buttons = get_buttons_from_hbox(type)
	for i in type_buttons.size():
		type_buttons[i].connect("pressed", Callable(self, "_on_type_button_pressed").bind(i))

	for i in primary_colors.size():
		var btn = Button.new()
		btn.text = ""
		btn.modulate = primary_colors[i]
		primary_color_container.add_child(btn)
		btn.connect("pressed", Callable(self, "_on_primary_color_button_pressed").bind(i))

	for i in secondary_colors.size():
		var btn = Button.new()
		btn.text = ""
		btn.modulate = secondary_colors[i]
		secondary_color_container.add_child(btn)
		btn.connect("pressed", Callable(self, "_on_secondary_color_button_pressed").bind(i))

func get_buttons_from_hbox(hbox: HBoxContainer) -> Array:
	var buttons: Array = []
	for child in hbox.get_children():
		if child is Button:
			buttons.append(child)
	return buttons

func _on_type_button_pressed(index: int):
	banner.set_type(index)
	print("Banner type set to ", index)

func _on_primary_color_button_pressed(index: int):
	banner.set_primary_color(primary_colors[index])
	print("Banner primary color set to ", primary_colors[index])

func _on_secondary_color_button_pressed(index: int):
	banner.set_secondary_color(secondary_colors[index])
	print("Banner secondary color set to ", secondary_colors[index])
