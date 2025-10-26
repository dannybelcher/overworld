class_name Player
extends BaseEntity

# --- Player-specific Exports ---
@export var JUMP_SPEED: float = 100.0

@onready var instrument: Instrument = $Instrument
@onready var point_light_2d: PointLight2D = $PointLight2D
@onready var interact_raycast: RayCast2D = $InteractRaycast
@onready var use_item_raycast: RayCast2D = $UseItemRaycast
@onready var axe_sprite: Sprite2D = $AxeSprite
@onready var pickaxe_sprite: Sprite2D = $PickaxeSprite
@onready var attack_sprite: Sprite2D = $AttackSprite

@export var glove_sprites: Array[Sprite2D]
@export var armor_sprites: Array[Sprite2D]
@onready var move_idle: Node2D = $EquipmentSprites/MoveIdle
@onready var walk: Node2D = $EquipmentSprites/Walk

const FISHING_MINIGAME = preload("res://animals/fishing/fishing_minigame.tscn")
const FISHING_BOBBER = preload("res://animals/fishing/bobber.tscn")

# --- Player Variables ---
var input_vector: Vector2 = Vector2.ZERO
var last_input_vector: Vector2 = Vector2.ZERO
var is_run_pressed: bool = false
var currently_equipped: Item = null
var raycast_length: int = 16
var holding_pickup: bool = false

# --- Fishing State ---
var active_bobber: Node2D = null
var is_fishing: bool = false

# --- Input State Variables ---
var primary_attack_just_pressed: bool = false
var jump_just_pressed: bool = false
var can_interact := false

func entity_ready() -> void:
	GameManager.music_mode_changed.connect(on_music_mode_changed)
	on_music_mode_changed(GameManager.music_mode)
	
	if instrument:
		stats.set_damage(1 + instrument.string_type)
		stats.set_resonance_build(1 + instrument.wood_type)
		if instrument.element_modifier:
			stats.set_type(instrument.element_modifier.element)
			stats.set_elemental_buff((1 + instrument.element_modifier.tier))
	if hitbox:
		hitbox.hit_something.connect(on_hit_something)

	#hat_sprite.visible = false
	#armor_sprite.visible = false
	#gloves_sprite.visible = false
	#boots_sprite.visible = false
	
func _unhandled_input(event: InputEvent) -> void:
	
	if GameManager.is_paused:
		return
	super._unhandled_input(event)
	
	if event.is_action_pressed("toggle_light"):
		point_light_2d.visible = !point_light_2d.visible
	if event.is_action_pressed("use_item"):
		use_item()
	if event.is_action_pressed("do_action"):
		do_action()
		
	if can_move:
		if event.is_action_pressed("jump"):
			jump_just_pressed = true
		
		if event.is_action_pressed("run") or event.is_action_released("run"):
			is_run_pressed = Input.is_action_pressed("run")
		
		# Handle directional input
		if event.is_action_pressed("left") or event.is_action_released("left") or \
			event.is_action_pressed("right") or event.is_action_released("right") or \
			event.is_action_pressed("up") or event.is_action_released("up") or \
			event.is_action_pressed("down") or event.is_action_released("down"):
			input_vector = Input.get_vector("left", "right", "up", "down")
	else:
		input_vector = Vector2.ZERO
		velocity = Vector2.ZERO
		
func _physics_process(delta: float) -> void:
	if GameManager.is_paused:
		input_vector = Vector2.ZERO
		velocity = Vector2.ZERO
		return
		
	super._physics_process(delta)

	jump_just_pressed = false
	can_interact = interact_raycast.is_colliding()
	
	if input_vector != Vector2.ZERO:
		var dir = input_vector.normalized()
		interact_raycast.target_position = dir * raycast_length
		use_item_raycast.target_position = dir * raycast_length
		
func handle_idle_move_state(delta: float) -> void:
	if input_vector != Vector2.ZERO:
		hitbox.knockback_direction = input_vector.normalized()
		last_input_vector = input_vector
		#sprite_2d.flip_h = velocity.x < 0
		axe_sprite.flip_h = velocity.x < 0
		pickaxe_sprite.flip_h = velocity.x < 0
		attack_sprite.flip_h = velocity.x < 0
		var direction_vector: Vector2 = Vector2(input_vector.x, -input_vector.y)
		update_blend_position(direction_vector)
		move_idle.visible = false
		walk.visible = true
	else: 
		move_idle.visible = true
		walk.visible = false
		
	if jump_just_pressed:
		playback.travel("JumpState")
		return
	
	if is_run_pressed:
		velocity = input_vector * SPEED * RUN_MULTIPLIER
	else:
		velocity = input_vector * SPEED
	
	move_and_slide()
	for i in get_slide_collision_count():
			var collision = get_slide_collision(i)
			var collider = collision.get_collider()
			
			if collider is RigidBody2D:
				var push_dir = collision.get_normal() * -1
				collider.apply_central_impulse(push_dir * 50)
				
func handle_jump_state(delta: float) -> void:
	move_and_slide()

# --- Player-specific Death Behavior ---
func handle_death() -> void:
	remove_from_group("player")

# --- Combat Response ---
func on_hit_something() -> void:
	if GameManager.music_mode == GameManager.MusicMode.MAJOR:
		stats.add_resonance(stats.resonance_build * 2)
	else:
		stats.add_resonance(stats.resonance_build)

# --- Music Mode Response ---
func on_music_mode_changed(music_mode: int) -> void:
	match music_mode:
		GameManager.MusicMode.MAJOR:
			set_outline_color(GameManager.major_color)
		GameManager.MusicMode.MINOR:
			set_outline_color(GameManager.minor_color)

# --- Animation Helpers ---
func update_blend_position(direction_vector: Vector2) -> void:
	# MOVE
	animation_tree.set("parameters/StateMachine/MoveState/Idle/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/MoveState/Walk/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/MoveState/Run/blend_position", direction_vector)
	
	# ATTACK
	animation_tree.set("parameters/StateMachine/AttackState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/AxeState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/PickaxeState/blend_position", direction_vector)
	
	# JUMP
	animation_tree.set("parameters/StateMachine/JumpState/blend_position", direction_vector)
	
	# DEATH
	animation_tree.set("parameters/StateMachine/DeathState/blend_position", direction_vector)
	
	# HIT
	animation_tree.set("parameters/StateMachine/HitState/blend_position", direction_vector)

func use_item():
	if is_fishing and active_bobber:
		var caught_fish = active_bobber.attempt_catch()
		if not caught_fish.is_empty():
			start_fishing_minigame(caught_fish)
			cleanup_bobber()
		else:
			cleanup_bobber()
		return
			
	# TOOLS SUPERCEDE ALL
	if currently_equipped:
		match currently_equipped.item_type:
			Item.ItemType.WATERING_CAN:
				get_tree().get_first_node_in_group("farming_layer").water_seed()
				return
			Item.ItemType.HOE:
				if get_tree().get_first_node_in_group("farming_layer").place_farm_slot():
					return
			Item.ItemType.SEED:
				if get_tree().get_first_node_in_group("farming_layer").plant_specific_seed(currently_equipped as SeedItem):
					Inventory.use_stackable_item()
					return
			Item.ItemType.PICKAXE:
				playback.travel("PickaxeState")
				if use_item_raycast.is_colliding():
					var target = use_item_raycast.get_collider()
					if target.type == Item.ItemType.PICKAXE:
						target.deal_damage(Item.ItemType.PICKAXE, 1, 0.35)
				return
			Item.ItemType.AXE:
				playback.travel("AxeState")
				if use_item_raycast.is_colliding():
					var target = use_item_raycast.get_collider()
					if target.type == Item.ItemType.AXE:
						target.deal_damage(Item.ItemType.AXE, 1, 0.35)
				return
			Item.ItemType.WEAPON:
				stats.set_damage(currently_equipped.damage)
				stats.set_resonance_build(currently_equipped.resonance_build)
				stats.knockback = currently_equipped.knockback
				attack_sprite.texture = currently_equipped.sprite_sheet
				
				if currently_equipped.element_modifier:
					stats.set_type(currently_equipped.element_modifier.element)
					stats.set_elemental_buff((1 + currently_equipped.element_modifier.tier))
				playback.travel("AttackState")
			Item.ItemType.FISHING_ROD:
				if use_item_raycast.is_colliding():
					var target = use_item_raycast.get_collider()
					if target.is_in_group("fishable_water"):
						cast_fishing_line()
				return
			
	if interact_raycast.is_colliding() and not holding_pickup:
		var target = interact_raycast.get_collider()
		if can_interact:
			input_vector = Vector2.ZERO
			velocity = Vector2.ZERO
			if target.has_method("use"):
				if target.use():
					return 
				
	if currently_equipped:
		match currently_equipped.item_type:
			Item.ItemType.FARM_PLACEABLE:
				if get_tree().get_first_node_in_group("farming_layer").place_object(currently_equipped):
					Inventory.use_stackable_item()
			Item.ItemType.HOUSE_PLACEABLE:
				if get_tree().get_first_node_in_group("house_layer"):
					get_tree().get_first_node_in_group("house_layer").start_selection(currently_equipped, true)
					holding_pickup = true
			Item.ItemType.PROCESSOR:
				if get_tree().get_first_node_in_group("house_layer"):
					get_tree().get_first_node_in_group("house_layer").start_selection(currently_equipped, true)
					holding_pickup = true
			Item.ItemType.CONTAINER:
				if get_tree().get_first_node_in_group("house_layer"):
					get_tree().get_first_node_in_group("house_layer").start_selection(currently_equipped, true)
					holding_pickup = true
			_:
				get_tree().get_first_node_in_group("farming_layer").harvest_seed()
	else:
		get_tree().get_first_node_in_group("farming_layer").harvest_seed()

func do_action():
	if can_interact:
		input_vector = Vector2.ZERO
		velocity = Vector2.ZERO

		if interact_raycast.is_colliding():
			var target = interact_raycast.get_collider()
			if target.has_method("interact"):
				target.interact()
			
	if currently_equipped:	
		match currently_equipped.item_type:
			#Item.ItemType.HOUSE_PLACEABLE:
				#get_tree().get_first_node_in_group("house_layer").rotate_placement(true)
			_:
				pass

func cast_fishing_line():
	if is_fishing:
		return
	
	is_fishing = true
	can_move = false

	var bobber_offset = use_item_raycast.target_position
	var bobber_position = global_position + bobber_offset
	
	var water_type = 0
	if use_item_raycast.is_colliding():
		var target = use_item_raycast.get_collider()
		if target is Water:
			water_type = target.water_type
	
	active_bobber = FISHING_BOBBER.instantiate()
	active_bobber.global_position = bobber_position
	active_bobber.water_type = water_type
	get_parent().add_child(active_bobber)
	
	active_bobber.bite_occurred.connect(_on_fish_bite)
	active_bobber.bobber_timeout.connect(_on_bobber_timeout)

func _on_fish_bite(fish_data: Dictionary):
	print("Fish is biting! Press use_item to catch!")
	print("It's a ", fish_data.get("name", "Unknown"), "!")

func _on_bobber_timeout():
	cleanup_bobber()

func start_fishing_minigame(fish_data: Dictionary):
	var fishing_node = FISHING_MINIGAME.instantiate()
	
	var behavior_map = {
		"MIXED": 0,
		"SMOOTH": 1,
		"LEFTY": 2,
		"RIGHTY": 3,
		"DART": 4
	}
	
	var behavior = behavior_map.get(fish_data.get("behavior", "MIXED"), 0)
	var difficulty = fish_data.get("difficulty", 1)
	
	fishing_node.set_fish_behavior(behavior, difficulty)
	
	var ui_layer = get_tree().get_first_node_in_group("ui")
	if ui_layer:
		ui_layer.add_child(fishing_node)

func cleanup_bobber():
	is_fishing = false
	can_move = true
	if active_bobber:
		active_bobber.cleanup()
		active_bobber = null


func equip(item: Item):
	print("equipped: " + item.name)
	match item.item_type:
		#Item.ItemType.HAT:
			#hat_sprite.visible = true
		#Item.ItemType.ARMOR:
			#armor_sprite.visible = true
		Item.ItemType.GLOVES:
			for sprite in glove_sprites:
				sprite.self_modulate = Color.AQUA
		#Item.ItemType.BOOTS:
			#boots_sprite.visible = true
		#Item.ItemType.RING:
			#pass	
func unequip(item: Item):
	print("unequipped: " + item.name)
	match item.item_type:
		#Item.ItemType.HAT:
			#hat_sprite.visible = false
		#Item.ItemType.ARMOR:
			#armor_sprite.visible = false
		Item.ItemType.GLOVES:
			for sprite in glove_sprites:
				sprite.self_modulate = Color.TRANSPARENT
			#boots_sprite.visible = false
		#Item.ItemType.RING:
			#pass	
