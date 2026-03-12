extends Node2D
class_name Respawnable
enum TypeEnum { ONE, TWO, THREE, FOUR, FIVE, SIX, SEVEN, EIGHT }

@export var type: TypeEnum = TypeEnum.ONE
@export var respawn: bool = true

const TYPES := {
	TypeEnum.ONE: {
		"none": 0,
		"res://destructibles/resources/ores/stone_destructible.tres": 60,
		"res://destructibles/resources/ores/coal_destructible.tres": 15,
		"res://destructibles/resources/ores/tin_destructible.tres": 15,
		"res://destructibles/resources/ores/copper_destructible.tres": 15,
		"res://destructibles/resources/gems/aquamarine_destructible.tres": 20
	},
	TypeEnum.TWO: {
		"none": 0,
		"res://destructibles/resources/ores/stone_destructible.tres": 60,
		"res://destructibles/resources/ores/coal_destructible.tres": 15,
		"res://destructibles/resources/ores/tungsten_destructible.tres": 15,
		"res://destructibles/resources/ores/iron_destructible.tres": 15,
		"res://destructibles/resources/gems/topaz_destructible.tres": 20

	},
	TypeEnum.THREE: {
		"none": 0,
		"res://destructibles/resources/ores/stone_destructible.tres": 60,
		"res://destructibles/resources/ores/coal_destructible.tres": 15,
		"res://destructibles/resources/ores/silver_destructible.tres": 15,
		"res://destructibles/resources/ores/gold_destructible.tres": 15,
		"res://destructibles/resources/gems/amethyst_destructible.tres": 20

	},
	TypeEnum.FOUR: {
		"none": 0,
		"res://destructibles/resources/ores/stone_destructible.tres": 60,
		"res://destructibles/resources/ores/coal_destructible.tres": 15,
		"res://destructibles/resources/ores/palladium_destructible.tres": 15,
		"res://destructibles/resources/ores/platinum_destructible.tres": 15,
		"res://destructibles/resources/gems/emerald_destructible.tres": 20

	},
	TypeEnum.FIVE: {
		"none": 0,
		"res://destructibles/resources/ores/stone_destructible.tres": 60,
		"res://destructibles/resources/ores/coal_destructible.tres": 15,
		"res://destructibles/resources/ores/lead_destructible.tres": 15,
		"res://destructibles/resources/ores/orichalcum_destructible.tres": 15,
		"res://destructibles/resources/gems/sapphire_destructible.tres": 20

	},
	TypeEnum.SIX: {
		"none": 0,
		"res://destructibles/resources/ores/stone_destructible.tres": 60,
		"res://destructibles/resources/ores/coal_destructible.tres": 15,
		"res://destructibles/resources/ores/cobalt_destructible.tres": 15,
		"res://destructibles/resources/ores/mythril_destructible.tres": 15,
		"res://destructibles/resources/gems/ruby_destructible.tres": 20
	},
	TypeEnum.SEVEN: {
		"none": 0,
		"res://destructibles/resources/ores/stone_destructible.tres": 60,
		"res://destructibles/resources/ores/coal_destructible.tres": 15,
		"res://destructibles/resources/ores/titanium_destructible.tres": 15,
		"res://destructibles/resources/ores/adamantite_destructible.tres": 15,
		"res://destructibles/resources/gems/diamond_destructible.tres": 20
	},
	TypeEnum.EIGHT: {
		"none": 150,
		"res://destructibles/resources/ores/stone_destructible.tres": 30,
		"res://destructibles/resources/ores/iron_destructible.tres": 15,
		"res://destructibles/resources/ores/meteorite_destructible.tres": 15,
		"res://destructibles/resources/gems/peridot_destructible.tres": 20,
		"res://destructibles/resources/gems/diamond_destructible.tres": 20
	},
}


@export var object: PackedScene

var spawned_object: Node = null

func _ready() -> void:
	#GameManager.day_changed.connect(on_day_changed)
	check_or_spawn()

#func on_day_changed(new_day: int, new_day_of_week: int, new_week: int) -> void:
	#if respawn:
		#check_or_spawn()

func check_or_spawn() -> void:
	if spawned_object:
		spawned_object.queue_free()

	if object:
		var chosen_key := get_weighted_choice(TYPES[type])

		if chosen_key == "none":
			return
		spawned_object = object.instantiate()
		add_child(spawned_object)
		spawned_object.object_type = load(chosen_key)

func get_weighted_choice(weight_dict: Dictionary) -> String:
	var total_weight := 0
	for weight in weight_dict.values():
		total_weight += weight

	var rand := randi() % total_weight
	var running_sum := 0

	for key in weight_dict.keys():
		running_sum += weight_dict[key]
		if rand < running_sum:
			return key

	return weight_dict.keys()[0]

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("change_season"):
		type = (type + 1) % 8
		check_or_spawn()
