extends Node

var player: Node2D = null
var camera: Camera2D = null
var current_area: Node2D = null
var previous_area: Node2D = null
var last_bounds_area: Node2D = null

const PADDING_X := 0
const PADDING_Y := 0

# Preload layer scenes
const BEACH_TILEMAP_LAYERS = preload("res://tilemap/layers/BeachTilemapLayers.tscn")
const CLIFF_TILEMAP_LAYERS = preload("res://tilemap/layers/CliffTilemapLayers.tscn")
const FARM_TILEMAP_LAYERS = preload("res://tilemap/layers/FarmTilemapLayers.tscn")
const FOREST_TILEMAP_1_LAYERS = preload("res://tilemap/layers/ForestTilemap1Layers.tscn")
const FOREST_TILEMAP_2_LAYERS = preload("res://tilemap/layers/ForestTilemap2Layers.tscn")
const FOREST_TILEMAP_3_LAYERS = preload("res://tilemap/layers/ForestTilemap3Layers.tscn")
const FOREST_TILEMAP_4_LAYERS = preload("res://tilemap/layers/ForestTilemap4Layers.tscn")
const FOREST_TILEMAP_5_LAYERS = preload("res://tilemap/layers/ForestTilemap5Layers.tscn")
const TOWN_TILEMAP_LAYERS = preload("res://tilemap/layers/TownTilemapLayers.tscn")
const TOWN_TILEMAP_2_LAYERS = preload("res://tilemap/layers/TownTilemap2Layers.tscn")

var AREA_LAYERS: Dictionary = {
	"BeachTilemap": BEACH_TILEMAP_LAYERS,
	"CliffTilemap": CLIFF_TILEMAP_LAYERS,
	"FarmTilemap": FARM_TILEMAP_LAYERS,
	"ForestTilemap1": FOREST_TILEMAP_1_LAYERS,
	"ForestTilemap2": FOREST_TILEMAP_2_LAYERS,
	"ForestTilemap3": FOREST_TILEMAP_3_LAYERS,
	"ForestTilemap4": FOREST_TILEMAP_4_LAYERS,
	"ForestTilemap5": FOREST_TILEMAP_5_LAYERS,
	"TownTilemap": TOWN_TILEMAP_LAYERS,
	"TownTilemap2": TOWN_TILEMAP_2_LAYERS,
}

var initialized := false

func initialize() -> void:
	if initialized:
		return
	initialized = true

	# Find player
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]

	# Find camera
	var cameras = get_tree().get_nodes_in_group("camera")
	if cameras.size() > 0:
		camera = cameras[0]
		if camera:
			camera.enabled = true

	# Hide all areas initially
	for area in get_tree().get_nodes_in_group("tilemap_area"):
		area.visible = false

	# Activate starting area
	if player:
		var start_area = get_area_under_player()
		if start_area:
			set_active_area(start_area)

func _process(delta: float) -> void:
	if not player or not camera:
		return

	# Smooth camera follow
	if camera.get_parent() != player:
		var target_pos = player.global_position
		camera.global_position = camera.global_position.lerp(target_pos, 5.0 * delta)

	# Check if player entered a new area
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

	for layer in get_tree().get_nodes_in_group("layers"):
		layer.queue_free()

	previous_area = current_area if current_area != null else area
	current_area = area

	var layers_node: Node = current_area.get_node_or_null("Layers")
	print("**************")
	print(current_area)
	
	if layers_node:
		print(AREA_LAYERS.get(current_area.name))
		print("**************")

		var layers_scene: PackedScene = AREA_LAYERS.get(current_area.name, null)
		
		if layers_scene:
			var instance = layers_scene.instantiate()
			layers_node.add_child(instance)

	update_camera_bounds(area)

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
