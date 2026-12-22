extends CharacterBody2D

const HitFlashEffect := preload("res://scripts/hit_flash.gd")

@export var move_speed := 180.0
@export var gravity := 900.0
@export var flap_force := 350.0
@export var flap_cooldown := 0.12
@export var lunge_speed := 500.0
@export var lunge_duration := 0.15
@export var max_health := 3

@onready var _game_manager: Node = get_node("/root/GameManager")
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var health := max_health
var score := 0
var collectibles := 0

var is_dead := false
var is_lunging := false
var is_flashing := false

var flap_timer := 0.0
var lunge_timer := 0.0
var facing_direction: float = 1.0
@onready var attackbox: Area2D = $Attackbox
@onready var attackbox_shape: CollisionShape2D = $Attackbox/CollisionShape2D

var gameover_scene := preload("res://scenes/UI/gameover.tscn")
var gameover_instance: CanvasLayer = null


func _ready() -> void:
	attackbox.monitoring = false
	attackbox_shape.disabled = true
	health = max_health
	_emit_hud()
	_game_manager.current_game_id = "gabe"


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	handle_input(delta)
	handle_lunge(delta)
	handle_gravity(delta)
	move_and_slide()
	update_animation()


func handle_input(delta: float) -> void:
	if is_lunging:
		return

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

	if Input.is_action_just_pressed("attack"):
		start_lunge()


func start_lunge() -> void:
	if is_lunging:
		return

	is_lunging = true
	lunge_timer = lunge_duration
	velocity.x = lunge_speed * facing_direction
	attackbox.set_deferred("monitoring", true)
	attackbox_shape.set_deferred("disabled", false)
	anim.play("attack")


func _on_attackbox_body_entered(body: Node2D) -> void:
	if is_lunging and body.has_method("take_damage"):
		body.take_damage(1)


func handle_lunge(delta: float) -> void:
	if not is_lunging:
		return

	lunge_timer -= delta
	if lunge_timer <= 0.0:
		is_lunging = false
		attackbox_shape.set_deferred("disabled", true)
		attackbox.set_deferred("monitoring", false)


func handle_gravity(delta: float) -> void:
	velocity.y += gravity * delta


func eat_apple() -> void:
	collectibles += 1
	score += 10
	get_node("/root/EventBus").collectible_picked.emit(10)
	get_node("/root/VfxManager").spawn("pickup_burst", global_position)
	get_node("/root/AudioManager").play_sfx("pickup")
	_emit_hud()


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
	if is_lunging:
		return

	if not is_on_floor() or velocity.y < 0.0:
		anim.play("fly")
	else:
		anim.play("idle")


func _on_attack_animation_finished() -> void:
	if is_lunging:
		return
	update_animation()


func _emit_hud() -> void:
	_game_manager.set_health(health, max_health)
	_game_manager.set_score(score)
	_game_manager.set_stat("Collected", collectibles)
