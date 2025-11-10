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
const SUMMON = preload("res://base_entities/WoodcutterSummon.tscn")
var max_summons: int = 3

var is_equipped: bool = false
var song_playing: bool = false
var playing_song: Song = null
var loop_timer: float = 0.0
var cooldown_timers: Dictionary = {}
var player: Player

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
	if not song or not can_remove_resonance(song):
		return
		
	var damage = song.damage_factor + (string_type + 1)
	var element_type = get_element()

	match song.type:
		Song.Type.COMBAT:
			for area in area_2d.get_overlapping_areas():
				var object = area.get_parent()
				if object is DestructibleObject:
					object.deal_damage(object.type, damage)
					
				if object is Enemy and area is Hurtbox:
							object.take_magic_damage(
								player.hitbox,
								damage,
								element_type
							)
							
				if object is TorchTrigger:
					if element_modifier and song.damage_factor > 0:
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
				summon()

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

func summon():
	if not SUMMON:
		return

	var spawn = SUMMON.instantiate() as Summon
	spawn.tier = Summon.Tier.THREE
	var root = get_tree().get_current_scene()
	root.add_child(spawn)

	var valid_pos = player.global_position
	var nav_map: TileMapLayer = get_tree().get_first_node_in_group("navigation_area")
	
	if nav_map:
		var current_area = null
		var area_rect: Rect2
		
		if AreaManager.current_area:
			current_area = AreaManager.current_area
			area_rect = AreaManager.get_area_rect(current_area)
		
		var max_attempts = 30
		var found_valid = false
		
		for attempt in range(max_attempts):
			var offset = Vector2(randf_range(-128, 128), randf_range(-128, 128))
			var desired_pos = player.global_position + offset
			
			if current_area and not area_rect.has_point(desired_pos):
				continue
			
			var local_pos = nav_map.to_local(desired_pos)
			var map_pos = nav_map.local_to_map(local_pos)
			
			if nav_map.get_cell_source_id(map_pos) != -1:
				var tile_world_pos = nav_map.to_global(nav_map.map_to_local(map_pos))
				if current_area and area_rect.has_point(tile_world_pos):
					valid_pos = tile_world_pos
					found_valid = true
					break
		
		if not found_valid:
			var player_local = nav_map.to_local(player.global_position)
			var player_map_pos = nav_map.local_to_map(player_local)
			var best_dist := INF
			
			for radius in range(1, 15):
				for x_offset in range(-radius, radius + 1):
					for y_offset in range(-radius, radius + 1):
						if abs(x_offset) != radius and abs(y_offset) != radius:
							continue
						
						var check_pos = player_map_pos + Vector2i(x_offset, y_offset)
						
						if nav_map.get_cell_source_id(check_pos) == -1:
							continue
						
						var world_pos = nav_map.to_global(nav_map.map_to_local(check_pos))
						
						if current_area and not area_rect.has_point(world_pos):
							continue
						
						var dist = player.global_position.distance_to(world_pos)
						if dist < best_dist:
							best_dist = dist
							valid_pos = world_pos
							found_valid = true
				
				if found_valid:
					break
	
	spawn.global_position = valid_pos

	if "initialize" in spawn:
		spawn.initialize()

	if SummonManager.current_summons == null:
		SummonManager.current_summons = []

	if SummonManager.current_summons.size() >= (wood_type + 1) * 3:
		var oldest = SummonManager.current_summons[0]
		if oldest:
			oldest.queue_free()
		SummonManager.current_summons.remove_at(0)
	
	SummonManager.current_summons.append(spawn)
