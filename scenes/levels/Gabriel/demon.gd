extends Area2D

const DEMON_PROJECTILE_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/demon_projectile.tscn")
const FLYING_TEXTURE: Texture2D = preload("res://assets/enemies/demon_flying.png")
const DAMAGE_TEXTURE: Texture2D = preload("res://assets/enemies/demon_damage.png")
const DEATH_TEXTURE: Texture2D = preload("res://assets/enemies/demon_death.png")
const PROJECTILE_TEXTURE: Texture2D = preload("res://assets/enemies/demon_projectile.png")

@export var health: int = 2
@export var fire_interval: float = 2.4
@export var projectile_speed: float = 260.0
@export var move_speed: float = 42.0
@export var hover_speed: float = 30.0
@export var follow_offset_x: float = 230.0
@export var follow_offset_y: float = -45.0
@export var spawn_ease_duration: float = 0.9

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var fire_timer: float = 1.0
var direction: float = -1.0
var is_dead: bool = false
var hover_phase: float = 0.0
var spawn_elapsed: float = 0.0
var spawn_start: Vector2 = Vector2.ZERO
var _game: Node = null


func _ready() -> void:
	spawn_start = global_position
	add_to_group("gabe_demons")
	_game = get_tree().get_first_node_in_group("gabe_game")
	_play_sheet_animation(sprite, FLYING_TEXTURE, 4, 76.0, true)


func _process(delta: float) -> void:
	if is_dead:
		return
	hover_phase += delta * 2.0
	spawn_elapsed += delta
	var spawn_weight: float = clampf(spawn_elapsed / spawn_ease_duration, 0.0, 1.0)
	var gabe: Node2D = get_parent().get_node_or_null("Gabe") as Node2D
	if gabe != null:
		var desired: Vector2 = gabe.global_position + Vector2(follow_offset_x, follow_offset_y + sin(hover_phase) * 14.0)
		if spawn_weight < 1.0:
			desired = spawn_start.lerp(desired, spawn_weight)
		var separation: Vector2 = Vector2.ZERO
		for other: Node in get_tree().get_nodes_in_group("gabe_demons"):
			if other == self or not other is Node2D:
				continue
			var away: Vector2 = global_position - (other as Node2D).global_position
			if away.length_squared() < 10000.0 and away.length_squared() > 0.01:
				separation += away.normalized() * (100.0 - away.length())
		desired += separation
		var delta_position: Vector2 = desired - global_position
		if delta_position.length() > 2.0:
			global_position += delta_position.normalized() * minf(move_speed * delta, delta_position.length())
	fire_timer -= delta
	if fire_timer <= 0.0 and spawn_weight >= 1.0:
		shoot_at_gabe()
		fire_timer = fire_interval


func take_projectile_hit() -> void:
	if is_dead:
		return
	health -= 1
	if health <= 0:
		die()
		return
	_play_sheet_animation(sprite, DAMAGE_TEXTURE, 4, 95.0, false)
	if not sprite.animation_finished.is_connected(_restore_flying_animation):
		sprite.animation_finished.connect(_restore_flying_animation, CONNECT_ONE_SHOT)


func _restore_flying_animation() -> void:
	if not is_dead:
		_play_sheet_animation(sprite, FLYING_TEXTURE, 4, 76.0, true)


func _play_sheet_animation(target: AnimatedSprite2D, texture: Texture2D, frame_count: int, fps: float, looping: bool) -> void:
	var frame_size: Vector2 = texture.get_size() / Vector2(frame_count, 1.0)
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation(&"sheet")
	frames.set_animation_speed(&"sheet", fps)
	frames.set_animation_loop_mode(&"sheet", SpriteFrames.LOOP_LINEAR if looping else SpriteFrames.LOOP_NONE)
	for index: int in frame_count:
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(frame_size.x * index, 0.0, frame_size.x, frame_size.y)
		frames.add_frame(&"sheet", atlas)
	target.sprite_frames = frames
	target.play(&"sheet")


func shoot_at_gabe() -> void:
	var shot: Area2D = DEMON_PROJECTILE_SCENE.instantiate() as Area2D
	shot.global_position = global_position + Vector2(-36.0, 0.0)
	shot.direction = -1.0
	shot.speed = projectile_speed
	get_parent().add_child(shot)


func die() -> void:
	is_dead = true
	set_process(false)
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	for child: Node in get_children():
		if child is CollisionShape2D:
			(child as CollisionShape2D).set_deferred("disabled", true)
	_play_sheet_animation(sprite, DEATH_TEXTURE, 7, 12.0, false)
	if _game != null and _game.has_method("award_demon_kill"):
		_game.award_demon_kill()
	if _game != null and _game.has_method("spawn_clock_pickup"):
		_game.spawn_clock_pickup(global_position)
	if _game != null and _game.has_method("spawn_attract_pickup"):
		_game.spawn_attract_pickup(global_position)
	await sprite.animation_finished
	queue_free()
