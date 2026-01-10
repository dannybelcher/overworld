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

func deal_damage(attack_type : Item.ItemType, amount : float = 1.0, timer_length: float = 0.0):
	pending_damage_amount = amount
	pending_attack_type = attack_type
	damage_timer.start(timer_length)

func play_hit_scale_effect():
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.1).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector2(1, 1), 0.1).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_IN)

func on_destroyed() -> void:
	if object_type:
		Inventory.add_item(object_type.item, object_type.amount)
	if get_parent():
		if get_parent() is Respawnable:
			get_parent().spawned_object.queue_free()
		else:
			get_parent().queue_free()
	else:
		queue_free()

func _on_damage_timer_timeout() -> void:
	if pending_attack_type == type:
		health -= pending_damage_amount
		play_hit_scale_effect()
