extends StaticBody2D
class_name DestructibleObject

@export var type : Item.ItemType
@export var health : float = 10.0:
	set(value):
		health = value
		if health <= 0:
			on_destroyed()
@onready var damage_timer: Timer = $DamageTimer
var pending_damage_amount: float = 0.0
var pending_attack_type: Item.ItemType
var _initialized := false

@export var object_type : Destructible:
	set(value):
		object_type = value
		if object_type and not _initialized:
			_initialized = true
			_randomize_object_type()
			_apply_visuals_and_stats()

func _ready() -> void:
	damage_timer.timeout.connect(_on_damage_timer_timeout)

func _randomize_object_type():
	var new_type = object_type.duplicate()
	new_type.rock_type = randi() % new_type.ROCK_REGION_OPTIONS.size()
	object_type = new_type

func _apply_visuals_and_stats():
	if not object_type:
		return
	if $Sprite2D:
		$Sprite2D.texture = object_type.icon_texture
	type = object_type.type
	health = object_type.health

func deal_damage(
	attack_type: Item.ItemType,
	amount: float = 1.0,
	timer_length: float = 0.0
) -> void:

	if not damage_timer.is_stopped():
		return

	if attack_type == type:
		health -= amount
		play_hit_scale_effect()

	if timer_length > 0.0:
		damage_timer.start(timer_length)

func _on_damage_timer_timeout() -> void:
	pass

func play_hit_scale_effect():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.1)
	tween.tween_property(self, "scale", Vector2(1, 1), 0.1)

func on_destroyed() -> void:
	Inventory.add_item(object_type.item, object_type.amount)
	(get_tree().get_first_node_in_group("player") as Player).stats.add_experience(object_type.skill, object_type.xp)
	queue_free()
