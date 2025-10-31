extends Area2D
class_name EnvironmentalArea

enum Type { HOT, COLD, POISON }

@export var type: Type
@export var stats: Stats
@export var damage_interval: float = 0.25
@onready var hitbox: Hitbox = $Hitbox

var player: Player
var damage_timer: float = 0.0

func _process(delta: float) -> void:
	if player:
		damage_timer -= delta
		if damage_timer <= 0.0:
			if _player_can_take_damage():
				player.take_hit(hitbox)
			damage_timer = damage_interval

func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox and area.get_parent() is Player:
		player = area.get_parent()

func _on_area_exited(area: Area2D) -> void:
	if area is Hurtbox and area.get_parent() is Player:
		player = null

func _player_can_take_damage() -> bool:
	if not player or not player.stats:
		return false

	var type_name = Type.keys()[type]
	
	if GameManager.player_race == Stats.Race.ELF and type_name == "HOT":
		return false
	if GameManager.player_race == Stats.Race.FROSTKIN and type_name == "COLD":
		return false
	if GameManager.player_race == Stats.Race.MER and type_name == "POISON":
		return false
		
	return not player.stats.current_status_effects.has(type_name + "_RESIST")
