extends Node2D
class_name FarmingSlot

@export var seed_item: SeedItem
@export var item_pickup: PackedScene
@onready var seed_sprite: Sprite2D = $SeedSprite

var current_stage: int = -1
var watered: bool = false
var fertilized: PlacementLayerFarming.Fertilizer
var is_dead: bool = false
var max_stage: int = 0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var ground: AnimatedSprite2D = $Ground
@onready var area_2d: Area2D = $Area2D

func _ready():
	if not sprite:
		push_error("AnimatedSprite2D child not found!")
		return
	sprite.visible = false
	if seed_sprite:
		seed_sprite.visible = false
	ground.frame = 1
	GameManager.day_changed.connect(_on_day_changed)
	fertilized = PlacementLayerFarming.Fertilizer.NONE

func set_seed(new_seed_item: SeedItem) -> void:
	if not new_seed_item:
		return

	seed_item = new_seed_item.duplicate()
	if new_seed_item.resource_path != "":
		seed_item.set_meta("original_path", new_seed_item.resource_path)

	current_stage = -1
	is_dead = false
	if seed_item.seed_texture and seed_sprite:
		seed_sprite.texture = seed_item.seed_texture
		seed_sprite.visible = true
	if sprite:
		sprite.animation = seed_item.animation
		sprite.stop()
		max_stage = sprite.sprite_frames.get_frame_count(seed_item.animation)
		sprite.visible = false

func play_stage(stage: int):
	if not sprite or not sprite.sprite_frames:
		return
	sprite.frame = clamp(stage, 0, max_stage - 1)

func water():
	watered = true
	ground.frame = 2
	
	if fertilized > 0:
		ground.frame = 4
	else:
		ground.frame = 2

func fertilize(f: PlacementLayerFarming.Fertilizer) -> bool:	
	if (seed_item != null and current_stage >= max_stage - 1) or is_dead or f == 0:
		return false

	fertilized = f
	
	if watered:
		ground.frame = 4
	else:
		ground.frame = 3
		
	return true

func harvest():
	var stats = (get_tree().get_first_node_in_group("player") as Player).stats
	if seed_item != null:
		if is_dead: 
			clear_crop()
			return false

		if current_stage >= max_stage - 1:
			for i in seed_item.yield_amount:
				var quality  = get_weighted_quality(get_tree().get_first_node_in_group("player"))
				Inventory.add_item(seed_item.yield_item, 1, quality)
				stats.add_resonance((2 * (quality + 1)) + 2) #2,4,6,8,10
				stats.add_experience(Stats.Skill.FARMING, floor(16 * log(0.018 * seed_item.value + 1)))

			seed_item.harvest_times -= 1
			
			if seed_item.harvest_times <= 0:
				clear_crop()
				fertilize(0)
				return true
			else:
				current_stage -= 1
				play_stage(current_stage)
				return false
		else:
			return false
	return false

func get_weighted_quality(player) -> int:
	var touching_wisp: WispSummon = null
	for area in area_2d.get_overlapping_areas():
		if area.get_parent() is WispSummon:
			touching_wisp = area.get_parent()
			break
	
	var farming_level = clamp(player.stats.levels[Stats.Skill.FARMING], 0, 10)

	var bronze_chance = 0
	var silver_chance = 0
	var gold_chance = 0
	var platinum_chance = 0

	if fertilized == PlacementLayerFarming.Fertilizer.BASIC:
		bronze_chance = max(0, 82 - farming_level * 6)
		silver_chance = 13 + farming_level * 3
		gold_chance = 5 + farming_level * 2
		platinum_chance = 0
		
		var total = bronze_chance + silver_chance + gold_chance
		if total < 100:
			var deficit = 100 - total
			silver_chance += deficit
			
	elif fertilized == PlacementLayerFarming.Fertilizer.PREMIUM:
		platinum_chance = farming_level * 5
		bronze_chance = max(0, 77 - farming_level * 8)
		silver_chance = 16 + farming_level * 2
		gold_chance = 7 + farming_level * 1
		
		var total = bronze_chance + silver_chance + gold_chance + platinum_chance
		if total < 100:
			var deficit = 100 - total
			silver_chance += deficit
			
	else:
		bronze_chance = max(10, 90 - farming_level * 6)
		silver_chance = 8 + farming_level * 3
		gold_chance = 2 + farming_level * 2
		platinum_chance = 0
		
		var total = bronze_chance + silver_chance + gold_chance
		if total < 100:
			var deficit = 100 - total
			silver_chance += deficit

	if touching_wisp:
		var wisp_bonus = 0
		match touching_wisp.tier:
			WispSummon.Tier.ONE:
				wisp_bonus = 10
			WispSummon.Tier.TWO:
				wisp_bonus = 20
			WispSummon.Tier.THREE:
				wisp_bonus = 30
		
		var bronze_reduction = min(bronze_chance, wisp_bonus)
		bronze_chance -= bronze_reduction
		
		match touching_wisp.tier:
			WispSummon.Tier.ONE:
				silver_chance += bronze_reduction
				
			WispSummon.Tier.TWO:
				silver_chance += int(bronze_reduction * 0.60)
				gold_chance += int(bronze_reduction * 0.40)
				
			WispSummon.Tier.THREE:
				silver_chance += int(bronze_reduction * 0.40)
				gold_chance += int(bronze_reduction * 0.30)
				platinum_chance += int(bronze_reduction * 0.30)
		
		var total = bronze_chance + silver_chance + gold_chance + platinum_chance
		if total != 100:
			var adjustment = 100 - total
			
			if adjustment > 0:
				if bronze_chance > 0:
					bronze_chance += adjustment
				elif silver_chance > 0:
					silver_chance += adjustment
				elif gold_chance > 0:
					gold_chance += adjustment
				else:
					platinum_chance += adjustment
			else:
				var remaining = abs(adjustment)
				
				if bronze_chance > 0:
					var deduct = min(bronze_chance, remaining)
					bronze_chance -= deduct
					remaining -= deduct
				
				if remaining > 0 and silver_chance > 0:
					var deduct = min(silver_chance, remaining)
					silver_chance -= deduct
					remaining -= deduct
				
				if remaining > 0 and gold_chance > 0:
					var deduct = min(gold_chance, remaining)
					gold_chance -= deduct
					remaining -= deduct
				
				if remaining > 0 and platinum_chance > 0:
					platinum_chance -= remaining

	var chance = {
		GameManager.Quality.BRONZE: bronze_chance,
		GameManager.Quality.SILVER: silver_chance,
		GameManager.Quality.GOLD: gold_chance,
		GameManager.Quality.PLATINUM: platinum_chance
	}

	var total_weight = 0
	for w in chance.values():
		total_weight += w

	var random_pick = randi() % total_weight
	var cumulative = 0

	for quality in chance.keys():
		cumulative += chance[quality]
		if random_pick < cumulative:
			return quality

	return GameManager.Quality.BRONZE
	
func clear_crop():
	seed_item = null
	current_stage = -1
	is_dead = false
	if seed_sprite:
		seed_sprite.visible = false
	if sprite:
		sprite.visible = false

func die(reason: String = ""):
	is_dead = true
	if sprite.sprite_frames.has_animation("withered"):
		sprite.animation = "withered"
		sprite.play()

func _on_day_changed(new_day: int, new_day_of_week: int, new_week: int):
	if seed_item != null and seed_item.requires_watering and not watered:
		return

	if seed_item != null and GameManager.season not in seed_item.valid_seasons:
		die()
		return
		
	if seed_item != null and not is_dead and current_stage < max_stage - 1:
		current_stage += 1
		if current_stage == 0:
			seed_sprite.visible = false
			sprite.visible = true
		play_stage(current_stage)
		if current_stage == max_stage - 1:
			pass
			
	watered = false
	
	if fertilized > 0:
		ground.frame = 3
	else:
		ground.frame = 1

	if seed_item == null:
		queue_free()

	for area in area_2d.get_overlapping_areas():
		if area.get_parent() is Sprinkler:
			water()
			
func get_save_data() -> Dictionary:
	var save_data = {
		"position": {
			"x": position.x,
			"y": position.y
		},
		"current_stage": current_stage,
		"watered": watered,
		"is_dead": is_dead,
		"max_stage": max_stage
	}
	if seed_item != null:
		var original_path: String = seed_item.get_meta("original_path", seed_item.resource_path)
		save_data.seed_item = {
			"resource_path": original_path,
			"name": seed_item.name,
			"harvest_times": seed_item.harvest_times,
			"animation": seed_item.animation,
			"requires_watering": seed_item.requires_watering,
			"valid_seasons": seed_item.valid_seasons
		}
		if seed_item.has_method("get_yield_item"):
			save_data.seed_item.yield_item_path = seed_item.yield_item.resource_path if seed_item.yield_item else ""
		if seed_item.has_method("get_yield_amount"):
			save_data.seed_item.yield_amount = seed_item.yield_amount
		if seed_item.has_method("get_seed_texture"):
			save_data.seed_item.seed_texture_path = seed_item.seed_texture.resource_path if seed_item.seed_texture else ""
	else:
		save_data.seed_item = null
	return save_data

func load_save_data(data: Dictionary):
	current_stage = data.get("current_stage", -1)
	watered = data.get("watered", false)
	is_dead = data.get("is_dead", false)
	max_stage = data.get("max_stage", 0)
	if data.has("seed_item") and data.seed_item != null:
		var seed_data = data.seed_item
		if seed_data.has("resource_path") and seed_data.resource_path != "":
			seed_item = load(seed_data.resource_path)
			if seed_item:
				seed_item = seed_item.duplicate()
				seed_item.set_meta("original_path", seed_data.resource_path)
				seed_item.harvest_times = seed_data.get("harvest_times", seed_item.harvest_times)
				if seed_item.seed_texture and seed_sprite:
					seed_sprite.texture = seed_item.seed_texture
				if sprite and seed_item.animation:
					sprite.animation = seed_item.animation
					max_stage = sprite.sprite_frames.get_frame_count(seed_item.animation)
				if current_stage >= 0:
					if seed_sprite:
						seed_sprite.visible = false
					if sprite:
						sprite.visible = true
						play_stage(current_stage)
				else:
					if seed_sprite:
						seed_sprite.visible = true
					if sprite:
						sprite.visible = false
			else:
				push_error("Could not load seed item from path: " + seed_data.resource_path)
	if ground:
		ground.frame = 2 if watered else 1
	if is_dead and sprite and sprite.sprite_frames.has_animation("withered"):
		sprite.animation = "withered"
		sprite.play()

func interact():
	harvest()

func _on_mouse_entered():
	print(0)

func _on_mouse_exited():
	print(1)
	
func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.get_parent() is Sprinkler:
		water()
		
