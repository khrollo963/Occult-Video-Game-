extends CharacterBody2D

const HitFlashEffect := preload("res://scripts/hit_flash.gd")

const GRAVITY := 980.0
const MOVE_SPEED := 260.0
const JUMP_FORCE := -520.0
const BOUNCE_FORCE := -620.0

@export var max_health := 3

@onready var _game_manager: Node = get_node("/root/GameManager")
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var health := max_health
var is_dead := false

var gameover_scene := preload("res://scenes/UI/gameover.tscn")
var gameover_instance: CanvasLayer = null


func _ready() -> void:
	health = max_health
	_game_manager.set_health(health, max_health)


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	velocity.y += GRAVITY * delta
	velocity.x = Input.get_axis("move_left", "move_right") * MOVE_SPEED
	move_and_slide()

	if is_on_floor() and velocity.y >= 0.0:
		var landed_platform: Node = null
		var collision_count: int = get_slide_collision_count()
		if collision_count > 0:
			landed_platform = get_last_slide_collision().get_collider()
		apply_landing_bounce(landed_platform)

	update_animation()


func apply_landing_bounce(landed_platform: Node) -> void:
	if landed_platform != null and landed_platform.is_in_group("raph_spring_platform"):
		velocity.y = -670.0
		_game_manager.set_score(_game_manager.get_score() + 150)
	elif landed_platform != null and landed_platform.is_in_group("raph_golden_platform"):
		velocity.y = BOUNCE_FORCE
		_game_manager.set_score(_game_manager.get_score() + 250)
	else:
		velocity.y = JUMP_FORCE


func update_animation() -> void:
	if velocity.y < -40.0:
		anim.play("jump")
	elif velocity.y > 40.0:
		anim.play("fall")
	else:
		anim.play("idle")

	if absf(velocity.x) > 10.0:
		anim.flip_h = velocity.x < 0.0


func get_slide_impulse() -> float:
	if Input.is_action_just_pressed("jump"):
		return -240.0
	return 0.0


func take_damage(amount := 1) -> void:
	if is_dead:
		return
	health -= amount
	_game_manager.set_health(health, max_health)
	get_node("/root/EventBus").player_damaged.emit(amount)
	get_node("/root/VfxManager").spawn("hit_spark", global_position)
	HitFlashEffect.flash(anim)
	if health <= 0:
		die()


func die() -> void:
	if is_dead:
		return
	is_dead = true
	velocity = Vector2.ZERO
	get_node("/root/AudioManager").play_sfx("death")
	get_node("/root/VfxManager").spawn("death_poof", global_position)
	_game_manager.end_run("raph", _game_manager.get_score())
	_game_manager.show_game_over()
	gameover_instance = gameover_scene.instantiate()
	get_tree().current_scene.add_child(gameover_instance)
