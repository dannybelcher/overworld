extends Node2D
class_name Instrument

enum WoodType { OAK, MAPLE, ROSEWOOD, MAHOGANY, EBONY }
enum StringType { NYLON, BRONZE, SILVER, GOLD, PLATINUM }

@export var element_modifier: ElementModifier: set = set_elemental_modifier
@export var wood_type: WoodType
@export var string_type: StringType

@export var songs: Array[Song] = []
@export var equipped_index: int = 0

@onready var label: Label = $Control/CanvasLayer/Label
@onready var area_2d: Area2D = $Area2D
@onready var collision_shape_2d: CollisionShape2D = $Area2D/CollisionShape2D
const projectile_scene = preload("res://projectile/projectile.tscn")

var max_summons: int = 3

var is_equipped: bool = false
var song_playing: bool = false
var playing_song: Song = null
var loop_timer: float = 0.0
var cooldown_timers: Dictionary = {}
var player: Node = null

var resonance_drain_timer: float = 0.0
var SAVE_PATH = ""
var initialized := false

func _ready() -> void:
	SAVE_PATH = "res://save_data" + str(GameManager.save_number) + "/instrument_data.json"
	load_instrument_data()
	GameManager.save_game.connect(_on_save_game)
	update_label()

	player = get_tree().get_first_node_in_group("player")

	for s in songs:
		var t := Timer.new()
		t.one_shot = true
		t.wait_time = s.cooldown
		add_child(t)
		cooldown_timers[s] = t

func _on_save_game() -> void:
	save_instrument_data()

func _process(delta: float) -> void:
	if not player:
		return

	if song_playing and playing_song and playing_song.looping:
		if can_remove_resonance(playing_song):
			var cost_per_second = playing_song.resonance_cost
			player.stats.add_resonance(-cost_per_second * delta)
		else:
			song_playing = false
			playing_song = null
			return

		play_song(playing_song)
		loop_timer -= delta
		if loop_timer <= 0.0:
			play_song(playing_song)
			loop_timer = max(playing_song.cooldown, 0.1)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed():
		var idx := int(event.keycode) - KEY_1
		if idx >= 0 and idx < songs.size():
			equipped_index = idx
			update_label()
			
		if event.is_action_pressed("play_song") and is_equipped:
			if equipped_index >= 0 and equipped_index < songs.size():
				var s: Song = songs[equipped_index]

				if s.looping:
					playing_song = s
					song_playing = true
					loop_timer = 0.0
				else:
					var cooldown_timer: Timer = cooldown_timers.get(s)
					if cooldown_timer and not cooldown_timer.is_stopped():
						return
					if can_remove_resonance(s):
						player.stats.add_resonance(-s.resonance_cost)
						play_song(s)
					if cooldown_timer:
						cooldown_timer.start()

	elif event.is_action_released("play_song"):
		if playing_song and playing_song.looping:
			playing_song = null
			song_playing = false

func can_remove_resonance(song: Song) -> bool:
	if not player:
		return false
	if song.resonance_cost > 0 and player.stats.resonance <= 0:
		return false
	if song.locations.size() > 0 and not song.locations.has(AreaManager.get_area_under_player().name):
		return false
	return true

func play_song(song: Song) -> void:
	print(0)
	if not song or not can_remove_resonance(song):
		return
		
	var damage = song.damage_factor + (string_type + 1)
	var element_type = get_element()

	match song.type:
		Song.Type.COMBAT:
			print(1)
			if song.projectile:
				fire_projectile(song)
			else:
			# For melee, AoE or instant damage around the player
				for area in area_2d.get_overlapping_areas():
					var object = area.get_parent()
					if object is DestructibleObject:
						object.deal_damage(object.type, damage)
					if object is Enemy and area is Hurtbox:
						object.take_magic_damage(player.hitbox, damage, element_type)
					if object is TorchTrigger and element_modifier and song.damage_factor > 0:
						object.on_magic_damage(element_modifier.element)
						
			if player.stats.health < player.stats.max_health:
				player.stats.add_health(song.heal_factor)
					
		Song.Type.UTILITY:
			if song.damage_factor == 0 and song.heal_factor == 0:
				for area in area_2d.get_overlapping_areas():
					var object = area.get_parent()
					if object is Pushable:
						object.pull()
						
		Song.Type.SUMMON:
			summon(song.summon_scene)

func fire_projectile(song: Song) -> void:
	if not song.projectile or not projectile_scene:
		return

	var proj_instance = projectile_scene.instantiate() as ProjectileObject
	var proj: Projectile = song.projectile.duplicate()
	proj.damage *= player.stats.levels[Stats.Skill.MAGIC]
	proj_instance.projectile = proj
	
	proj_instance.node_2d = player

	var offset_distance := 16.0
	var spawn_offset = player.last_input_vector.normalized() * offset_distance

	proj_instance.global_position = player.global_position + spawn_offset
	proj_instance.velocity = player.last_input_vector.normalized() * song.projectile.speed

	get_tree().current_scene.add_child(proj_instance)
	proj_instance.lifetime = song.projectile.duration

func update_label() -> void:
	if equipped_index >= 0 and equipped_index < songs.size():
		var s: Song = songs[equipped_index]
		label.text = s.name
		collision_shape_2d.shape.radius = s.radius
	else:
		label.text = "No Song"
		collision_shape_2d.shape.radius = 0

func set_elemental_modifier(em: ElementModifier):
	element_modifier = em

func get_element() -> GameManager.Element:
	if element_modifier != null:
		return element_modifier.element 
	else:
		return GameManager.Element.NORMAL

func save_instrument_data() -> void:
	var data := {
		"wood_type": int(wood_type),
		"string_type": int(string_type),
		"equipped_index": equipped_index,
		"element_modifier": "",
		"songs": []
	}

	if element_modifier and element_modifier.resource_path != "":
		data["element_modifier"] = element_modifier.resource_path

	for s in songs:
		if s and s.resource_path != "":
			data["songs"].append(s.resource_path)

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()

func load_instrument_data() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	
	var content := file.get_as_text()
	file.close()

	var result = JSON.parse_string(content)
	if typeof(result) != TYPE_DICTIONARY:
		return

	if result.has("wood_type"):
		wood_type = result["wood_type"]
	if result.has("string_type"):
		string_type = result["string_type"]
	if result.has("equipped_index"):
		equipped_index = result["equipped_index"]

	if result.has("element_modifier") and result["element_modifier"] != "":
		var em_path = result["element_modifier"]
		var em_res := ResourceLoader.load(em_path)
		if em_res:
			element_modifier = em_res

	if result.has("songs") and result["songs"] is Array:
		songs.clear()
		for s_path in result["songs"]:
			var s_res := ResourceLoader.load(s_path)
			if s_res:
				songs.append(s_res)

	update_label()

func summon(summon_scene: PackedScene) -> void:
	if not summon_scene:
		return
	var spawn = summon_scene.instantiate()
	spawn.global_position = player.global_position
	get_tree().current_scene.add_child(spawn)
