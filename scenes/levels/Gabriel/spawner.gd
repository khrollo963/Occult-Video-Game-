extends Node

const DEMON_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/demon.tscn")
const HEART_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/heart_pickup.tscn")
@onready var collectible_scene: PackedScene = preload("res://scenes/levels/Gabriel/apple.tscn")

@export var spawn_x := 1240.0
@export var spawn_interval: float = 4.0
@export var minimum_spawn_interval: float = 1.25
@export var demon_interval_jitter: float = 0.35
@export var score_spawn_step: int = 200
@export var points_per_spawn_tier: int = 500

const WAVE_COUNT := 20
const MAX_DEMONS_ALIVE := 4
const WAVE_SCORE_STEP := 0.018
const WAVE_SCORE_CAP := 0.36

var collectible_timer := 0.0
var heart_timer: float = 0.8
var heart_system_enabled: bool = true
var hearts_spawned: int = 0
var hazard_timer := 0.0
var spawn_rate := 1.0
var current_wave := 1
var wave_score := 0
var wave_threshold := 80
var demon_spawn_timer: float = 4.0
var demon_spawn_index: int = 0
var last_spawned_score_tier: int = 0


func _ready() -> void:
	get_node("/root/EventBus").collectible_picked.connect(_on_collectible_picked)
	if OS.has_feature("web"):
		var pickup_light: PointLight2D = get_node_or_null("../HeartPickupLight") as PointLight2D
		if pickup_light != null:
			pickup_light.visible = false


func _process(delta: float) -> void:
	update_demon_spawns(delta)
	handle_heart_spawn(delta)


func _on_collectible_picked(value: int) -> void:
	wave_score += value
	if wave_score >= wave_threshold and current_wave < WAVE_COUNT:
		current_wave += 1
		wave_score = 0
		wave_threshold += 40
		get_node("/root/ScoreManager").set_gabe_wave(current_wave)
		get_node("/root/GameManager").set_stat("Wave", current_wave)


func get_wave() -> int:
	return current_wave


func score_multiplier() -> float:
	return 1.0 + minf(WAVE_SCORE_CAP, WAVE_SCORE_STEP * float(current_wave))


func apply_spawn_rate(rate: float) -> void:
	spawn_rate = maxf(rate, 0.1)


func wave_hazard_bias() -> float:
	var wave_progress: float = float(clampi(current_wave, 1, WAVE_COUNT) - 1) / float(WAVE_COUNT - 1)
	return clampf(0.42 + wave_progress * 0.48, 0.42, 0.9)


func handle_collectibles(delta: float) -> void:
	collectible_timer -= delta * spawn_rate
	if collectible_timer <= 0.0:
		spawn_collectible()
		collectible_timer = maxf(0.55 / spawn_rate, 0.25)


func handle_heart_spawn(delta: float) -> void:
	if not heart_system_enabled:
		return
	heart_timer -= delta * spawn_rate
	if heart_timer <= 0.0:
		spawn_heart()
		heart_timer = randf_range(2.5, 4.0) / spawn_rate


func spawn_heart() -> void:
	var heart: Area2D = HEART_SCENE.instantiate() as Area2D
	heart.global_position = Vector2(spawn_x, randf_range(100.0, 620.0))
	get_parent().add_child(heart)
	hearts_spawned += 1


func heart_spawn_chance() -> float:
	return 0.58


func handle_hazards(delta: float) -> void:
	hazard_timer -= delta * spawn_rate
	if hazard_timer <= 0.0:
		if randf() < wave_hazard_bias():
			spawn_hazard()
		hazard_timer = randf_range(2.0, maxf(3.5, 5.0 - current_wave * 0.25)) / spawn_rate


func spawn_collectible() -> void:
	var collectible: Area2D = collectible_scene.instantiate() as Area2D
	collectible.global_position = Vector2(spawn_x, randf_range(100.0, 620.0))
	get_parent().add_child(collectible)
	collectible.setup(roll_apple_type())


func roll_apple_type() -> String:
	var roll: float = randf()
	if roll < 0.65:
		return "green"
	if roll < 0.92:
		return "red"
	return "yellow"


func update_demon_spawns(delta: float) -> void:
	var living_demons: int = get_tree().get_nodes_in_group("gabe_demons").size()
	var available_count: int = MAX_DEMONS_ALIVE - living_demons
	if available_count <= 0:
		return
	demon_spawn_timer -= delta
	if demon_spawn_timer <= 0.0:
		spawn_demon_batch(available_count)
		var score: int = int(get_node("/root/GameManager").get_score())
		demon_spawn_timer = next_demon_spawn_delay_for_score(score) / spawn_rate


func next_demon_spawn_delay() -> float:
	var score: int = 0
	if is_inside_tree():
		score = int(get_node("/root/GameManager").get_score())
	return next_demon_spawn_delay_for_score(score)


func next_demon_spawn_delay_for_score(score: int) -> float:
	var score_steps: int = floori(float(maxi(score, 0)) / float(score_spawn_step))
	var interval: float = maxf(minimum_spawn_interval, spawn_interval - float(score_steps) * 0.25)
	return maxf(minimum_spawn_interval, interval + randf_range(-demon_interval_jitter, demon_interval_jitter))


func spawn_batch_for_score(score: int, living_count: int, available_count: int) -> int:
	if available_count <= 0:
		return 0
	var capacity: int = mini(available_count, maxi(0, MAX_DEMONS_ALIVE - living_count))
	var one_at_a_time_until_score: bool = score < points_per_spawn_tier
	var desired_count: int = 1 if one_at_a_time_until_score else mini(2, 1 + floori(float(score - points_per_spawn_tier) / float(points_per_spawn_tier)))
	return mini(capacity, desired_count)


func demon_batch_size_for_score(score: int) -> int:
	if score < points_per_spawn_tier:
		return 1
	var tier: int = floori(float(score - points_per_spawn_tier) / float(points_per_spawn_tier))
	return clampi(1 + tier, 1, 2)


func reset_demon_spawn_timer() -> void:
	var score: int = int(get_node("/root/GameManager").get_score())
	demon_spawn_timer = next_demon_spawn_delay_for_score(score) / spawn_rate


func spawn_demon_batch(available_count: int = MAX_DEMONS_ALIVE) -> void:
	var score: int = int(get_node("/root/GameManager").get_score())
	var living_count: int = get_tree().get_nodes_in_group("gabe_demons").size()
	var batch_count: int = spawn_batch_for_score(score, living_count, available_count)
	if batch_count <= 0:
		return
	var score_tier: int = demon_batch_size_for_score(score)
	last_spawned_score_tier = maxi(last_spawned_score_tier, score_tier)
	for batch_index: int in range(batch_count):
		var slot_index: int = demon_spawn_index % MAX_DEMONS_ALIVE
		var vertical_slot: float = 90.0 + float(slot_index) * 145.0
		var horizontal_slot: float = spawn_x + float(batch_index) * 54.0
		spawn_hazard(vertical_slot, horizontal_slot)
		demon_spawn_index += 1


func spawn_hazard(y_position: float = -1.0, x_position: float = -1.0) -> void:
	var demon: Area2D = DEMON_SCENE.instantiate() as Area2D
	var spawn_y: float = y_position if y_position >= 0.0 else randf_range(100.0, 620.0)
	var spawn_position_x: float = x_position if x_position >= 0.0 else spawn_x
	demon.global_position = Vector2(spawn_position_x, spawn_y)
	get_parent().add_child(demon)


func ensure_demon_population() -> void:
	return
