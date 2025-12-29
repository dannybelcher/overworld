class_name BaseEntity
extends CharacterBody2D

@export var stats: Stats
@export var RUN_MULTIPLIER: float = 1.5
@export var FRICTION: float = 500.0
@export var OUTLINE_COLOR: Color
@export var glove_sprites: Array[Node]
@export var armor_sprites: Array[Node]
@export var boots_sprites: Array[Node]
@export var skin_tone: Color

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var playback: AnimationNodeStateMachinePlayback = animation_tree.get("parameters/StateMachine/playback")
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hitbox: Hitbox = $Hitbox
@onready var effect_animation_player: AnimationPlayer = $EffectAnimationPlayer
@onready var collision_shape_2d: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var debug_add_resonance: bool = false
var debug_subtract_resonance: bool = false
var can_move: bool = true

var initialized := false

func initialize() -> void:
	if initialized:
		return
	initialized = true
	
	setup_stats()
	setup_connections()
	entity_ready()
	find_armor_sprites()
	find_boots_sprites()
	find_gloves_sprites()
	setup_material()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event = event as InputEventKey
		if key_event.keycode == KEY_BACKSPACE:
			debug_add_resonance = key_event.pressed
		elif key_event.keycode == KEY_TAB:
			debug_subtract_resonance = key_event.pressed

func _physics_process(delta: float) -> void:
	if debug_add_resonance:
		stats.add_stamina(5)
	if debug_subtract_resonance:
		stats.add_stamina(-5)
	
	handle_health_check()
	handle_state_machine(delta)

func setup_material() -> void:
	if name == "Player":
		skin_tone = GameManager.player_skin_tone
	if sprite_2d:
		sprite_2d.self_modulate = skin_tone
		for sprite in glove_sprites:
			sprite.self_modulate = skin_tone
		for sprite in armor_sprites:
			sprite.self_modulate = skin_tone
		for sprite in boots_sprites:
			sprite.self_modulate = skin_tone

func setup_stats() -> void:
	stats = stats.duplicate()
	
func setup_connections() -> void:
	if hurtbox:
		hurtbox.hurt.connect(take_hit.call_deferred)
	stats.no_health.connect(on_no_health)

func set_outline_color(color: Color) -> void:
	OUTLINE_COLOR = color
	if sprite_2d and sprite_2d.material:
		sprite_2d.material.set_shader_parameter("color", OUTLINE_COLOR)

func entity_ready() -> void:
	pass

func handle_state_machine(delta: float) -> void:
	var state = playback.get_current_node()
	match state:
		"IdleState", "MoveState", "SwimState":
			handle_idle_move_state(delta)
		"ChaseState":
			handle_chase_state(delta)
		"AttackState":
			handle_attack_state(delta)
		"AxeState":
			handle_axe_state(delta)
		"JumpState":
			handle_jump_state(delta)
		"HitState":
			handle_hit_state(delta)
			

func handle_idle_move_state(delta: float) -> void:
	apply_friction(delta)

func handle_chase_state(delta: float) -> void:
	pass

func handle_attack_state(delta: float) -> void:
	pass

func handle_jump_state(delta: float) -> void:
	pass

func handle_axe_state(delta: float) -> void:
	pass
	
func handle_hit_state(delta: float) -> void:
	apply_friction(delta)

func apply_friction(delta: float) -> void:
	if velocity != Vector2.ZERO:
		update_blend_position(velocity.normalized())
	velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
	move_and_slide()

func handle_health_check() -> void:
	if stats.health <= 0:
		on_no_health()

func take_hit(other_hitbox: Hitbox) -> void:
	var attacker = other_hitbox.get_parent()

	if attacker is ProjectileObject:
		take_magic_damage(attacker.velocity.normalized(), attacker.projectile.knockback, attacker.projectile.damage, attacker.projectile.element)
		return
		
	if stats.health > 0:
		var damage_to_deal: float = attacker.stats.damage + \
									attacker.stats.attack + \
									attacker.stats.racial_bonus_damage + \
									attacker.stats.levels[Stats.Skill.COMBAT]

		stats.health -= clampf(\
						damage_to_deal - (stats.defense_bonus + stats.defense), \
						1.0, \
						damage_to_deal - (stats.defense_bonus + stats.racial_bonus_defense))
		blink_red_flash(3, 0.1)

		if GameManager.music_mode == GameManager.MusicMode.MAJOR:
			stats.add_resonance(stats.resonance_build)
		else:
			stats.add_resonance(stats.resonance_build * 2)
		
		if stats.health > 0:
			velocity = other_hitbox.knockback_direction * attacker.stats.knockback
			playback.start("HitState")
		else: 
			velocity = other_hitbox.knockback_direction * attacker.stats.knockback / 2
			on_no_health()
		
func take_magic_damage(knockback_direction: Vector2, knockback: int, damage: int, type: GameManager.Element):
	if stats.health > 0:
		print(damage)
		var damage_to_deal: float = get_magic_damage(damage, type)
		print(damage_to_deal)
		var total_defense = stats.defense_bonus + stats.defense + stats.racial_bonus_defense
		var raw_damage = damage_to_deal - total_defense

		var clamped_damage = clampf(
			raw_damage,
			1.0,
			damage_to_deal - (stats.defense_bonus + stats.racial_bonus_defense)
		)

		stats.health -= clamped_damage
		blink_red_flash(3, 0.1)

		if GameManager.music_mode == GameManager.MusicMode.MAJOR:
			stats.add_resonance(stats.resonance_build)
		else:
			stats.add_resonance(stats.resonance_build * 2)
		
		if stats.health > 0:
			velocity = knockback_direction * knockback
			playback.start("HitState")
		else: 
			velocity = knockback_direction * knockback / 2
			on_no_health()

func get_magic_damage(damage: float, attack_element: GameManager.Element) -> float:
	var result = damage

	if (attack_element != GameManager.Element.NORMAL):
		if stats.weakness == attack_element:
			result *= 1.5
		
		elif stats.type == attack_element:
			result *= 0.75
		
		elif attack_element in stats.resistances:
			result *= 0.5

	return result
	
func get_all_sprites(node: Node = null) -> Array[Sprite2D]:
	if node == null:
		node = self
	var sprites: Array[Sprite2D] = []
	for child in node.get_children():
		if child is Sprite2D:
			sprites.append(child)
		sprites += get_all_sprites(child)
	return sprites

func blink_red_flash(times: int = 3, duration: float = 0.1) -> void:
	pass
	#var sprites = get_all_sprites()
	#
	#var original_colors = {}
	#for sprite in sprites:
		#original_colors[sprite] = sprite.modulate
	#
	#for i in range(times):
		#for sprite in sprites:
			#sprite.modulate = Color(1, 0, 0)
		#await get_tree().create_timer(duration).timeout
		#
		#for sprite in sprites:
			#sprite.modulate = original_colors[sprite]
		#await get_tree().create_timer(duration).timeout


func on_no_health() -> void:
	playback.travel("DeathState")
	collision_shape_2d.disabled = true
	handle_death()

func handle_death() -> void:
	pass

func get_player() -> Player:
	return get_tree().get_first_node_in_group("player")

func update_blend_position(direction_vector: Vector2) -> void:
	pass

func find_gloves_sprites():
	glove_sprites = find_children("GlovesSprite", "", true, false)

func find_armor_sprites():
	armor_sprites = find_children("ArmorSprite", "", true, false)

func find_boots_sprites():
	boots_sprites = find_children("BootsSprite", "", true, false)

func equip(item: Equipment):
	match item.item_type:
		#Item.ItemType.HAT:
			#hat_sprite.visible = true
		Item.ItemType.ARMOR:
			for sprite in armor_sprites:
				sprite.self_modulate = item.color
		Item.ItemType.GLOVES:
			for sprite in glove_sprites:
				sprite.self_modulate = item.color
		Item.ItemType.BOOTS:
			for sprite in boots_sprites:
				sprite.self_modulate = item.color
			stats.add_resistance(GameManager.Element.FIRE)
		Item.ItemType.INSTRUMENT:
			get_tree().get_first_node_in_group("instrument").is_equipped = true
		#Item.ItemType.RING:
			#pass	
	stats.defense_bonus += item.defense_effect
	
func unequip(item: Equipment):
	match item.item_type:
		#Item.ItemType.HAT:
			#hat_sprite.visible = false
		Item.ItemType.ARMOR:
			for sprite in armor_sprites:
				sprite.self_modulate = skin_tone
		Item.ItemType.GLOVES:
			for sprite in glove_sprites:
				sprite.self_modulate = skin_tone
		Item.ItemType.BOOTS:
			for sprite in boots_sprites:
				sprite.self_modulate = skin_tone
			stats.remove_resistance(GameManager.Element.FIRE)

		Item.ItemType.INSTRUMENT:
			get_tree().get_first_node_in_group("instrument").is_equipped = false
		#Item.ItemType.RING:
			#pass	
	stats.defense_bonus -= item.defense_effect

func flip_sprites(flip: bool, sprites) -> void:
	for sprite in sprites.get_children():
		if sprite is Sprite2D:
			sprite.scale.x = -1 if flip else 1
		elif sprite is Node2D:
			for child in sprite.get_children():
				if child is Sprite2D:
					child.scale.x = -1 if flip else 1
