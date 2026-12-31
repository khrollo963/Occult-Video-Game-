extends CharacterBody2D

const HitFlashEffect := preload("res://scripts/hit_flash.gd")
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/gabe_projectile.tscn")
const PRELOAD_GABE_FRAMES: SpriteFrames = preload("res://assets/characters/frames/gabe_eagle.tres")
const SPRITE_SCALE: Vector2 = Vector2(2.2, 2.2)

@export var move_speed := 180.0
@export var gravity := 900.0
@export var flap_force := 350.0
@export var flap_cooldown := 0.12
@export var projectile_speed := 560.0
@export var projectile_cooldown := 0.32
@export var max_health := 3

@onready var _game_manager: Node = get_node("/root/GameManager")
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var health := max_health
var score := 0
var collectibles := 0

var is_dead := false
var invincible: bool = false
var phoenix_form: bool = false
var projectile_timer: float = 0.0
var is_flashing := false

var flap_timer := 0.0
var lunge_timer := 0.0
var facing_direction: float = 1.0
var attract_remaining: float = 0.0

var gameover_scene := preload("res://scenes/UI/gameover.tscn")
var gameover_instance: CanvasLayer = null


func _ready() -> void:
	health = max_health
	anim.scale = SPRITE_SCALE
	anim.play(&"idle")
	_emit_hud()
	_game_manager.begin_run("gabe")


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not phoenix_form and anim.sprite_frames != PRELOAD_GABE_FRAMES:
		anim.sprite_frames = PRELOAD_GABE_FRAMES
		anim.scale = SPRITE_SCALE
		anim.play(&"idle")

	projectile_timer = maxf(0.0, projectile_timer - delta)
	handle_input(delta)
	handle_gravity(delta)
	move_and_slide()
	update_animation()


func handle_input(delta: float) -> void:
	var movement_axis: float = Input.get_axis("move_left", "move_right")
	if not is_zero_approx(movement_axis):
		facing_direction = signf(movement_axis)
		anim.flip_h = facing_direction < 0.0
	velocity.x = movement_axis * move_speed

	flap_timer -= delta
	if Input.is_action_just_pressed("jump") and flap_timer <= 0.0:
		velocity.y = -flap_force
		flap_timer = flap_cooldown
		get_node("/root/AudioManager").play_sfx("jump")

	var attack_pressed: bool = Input.is_action_just_pressed("attack") or _mobile_attack_just_pressed()
	if (phoenix_form or attack_pressed) and projectile_timer <= 0.0:
		shoot_projectile()


func _mobile_attack_just_pressed() -> bool:
	var controls: Node = get_tree().get_first_node_in_group("mobile_game_controls")
	return controls != null and controls.has_method("is_action_just_pressed") and controls.is_action_just_pressed("attack")


func shoot_projectile() -> void:
	var projectile: Area2D = PROJECTILE_SCENE.instantiate() as Area2D
	projectile.global_position = global_position + Vector2(45.0 * facing_direction, 0.0)
	projectile.direction = facing_direction
	projectile.speed = projectile_speed
	projectile.homing = false
	projectile.homing_turn_rate = 0.0
	projectile.damage = 1
	if projectile.has_method("set_phoenix_shot"):
		projectile.set_phoenix_shot(phoenix_form)
	get_parent().add_child(projectile)
	var game: Node = get_parent()
	if game.has_method("record_shot_fired"):
		game.record_shot_fired()
	projectile_timer = projectile_cooldown

func handle_gravity(delta: float) -> void:
	velocity.y += gravity * delta


func eat_apple(point_value: int = 10) -> void:
	collectibles += 1
	score += _scaled_points(point_value)
	get_node("/root/EventBus").collectible_picked.emit(point_value)
	get_node("/root/VfxManager").spawn("pickup_burst", global_position)
	get_node("/root/AudioManager").play_sfx("pickup")
	_emit_hud()


func add_score(points: int) -> void:
	score += _scaled_points(points)
	_emit_hud()


func _scaled_points(points: int) -> int:
	return maxi(0, roundi(float(points) * _wave_score_multiplier()))


func _wave_score_multiplier() -> float:
	var game: Node = get_parent()
	if game == null:
		return 1.0
	var spawner: Node = game.get_node_or_null("Spawner")
	if spawner != null and spawner.has_method("score_multiplier"):
		return float(spawner.score_multiplier())
	return 1.0


func heal(amount: int = 1) -> void:
	if is_dead or amount <= 0 or health >= max_health:
		return
	health = mini(max_health, health + amount)
	_emit_hud()
	get_node("/root/VfxManager").spawn("pickup_burst", global_position)
	get_node("/root/AudioManager").play_sfx("pickup")


func take_damage(amount := 1) -> void:
	if is_dead:
		return
	if phoenix_form or invincible:
		invincible = true
		return
	if is_flashing:
		return

	var game: Node = get_parent()
	health -= amount
	_emit_hud()
	get_node("/root/EventBus").player_damaged.emit(amount)
	get_node("/root/VfxManager").spawn("hit_spark", global_position)
	get_node("/root/EventBus").camera_shake_requested.emit(4.0, 0.18)
	get_node("/root/AudioManager").play_sfx("hit")
	HitFlashEffect.flash(anim)
	flash_red()

	if health <= 0:
		if game.has_method("try_phoenix_revive") and game.try_phoenix_revive():
			return
		die()


func flash_red() -> void:
	if is_flashing:
		return

	is_flashing = true
	anim.modulate = Color(1, 0.3, 0.3)
	await get_tree().create_timer(0.15).timeout
	anim.modulate = Color.WHITE
	is_flashing = false


func die() -> void:
	if phoenix_form:
		invincible = true
		is_dead = false
		return
	is_dead = true
	velocity = Vector2.ZERO
	phoenix_form = false
	invincible = false
	if anim.sprite_frames == null or not anim.sprite_frames.has_animation(&"idle"):
		anim.sprite_frames = PRELOAD_GABE_FRAMES
		anim.scale = SPRITE_SCALE
	anim.play("idle")
	get_node("/root/AudioManager").play_sfx("death")
	_game_manager.end_run("gabe", score)
	show_game_over()


func show_game_over() -> void:
	if gameover_instance != null:
		return

	_game_manager.show_game_over()
	gameover_instance = gameover_scene.instantiate()
	var scene_root: Node = get_tree().current_scene
	if scene_root == null:
		scene_root = get_parent()
	if scene_root != null:
		scene_root.add_child(gameover_instance)


func update_animation() -> void:
	if phoenix_form:
		return
	var airborne: bool = not is_on_floor() or absf(velocity.y) > 24.0
	var desired_animation: StringName = &"fly" if airborne else &"idle"
	if not anim.sprite_frames.has_animation(desired_animation):
		desired_animation = &"idle"
	if anim.animation != desired_animation or not anim.is_playing():
		anim.play(desired_animation)


func _emit_hud() -> void:
	_game_manager.set_health(health, max_health)
	_game_manager.set_score(score)
	_game_manager.set_stat("Collected", collectibles)
