#extends Node
#
#var player: Node2D = null
#var camera: Camera2D = null
#var current_area: Node2D = null
#var override_area: Node2D = null
#var previous_area: Node2D = null
#const PADDING_X := 16
#const PADDING_Y := 16
#func _ready() -> void:
	#var players = get_tree().get_nodes_in_group("player")
	#if players.size() > 0:
		#player = players[0]
#
	#var cameras = get_tree().get_nodes_in_group("camera")
	#if cameras.size() > 0:
		#camera = cameras[0]
		#if camera:
			#camera.enabled = true
#
#func _process(delta: float) -> void:
	#if not player or not camera:
		#return
#
	#if camera.get_parent() != player:
		#var target_pos = player.global_position
		#camera.global_position = camera.global_position.lerp(target_pos, 5.0 * delta)
#
	#var new_area = get_area_under_player()
	#if new_area and new_area != current_area:
		#set_active_area(new_area)
#
#func get_area_under_player() -> Node2D:
	#var pos = player.global_position
	#for area in get_tree().get_nodes_in_group("tilemap_area"):
		#if not area is Node2D:
			#continue
#
		#for child in area.get_children():
			#if child is TileMapLayer:
				#var local_pos = child.to_local(pos)
				#var cell = child.local_to_map(local_pos)
				#if child.get_cell_source_id(cell) != -1:
					#return area
	#return null
#
#func get_area_under_position(pos: Vector2) -> Node2D:
	#for area in get_tree().get_nodes_in_group("tilemap_area"):
		#if not area is Node2D:
			#continue
		#var world_rect := get_area_rect(area)
		#if world_rect.has_point(pos):
			#return area
	#return null
	#
#func get_area_rect(area: Node2D) -> Rect2:
	#var rect: Rect2 = Rect2() 
	#var first := true
	#for child in area.get_children():
		#if child is TileMapLayer:
			#var r = child.get_used_rect()
			#var cell_size = child.tile_set.tile_size
			#var local_rect = Rect2(r.position * cell_size, r.size * cell_size)
			#var world_rect = local_rect
			#world_rect.position += child.global_position
			#if first:
				#rect = world_rect
				#first = false
			#else:
				#rect = rect.merge(world_rect)
	#return rect
#
#func set_active_area(area: Node2D) -> void:
	#for node in get_tree().get_nodes_in_group("tilemap_area"):
		#node.visible = (node == area)
	#current_area = area
	#update_camera_bounds(area)
#
#func update_camera_bounds(area: Node2D) -> void:
	#if not camera:
		#return
#
	#var rect = get_area_rect(area)
	#var viewport_size = get_viewport().get_visible_rect().size
#
	#rect.position.x -= PADDING_X
	#rect.position.y -= PADDING_Y
	#rect.size.x += PADDING_X * 2
	#rect.size.y += PADDING_Y * 2
#
	#var left = rect.position.x
	#var top = rect.position.y
	#var right = rect.position.x + rect.size.x
	#var bottom = rect.position.y + rect.size.y
#
	#if rect.size.x < viewport_size.x:
		#left -= (viewport_size.x - rect.size.x) / 2
		#right = left + viewport_size.x
	#if rect.size.y < viewport_size.y:
		#top -= (viewport_size.y - rect.size.y) / 2
		#bottom = top + viewport_size.y
#
	#camera.limit_left = int(left)
	#camera.limit_top = int(top)
	#camera.limit_right = int(right)
	#camera.limit_bottom = int(bottom)
extends Node
var player: Node2D = null
var camera: Camera2D = null
var current_area: Node2D = null
var override_area: Node2D = null
var previous_area: Node2D = null
var last_bounds_area: Node2D = null
const PADDING_X := 16
const PADDING_Y := 16

var initialized := false

func initialize() -> void:
	if initialized:
		return
	initialized = true

	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]

	var cameras = get_tree().get_nodes_in_group("camera")
	if cameras.size() > 0:
		camera = cameras[0]
		if camera:
			camera.enabled = true

	for area in get_tree().get_nodes_in_group("tilemap_area"):
		area.visible = false

	if player:
		var start_area = get_area_under_player()
		if start_area:
			set_active_area(start_area)
		else:
			print("Warning: Player not over any area at start!")
			
func _process(delta: float) -> void:
	if not player or not camera:
		return
	if camera.get_parent() != player:
		var target_pos = player.global_position
		camera.global_position = camera.global_position.lerp(target_pos, 5.0 * delta)
	var new_area = get_area_under_player()
	if new_area and new_area != current_area:
		set_active_area(new_area)
	elif new_area and new_area != last_bounds_area:
		update_camera_bounds(new_area)

func get_area_under_player() -> Node2D:
	var pos = player.global_position
	for area in get_tree().get_nodes_in_group("tilemap_area"):
		if not area is Node2D:
			continue
		for child in area.get_children():
			if child is TileMapLayer:
				var local_pos = child.to_local(pos)
				var cell = child.local_to_map(local_pos)
				if child.get_cell_source_id(cell) != -1:
					return area
	return null

func get_area_under_position(pos: Vector2) -> Node2D:
	for area in get_tree().get_nodes_in_group("tilemap_area"):
		if not area is Node2D:
			continue
		var world_rect := get_area_rect(area)
		if world_rect.has_point(pos):
			return area
	return null
	
func get_area_rect(area: Node2D) -> Rect2:
	var rect: Rect2 = Rect2() 
	var first := true
	for child in area.get_children():
		if child is TileMapLayer:
			var r = child.get_used_rect()
			var cell_size = child.tile_set.tile_size
			var local_rect = Rect2(r.position * cell_size, r.size * cell_size)
			var world_rect = local_rect
			world_rect.position += child.global_position
			if first:
				rect = world_rect
				first = false
			else:
				rect = rect.merge(world_rect)
	return rect

func set_active_area(area: Node2D) -> void:
	for node in get_tree().get_nodes_in_group("tilemap_area"):
		node.visible = (node == area)
	current_area = area
	update_camera_bounds(area)

	#if current_area.has_node("YSort") and player:
		#var ysort = current_area.get_node("YSort")
#
		#if player.get_parent() != ysort:
			#var old_parent = player.get_parent()
			#if old_parent:
				#old_parent.remove_child(player)
#
			#ysort.call_deferred("add_child", player)
#
			#print("Moved player under:", ysort.get_parent().name)

func update_camera_bounds(area: Node2D) -> void:
	if not camera:
		return
	var rect = get_area_rect(area)
	var viewport_size = get_viewport().get_visible_rect().size
	rect.position.x -= PADDING_X
	rect.position.y -= PADDING_Y
	rect.size.x += PADDING_X * 2
	rect.size.y += PADDING_Y * 2
	var left = rect.position.x
	var top = rect.position.y
	var right = rect.position.x + rect.size.x
	var bottom = rect.position.y + rect.size.y
	if rect.size.x < viewport_size.x:
		left -= (viewport_size.x - rect.size.x) / 2
		right = left + viewport_size.x
	if rect.size.y < viewport_size.y:
		top -= (viewport_size.y - rect.size.y) / 2
		bottom = top + viewport_size.y
	camera.limit_left = int(left)
	camera.limit_top = int(top)
	camera.limit_right = int(right)
	camera.limit_bottom = int(bottom)
	last_bounds_area = area
