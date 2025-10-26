extends Node2D
class_name Instrument

enum WoodType { OAK, MAPLE, ROSEWOOD, MAHOGANY, EBONY }
enum StringType { NYLON, BRONZE, SILVER, GOLD, PLATINUM }

@export var element_modifier: ElementModifier
@export var wood_type: WoodType
@export var string_type: StringType

@export var songs: Array[Song] = []
@export var equipped_index: int = 0

@onready var label: Label = $Control/CanvasLayer/Label
@onready var area_2d: Area2D = $Area2D
@onready var collision_shape_2d: CollisionShape2D = $Area2D/CollisionShape2D

var song_playing: bool = false
var playing_song: Song = null
var loop_timer: float = 0.0
var cooldown_timers: Dictionary = {}
var player

var resonance_drain_timer: float = 0.0

func _ready() -> void:
	if element_modifier:
		element_modifier = element_modifier.duplicate()
	update_label()
	player = get_tree().get_first_node_in_group("player")

	for s in songs:
		var t := Timer.new()
		t.one_shot = true
		t.wait_time = s.cooldown
		add_child(t)
		cooldown_timers[s] = t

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

	if event.is_action_pressed("play_song"):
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
				play_song(s)
				player.stats.add_resonance(-s.resonance_cost)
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
	return true

func play_song(song: Song) -> void:
	if not song or not can_remove_resonance(song):
		return

	match song.type:
		Song.Type.COMBAT:
			if song.damage_factor > 0:
				for area in area_2d.get_overlapping_areas():
					var object = area.get_parent()
					if object is DestructibleObject:
						object.deal_damage(object.type, song.damage_factor)
					if object is Enemy and area is Hurtbox:
						object.take_hit(player.hitbox)

			if song.heal_factor > 0:
				if player.stats.health < player.stats.max_health:
					player.stats.add_health(song.heal_factor)
					
		Song.Type.UTILITY:
			if song.damage_factor == 0 and song.heal_factor == 0:
				for area in area_2d.get_overlapping_areas():
					var object = area.get_parent()
					if object is Pushable:
						object.pull()

func update_label() -> void:
	if equipped_index >= 0 and equipped_index < songs.size():
		var s: Song = songs[equipped_index]
		label.text = s.name
		collision_shape_2d.shape.radius = s.radius
	else:
		label.text = "No Song"
		collision_shape_2d.shape.radius = 0
