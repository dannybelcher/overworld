class_name Player
extends BaseEntity

@export var JUMP_SPEED: float = 100.0

@onready var instrument: Instrument = $Instrument
@onready var point_light_2d: PointLight2D = $PointLight2D
@onready var interact_raycast: RayCast2D = $InteractRaycast
@onready var use_item_raycast: RayCast2D = $UseItemRaycast
@onready var sprites: Node2D = $Sprites
@onready var equipped_item_sprite: Sprite2D = $Sprites/EquippedItem

@export var spawn_pos: Marker2D

@export var sleep_time: String = "3:00AM"
const FISHING_MINIGAME = preload("res://animals/fishing/fishing_minigame.tscn")
const FISHING_BOBBER = preload("res://animals/fishing/bobber.tscn")
const projectile_scene = preload("res://projectile/projectile.tscn")

var input_vector: Vector2 = Vector2.ZERO
var last_input_vector: Vector2 = Vector2.ZERO
var is_run_pressed: bool = false
var currently_equipped: Item = null
var raycast_length: int = 18
var holding_pickup: bool = false

var active_bobber: Node2D = null
var is_fishing: bool = false
var is_reeling: bool = false
var is_fishing_game_active: bool = false

var primary_attack_just_pressed: bool = false
var jump_just_pressed: bool = false
var can_interact := false

var is_swimming: bool = false
var projectile: Projectile = preload("uid://bp17ohfitw02e")
var current_ammo: Ammo = null
var current_slotted_item: Item = null

func entity_ready() -> void:
	GameManager.music_mode_changed.connect(on_music_mode_changed)
	on_music_mode_changed(GameManager.music_mode)
	
	var total_levels = 0
	for lvl in stats.levels.values():
		total_levels += lvl

	if total_levels == 0:
		stats.apply_racial_starting_levels()

	GameManager.apply_pending_player_stats()

	if instrument:
		stats.set_damage(1 + instrument.string_type)
		stats.set_resonance_build(1 + instrument.wood_type)
	
	stats.calculate_combat_stats()
func setup_stats():
	super.setup_stats()
	GameManager.apply_pending_player_stats()

func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	
	if event.is_action_pressed("toggle_light"):
		enemy_killed.emit("Goblin")
		QuestManager.register_enemy_kill("Goblin")
		Inventory.remove_item(preload("res://inventory/items/farming/forageable/herbs/basil.tres"), 1)
		stats.add_health(-20)
	if event.is_action_pressed("use_item"):
		use_item()
	if event.is_action_pressed("do_action"):
		do_action()
	
	if can_move and not GameManager.is_paused:
		if event.is_action_pressed("jump"):
			jump_just_pressed = true
		
		if event.is_action_pressed("run") or event.is_action_released("run"):
			is_run_pressed = Input.is_action_pressed("run")
		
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
	
	if input_vector.x < 0:
		flip_sprites(true, sprites)
	elif input_vector.x > 0:
		flip_sprites(false, sprites)
		
func handle_idle_move_state(delta: float) -> void:
	if input_vector != Vector2.ZERO:
		hitbox.knockback_direction = input_vector.normalized()
		last_input_vector = input_vector
		var direction_vector: Vector2 = Vector2(input_vector.x, -input_vector.y)
		update_blend_position(direction_vector)
		
	if jump_just_pressed:
		playback.travel("JumpState")
		return
	
	if is_run_pressed:
		velocity = input_vector * stats.speed * RUN_MULTIPLIER
	else:
		velocity = input_vector * stats.speed
	
	move_and_slide()
	for i in get_slide_collision_count():
			var collision = get_slide_collision(i)
			var collider = collision.get_collider()
			
			if collider is RigidBody2D:
				var push_dir = collision.get_normal() * -1
				collider.apply_central_impulse(push_dir * 50)
				
func handle_jump_state(delta: float) -> void:
	move_and_slide()

func handle_death() -> void:
	can_move = false
	can_interact = false
	sleep_no_bed()

func on_music_mode_changed(music_mode: int) -> void:
	match music_mode:
		GameManager.MusicMode.MAJOR:
			set_outline_color(GameManager.major_color)
		GameManager.MusicMode.MINOR:
			set_outline_color(GameManager.minor_color)

func update_blend_position(direction_vector: Vector2) -> void:
	# MOVE
	animation_tree.set("parameters/StateMachine/MoveState/Idle/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/MoveState/Walk/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/MoveState/Run/blend_position", direction_vector)
	
	# SWIM
	animation_tree.set("parameters/StateMachine/SwimState/Idle/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/SwimState/Walk/blend_position", direction_vector)
	
	# FISH
	animation_tree.set("parameters/StateMachine/FishState/IdleState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/FishState/CatchState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/FishState/CastState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/FishState/ReelState/blend_position", direction_vector)
	
	# TOOLS & WEAPONS
	animation_tree.set("parameters/StateMachine/AttackState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/AxeState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/PickaxeState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/ShovelState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/SickleState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/HoeState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/WaterState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/PlantState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/PickupState/blend_position", direction_vector)
	
	# WEAPONS
	animation_tree.set("parameters/StateMachine/Sword1State/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/Sword2State/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/Spear1State/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/Spear2State/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/BowState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/CrossbowState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/WandState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/HammerState/blend_position", direction_vector)
	
	# JUMP
	animation_tree.set("parameters/StateMachine/JumpState/blend_position", direction_vector)
	
	# DEATH & HIT
	animation_tree.set("parameters/StateMachine/DeathState/blend_position", direction_vector)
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
	
	if can_move:
		if currently_equipped:
			equipped_item_sprite.texture = currently_equipped.sprite_sheet
			equip_ammo()
			match currently_equipped.item_type:
				Item.ItemType.WATERING_CAN:
					playback.travel("WaterState")
					get_tree().get_first_node_in_group("farming_layer").water_seed()
					return
				Item.ItemType.HOE:
					playback.travel("HoeState")
					get_tree().get_first_node_in_group("farming_layer").place_farm_slot()
					return
				Item.ItemType.SEED:
					if get_tree().get_first_node_in_group("farming_layer").plant_specific_seed(currently_equipped as SeedItem):
						Inventory.use_stackable_item()
						playback.travel("PlantState")
						stats.build_resonance(1)
						return
				Item.ItemType.PICKAXE:
					playback.travel("PickaxeState")
					if use_item_raycast.is_colliding():
						var target = use_item_raycast.get_collider()
						if target and target.type == Item.ItemType.PICKAXE:
							target.deal_damage(Item.ItemType.PICKAXE, 1 + currently_equipped.tier, 0.35)
					return
				Item.ItemType.AXE:
					playback.travel("AxeState")
					if use_item_raycast.is_colliding():
						var target = use_item_raycast.get_collider()
						if target and target.type == Item.ItemType.AXE:
							target.deal_damage(Item.ItemType.AXE, 1 + currently_equipped.tier, 0.35)
					return
				Item.ItemType.WEAPON:
					stats.set_damage(currently_equipped.damage)
					stats.set_resonance_build(currently_equipped.resonance_build)
					stats.knockback = currently_equipped.knockback

					activate_weapon_hitbox(last_input_vector)
					
					if currently_equipped.name.to_lower().contains("bow") and current_ammo == null:
						return
					playback.travel(currently_equipped.name + "State")
				Item.ItemType.FISHING_ROD:
					if use_item_raycast.is_colliding():
						var target = use_item_raycast.get_collider()
						if target.is_in_group("fishable_water"):
							cast_fishing_line()
					return
				Item.ItemType.CONSUMABLE:
					if apply_consumable_effects(currently_equipped):
						Inventory.use_stackable_item()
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
				Item.ItemType.CARPET:
					if get_tree().get_first_node_in_group("carpet_layer").place_object(currently_equipped):
						Inventory.use_stackable_item()
				Item.ItemType.WALL_DECOR:
					if get_tree().get_first_node_in_group("wall_decor_layer").place_object(currently_equipped):
						Inventory.use_stackable_item()
				Item.ItemType.HOUSE_PLACEABLE:
					if get_tree().get_first_node_in_group("house_layer").place_object(currently_equipped):
						Inventory.use_stackable_item()
				Item.ItemType.PROCESSOR:
					if get_tree().get_first_node_in_group("house_layer").place_object(currently_equipped):
						Inventory.use_stackable_item()
				Item.ItemType.CONTAINER:
					if get_tree().get_first_node_in_group("house_layer").place_object(currently_equipped):
						Inventory.use_stackable_item()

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
	is_reeling = true

func _on_bobber_timeout():
	cleanup_bobber()
	playback.travel("MoveState")

func start_fishing_minigame(fish_data: Dictionary):
	is_reeling = true
	is_fishing_game_active = true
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
	is_reeling = false
	can_move = true
	if active_bobber:
		active_bobber.cleanup()
		active_bobber = null
		
func sleep_no_bed():
	var time_controller = get_tree().get_first_node_in_group("time")
	var fade_rect: FadeRect = get_tree().get_first_node_in_group("fade")

	if not time_controller or not fade_rect:
		return

	GameManager.is_paused = true

	await fade_rect.fade_in(2)
	stats.set_stamina(stats.max_stamina * .25)
	stats.set_health(stats.max_health)
	stats.set_resonance(stats.resonance)
	time_controller.time = time_controller.dawn_start
	time_controller.clock_time = time_controller.time * time_controller.cycle_length
	time_controller.update_clock_display(true)
	time_controller._advance_day()
	playback.travel("MoveState")
	collision_shape_2d.disabled = false
	GameManager.is_paused = false
	can_move = true
	can_interact = true
	global_position = spawn_pos.global_position
	fade_rect.fade_out(2)

func activate_weapon_hitbox(direction: Vector2, duration: float = 0.3) -> void:
	await get_tree().create_timer(.3).timeout

	if not collision_shape_2d:
		return
	
	collision_shape_2d.shape.size = currently_equipped.hitbox_size as Vector2i
	
	var angle = direction.angle()
	var hitbox_parent = collision_shape_2d.get_parent()
	if hitbox_parent:
		hitbox_parent.position = direction.normalized() * 8
		hitbox_parent.rotation = angle
	collision_shape_2d.disabled = false
	
	await get_tree().create_timer(.2).timeout
	collision_shape_2d.disabled = true
	if hitbox_parent:
		hitbox_parent.position = Vector2.ZERO
		hitbox_parent.rotation = 0.0

func fire_projectile() -> void:
	if not projectile or not projectile_scene or not current_ammo:
		return

	var proj_instance = projectile_scene.instantiate() as ProjectileObject
	var proj: Projectile = projectile.duplicate()
	proj.damage = current_ammo.damage
	proj.element = currently_equipped.element
	proj.icon = current_ammo.texture

	proj_instance.projectile = proj
	
	proj_instance.node_2d = self

	var direction := last_input_vector.normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
		
	var offset_distance := 8.0
	var spawn_offset = last_input_vector.normalized() * offset_distance

	proj_instance.global_position = global_position + spawn_offset
	proj_instance.velocity = last_input_vector.normalized() * projectile.speed
	proj_instance.rotation = direction.angle()
	get_tree().current_scene.add_child(proj_instance)
	proj_instance.lifetime = projectile.duration
	Inventory.hotbar.get_current().loaded_ammo_amount = Inventory.hotbar.get_current().loaded_ammo_amount - 1
	Inventory.hotbar.get_current().update()
	
func equip_ammo():
	if Inventory.hotbar.get_current().loaded_ammo_amount > 0 and Inventory.hotbar.get_current().loaded_ammo:
		current_ammo = Inventory.hotbar.get_current().loaded_ammo
		$Sprites/Ammo.texture = current_ammo.sprite_sheet
	else:
		$Sprites/Ammo.texture = null
		current_ammo = null

func get_slotted_item() -> Item:
	if Inventory.hotbar.get_current().slotted_item:
		return Inventory.hotbar.get_current().slotted_item
	else:
		return null

func apply_consumable_effects(item: Item) -> bool:
	if item == null:
		return false
		
	var types: Array = item.effect_types
	if types.is_empty():
		return false

	for i in types.size():
		var effect_type: Item.EffectType = types[i]

		var amount := 0.0
		if i < item.effect_amounts.size():
			amount = float(item.effect_amounts[i])

		var duration := 0.0
		if i < item.effect_durations.size():
			duration = float(item.effect_durations[i])

		return _apply_effect(effect_type, amount, duration)
	return false

func _apply_effect(effect_type: Item.EffectType, amount: float, duration: float) -> bool:
	if duration > 0:
		var icon: Texture2D = currently_equipped.icon_texture if currently_equipped else null
		return stats.add_effect(effect_type, amount, duration, icon)
	
	match effect_type:
		Item.EffectType.NONE:
			return false
			
		Item.EffectType.HEALTH:
			stats.add_health(int(amount))
		Item.EffectType.STAMINA:
			stats.add_stamina(amount)
		Item.EffectType.RESONANCE:
			stats.add_resonance(amount)
		Item.EffectType.RESONANCE_BUILD:
			stats.resonance_build += int(amount)
		Item.EffectType.MAX_HEALTH:
			stats.max_health += int(amount)
			stats.health = min(stats.health, stats.max_health)
		Item.EffectType.MAX_STAMINA:
			stats.max_stamina += int(amount)
			stats.stamina = min(stats.stamina, stats.max_stamina)
		Item.EffectType.MAX_RESONANCE:
			stats.max_resonance += int(amount)
			stats.resonance = min(stats.resonance, stats.max_resonance)
		Item.EffectType.MAX_SPEED:
			stats.speed += int(amount)
		Item.EffectType.ATTACK:
			stats.attack += int(amount)
		Item.EffectType.DEFENSE:
			stats.defense += int(amount)

		Item.EffectType.FIRE_DMG:
			stats.elemental_buff += int(amount) if stats.type == GameManager.Element.FIRE else 0
		Item.EffectType.ICE_DMG:
			stats.elemental_buff += int(amount) if stats.type == GameManager.Element.ICE else 0
		Item.EffectType.LIGHTNING_DMG:
			stats.elemental_buff += int(amount) if stats.type == GameManager.Element.LIGHTNING else 0
		Item.EffectType.NATURE_DMG:
			stats.elemental_buff += int(amount) if stats.type == GameManager.Element.NATURE else 0
		Item.EffectType.WATER_DMG:
			stats.elemental_buff += int(amount) if stats.type == GameManager.Element.WATER else 0
			
		Item.EffectType.FIRE_DEF:
			if not stats.resistances.has(GameManager.Element.FIRE):
				stats.add_resistance(GameManager.Element.FIRE)
		Item.EffectType.ICE_DEF:
			if not stats.resistances.has(GameManager.Element.ICE):
				stats.add_resistance(GameManager.Element.ICE)
		Item.EffectType.LIGHTNING_DEF:
			if not stats.resistances.has(GameManager.Element.LIGHTNING):
				stats.add_resistance(GameManager.Element.LIGHTNING)
		Item.EffectType.NATURE_DEF:
			if not stats.resistances.has(GameManager.Element.NATURE):
				stats.add_resistance(GameManager.Element.NATURE)
		Item.EffectType.WATER_DEF:
			if not stats.resistances.has(GameManager.Element.WATER):
				stats.add_resistance(GameManager.Element.WATER)

		Item.EffectType.MAGIC:
			stats.add_experience(Stats.Skill.MAGIC, amount)
		Item.EffectType.COMBAT:
			stats.add_experience(Stats.Skill.COMBAT, amount)
		Item.EffectType.FARMING:
			stats.add_experience(Stats.Skill.FARMING, amount)
		Item.EffectType.FISHING:
			stats.add_experience(Stats.Skill.FISHING, amount)
		Item.EffectType.MINING:
			stats.add_experience(Stats.Skill.MINING, amount)
		Item.EffectType.FORAGING:
			stats.add_experience(Stats.Skill.FORAGING, amount)
		Item.EffectType.WOODCUTTING:
			stats.add_experience(Stats.Skill.WOODCUTTING, amount)
		Item.EffectType.CRAFTING:
			stats.add_experience(Stats.Skill.CRAFTING, amount)
		Item.EffectType.RELATIONSHIP:
			pass
		_:
			push_warning("Unhandled Item.EffectType: %s" % [str(effect_type)])
			return false
			
	return true
