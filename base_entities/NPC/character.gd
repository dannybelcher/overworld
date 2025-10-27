class_name Character
extends BaseEntity

@export var max_range: float = 64
@export var min_range: float = 8
@export var is_follower: bool
@export var nav_target: Marker2D
@export var is_merchant: bool
@export var inventory: CharacterInventory
@export var services: Services
@export var open_time: String = "10:00 AM"
@export var close_time: String = "4:30 PM"
@onready var ray_cast_2d: RayCast2D = $RayCast2D
@onready var navigation_agent_2d: NavigationAgent2D = $NavigationAgent2D

var last_facing_direction: float = 1.0
var direction
var navigation_paused := false
var scheduled_direction: int = -1
var current_area: Node2D
var just_set_nav_target := false
var base_inventory: CharacterInventory
var current_area_name: String = "overworld"
var pending_destination = null

func _ready() -> void:
	super._ready()
	call_deferred("_setup_navigation")
	if inventory:
		base_inventory = inventory.duplicate()
	GameManager.day_changed.connect(_on_day_changed)

func _setup_navigation() -> void:
	if navigation_agent_2d.velocity_computed.is_connected(_on_navigation_agent_2d_velocity_computed):
		return
	navigation_agent_2d.velocity_computed.connect(_on_navigation_agent_2d_velocity_computed)
	navigation_agent_2d.max_speed = SPEED

func update_current_area() -> void:
	current_area = AreaManager.get_area_under_position(global_position)
		
	if current_area:
		current_area_name = current_area.name
		if current_area_name == "TownTilemap":
			current_area_name = "overworld"
	else:
		current_area_name = "overworld"

func _physics_process(delta: float) -> void:
	if GameManager.is_paused:
		velocity = Vector2.ZERO
		direction = null
		move_and_slide()
		return
		
	super._physics_process(delta)
	update_current_area()
	update_schedule()

	if is_follower:
		if nav_target:
			nav_target = null

	if nav_target:
		navigation_agent_2d.target_position = nav_target.global_position
	else:
		navigation_agent_2d.target_position = global_position

	if navigation_agent_2d.is_navigation_finished() or navigation_paused:
		velocity = Vector2.ZERO
		direction = null
		move_and_slide()

		if scheduled_direction != -1:
			face_direction(scheduled_direction)
			scheduled_direction = -1
		return

	var current_agent_position = global_position
	var next_path_position = navigation_agent_2d.get_next_path_position()
	direction = current_agent_position.direction_to(next_path_position)
	var new_velocity = direction * SPEED

	update_blend_position(Vector2(direction.x, direction.y))

	if abs(new_velocity.x) > 0.1:
		last_facing_direction = sign(new_velocity.x)

	sprite_2d.scale.x = last_facing_direction

	if navigation_agent_2d.avoidance_enabled:
		navigation_agent_2d.set_velocity(new_velocity)
	else:
		velocity = new_velocity
		move_and_slide()

# ⚡ New: helper so Door can teleport NPC with player
func warp_to_position(pos: Vector2) -> void:
	global_position = pos
	navigation_agent_2d.target_position = pos
	navigation_agent_2d.set_velocity(Vector2.ZERO)
	velocity = Vector2.ZERO

func handle_chase_state(delta: float) -> void:
	var player = get_player()
	if player:
		var direction_vector: Vector2 = global_position.direction_to(player.global_position)
		velocity = direction_vector * SPEED * RUN_MULTIPLIER
		update_blend_position(Vector2(direction_vector.x, -direction_vector.y))
	else:
		velocity = Vector2.ZERO

	hitbox.knockback_direction = velocity.normalized()
	move_and_slide()

func is_player_in_range() -> bool:
	var player = get_player()
	if not player or not is_follower:
		return false
	var distance_to_player = global_position.distance_to(player.global_position)
	return distance_to_player < max_range and distance_to_player > min_range

func can_see_player() -> bool:
	if not is_player_in_range():
		return false
	var player = get_player()
	if not player:
		return false
	ray_cast_2d.target_position = player.global_position - global_position
	return not ray_cast_2d.is_colliding()

func update_blend_position(direction_vector: Vector2) -> void:
	animation_tree.set("parameters/StateMachine/IdleState/blend_position", -direction_vector)
	animation_tree.set("parameters/StateMachine/ChaseState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/MoveState/blend_position", -direction_vector)
	animation_tree.set("parameters/StateMachine/HurtState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/JumpState/blend_position", direction_vector)
	animation_tree.set("parameters/StateMachine/DeathState/blend_position", direction_vector)

func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity
	move_and_slide()

func update_schedule() -> void:
	if pending_destination != null:
		var normalized_current_area = current_area_name
		var is_current_area_overworld_group = current_area and current_area.is_in_group("overworld")
		if is_current_area_overworld_group:
			normalized_current_area = "overworld"
		
		if pending_destination.has("step"):
			match pending_destination.step:
				"go_to_entry":
					if normalized_current_area == "overworld":
						var entry_marker_name = pending_destination.target_area + "_marker_entry"
						var markers = get_tree().get_nodes_in_group("schedule_marker")
						for marker in markers:
							if marker.name == entry_marker_name:
								nav_target = marker
								pending_destination = {
									"marker": pending_destination.final_marker,
									"entry": pending_destination.entry
								}
								return
		else:
			var target_area = pending_destination.entry.area
			if normalized_current_area == target_area:
				var markers = get_tree().get_nodes_in_group("schedule_marker")
				for marker in markers:
					if marker.name == pending_destination.marker:
						nav_target = marker
						if pending_destination.entry.has("direction"):
							scheduled_direction = pending_destination.entry.direction
						pending_destination = null
						return
			else:
				return
	
	if not navigation_agent_2d.is_navigation_finished():
		return
		
	var season_key = GameManager.Season.keys()[GameManager.season].to_lower()
	var weekday_key = GameManager.DayOfWeek.keys()[GameManager.day_of_week].to_lower()
	var current_time = GameManager.time
	var current_day = GameManager.day
	var weather_key = GameManager.Weather.keys()[GameManager.weather].to_lower()

	var npc_schedule = NPCManager.npcs[stats.name.to_lower()].schedule
	var schedule = []

	var schedule_keys = [
		weather_key,
		season_key + "_" + str(current_day),
		season_key + "_" + weekday_key.substr(0, 3).capitalize(),
		str(current_day),
		weekday_key.substr(0, 3).capitalize(),
		season_key
	]

	for key in schedule_keys:
		if key != "" and npc_schedule.has(key):
			schedule = npc_schedule[key]
			break

	if schedule.size() <= 0:
		return
	for entry in schedule:
		if entry.time == current_time:
			var markers = get_tree().get_nodes_in_group("schedule_marker")
			var target_marker_name = stats.name.to_lower() + "_" + entry.marker
			var target_area = entry.area
			
			var normalized_current_area = current_area_name
			var is_current_area_overworld_group = current_area and current_area.is_in_group("overworld")
			if is_current_area_overworld_group:
				normalized_current_area = "overworld"

			if normalized_current_area == target_area:
				for marker in markers:
					if marker.name == target_marker_name:
						nav_target = marker
						if entry.has("direction"):
							scheduled_direction = entry.direction
						pending_destination = null
						return
				return

			if target_area == "overworld" and not is_current_area_overworld_group:
				var exit_marker_name = current_area_name + "_marker_exit"
				for marker in markers:
					if marker.name == exit_marker_name:
						nav_target = marker
						pending_destination = {"marker": target_marker_name, "entry": entry}
						return

			elif normalized_current_area == "overworld" and target_area != "overworld":
				var entry_marker_name = target_area + "_marker_entry"
				for marker in markers:
					if marker.name == entry_marker_name:
						nav_target = marker
						pending_destination = {"marker": target_marker_name, "entry": entry}
						return

			elif not is_current_area_overworld_group and target_area != "overworld" and normalized_current_area != target_area:
				var exit_marker_name = current_area_name + "_marker_exit"
				for marker in markers:
					if marker.name == exit_marker_name:
						nav_target = marker
						pending_destination = {
							"step": "go_to_entry",
							"target_area": target_area,
							"final_marker": target_marker_name,
							"entry": entry
						}
						return
			return
			
func face_direction(direction: int) -> void:
	var dir_vector := Vector2.ZERO
	match direction:
		0: dir_vector = Vector2(0, -1)
		1: dir_vector = Vector2(1, 0)
		2: dir_vector = Vector2(0, 1)
		3: dir_vector = Vector2(-1, 0)

	update_blend_position(dir_vector)

	if dir_vector.x < 0:
		sprite_2d.scale.x = -1
	elif dir_vector.x > 0:
		sprite_2d.scale.x = 1
		
func face_player(player: Player) -> void:
	var dir: Vector2 = global_position.direction_to(player.global_position)
	update_blend_position(Vector2(dir.x, dir.y))

	if abs(dir.x) > abs(dir.y):
		sprite_2d.scale.x = -1 if dir.x < 0 else 1

func _on_day_changed(new_day: int, new_day_of_week: int, new_week: int):
	inventory = base_inventory.duplicate()

func interact():
	face_player(get_tree().get_first_node_in_group("player"))
	if is_merchant and GameManager.parse_time_string(GameManager.time) >= GameManager.parse_time_string(open_time) and GameManager.parse_time_string(GameManager.time) <= GameManager.parse_time_string(close_time):
		ShopSystem.open_shop(self)
		ShopSystem.mode = ShopSystem.MODE.ON
		return
	else:
		RelationshipManager.start_dialogue(stats.name)
		return

func use() -> bool:
	var player = get_tree().get_first_node_in_group("player")
	face_player(player)
	if player.currently_equipped:
		if RelationshipManager.give_gift(player.currently_equipped, stats.name) and player.currently_equipped.giftable:
			Inventory.use_stackable_item()
		return true
	return false
