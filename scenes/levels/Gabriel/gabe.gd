extends CharacterBody2D

const HitFlashEffect := preload("res://scripts/hit_flash.gd")
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/gabe_projectile.tscn")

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
var projectile_timer: float = 0.0
var is_flashing := false

var flap_timer := 0.0
var lunge_timer := 0.0
var facing_direction: float = 1.0

var gameover_scene := preload("res://scenes/UI/gameover.tscn")
var gameover_instance: CanvasLayer = null


func _ready() -> void:
	health = max_health
	_emit_hud()
	_game_manager.begin_run("gabe")


func _physics_process(delta: float) -> void:
	if is_dead:
		return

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

	if (Input.is_action_just_pressed("attack") or _mobile_attack_just_pressed()) and projectile_timer <= 0.0:
		shoot_projectile()


func _mobile_attack_just_pressed() -> bool:
	var controls: Node = get_tree().get_first_node_in_group("mobile_game_controls")
	return controls != null and controls.has_method("is_action_just_pressed") and controls.is_action_just_pressed("attack")


func shoot_projectile() -> void:
	var projectile: Area2D = PROJECTILE_SCENE.instantiate() as Area2D
	projectile.global_position = global_position + Vector2(45.0 * facing_direction, 0.0)
	projectile.direction = facing_direction
	projectile.speed = projectile_speed
	get_parent().add_child(projectile)
	var game: Node = get_parent()
	if game.has_method("record_shot_fired"):
		game.record_shot_fired()
	projectile_timer = projectile_cooldown

func handle_gravity(delta: float) -> void:
	velocity.y += gravity * delta


func eat_apple(point_value: int = 10) -> void:
	collectibles += 1
	score += point_value
	get_node("/root/EventBus").collectible_picked.emit(point_value)
	get_node("/root/VfxManager").spawn("pickup_burst", global_position)
	get_node("/root/AudioManager").play_sfx("pickup")
	_emit_hud()


func add_score(points: int) -> void:
	score += points
	_emit_hud()


func heal(amount: int = 1) -> void:
	if is_dead or amount <= 0 or health >= max_health:
		return
	health = mini(max_health, health + amount)
	_emit_hud()
	get_node("/root/VfxManager").spawn("pickup_burst", global_position)
	get_node("/root/AudioManager").play_sfx("pickup")


func take_damage(amount := 1) -> void:
	if is_dead or is_flashing:
		return

	health -= amount
	_emit_hud()
	get_node("/root/EventBus").player_damaged.emit(amount)
	get_node("/root/VfxManager").spawn("hit_spark", global_position)
	get_node("/root/EventBus").camera_shake_requested.emit(4.0, 0.18)
	get_node("/root/AudioManager").play_sfx("hit")
	HitFlashEffect.flash(anim)
	flash_red()

	if health <= 0:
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
	is_dead = true
	velocity = Vector2.ZERO
	anim.play("idle")
	get_node("/root/AudioManager").play_sfx("death")
	_game_manager.end_run("gabe", score)
	show_game_over()


func show_game_over() -> void:
	if gameover_instance != null:
		return

	_game_manager.show_game_over()
	gameover_instance = gameover_scene.instantiate()
	get_tree().current_scene.add_child(gameover_instance)


func update_animation() -> void:
	if not is_on_floor() or velocity.y < 0.0:
		anim.play("fly")
	else:
		anim.play("idle")


func _emit_hud() -> void:
	_game_manager.set_health(health, max_health)
	_game_manager.set_score(score)
	_game_manager.set_stat("Collected", collectibles)
