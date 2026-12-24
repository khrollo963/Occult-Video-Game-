extends CharacterBody2D

const HitFlashEffect := preload("res://scripts/hit_flash.gd")

const GRAVITY := 980.0
const MOVE_SPEED := 260.0
const JUMP_FORCE := -520.0
const BOUNCE_FORCE := -620.0

@export var max_health := 3

@onready var _game_manager: Node = get_node("/root/GameManager")
@onready var anim: Sprite2D = $AnimatedSprite2D

var health := max_health
var is_dead := false
var _phase_through_platforms: bool = false
var _platform_collision_mask: int = 0

var gameover_scene := preload("res://scenes/UI/gameover.tscn")
var gameover_instance: CanvasLayer = null


func _ready() -> void:
	health = max_health
	_platform_collision_mask = collision_mask
	_game_manager.set_health(health, max_health)




func _mobile_action_pressed(action_name: String) -> bool:
	var controls: Node = get_tree().get_first_node_in_group("mobile_game_controls")
	return controls != null and controls.has_method("is_action_pressed") and controls.is_action_pressed(action_name)


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	velocity.y += GRAVITY * delta
	_update_phase_collisions()
	var movement_axis: float = Input.get_axis("move_left", "move_right")
	var mobile_axis: float = 0.0
	if _mobile_action_pressed("move_left"):
		mobile_axis -= 1.0
	if _mobile_action_pressed("move_right"):
		mobile_axis += 1.0
	if not is_zero_approx(mobile_axis):
		movement_axis = mobile_axis
	velocity.x = movement_axis * MOVE_SPEED
	move_and_slide()

	if is_on_floor() and velocity.y >= 0.0:
		var landed_platform: Node = null
		var collision_count: int = get_slide_collision_count()
		if collision_count > 0:
			landed_platform = get_last_slide_collision().get_collider()
		apply_landing_bounce(landed_platform)
	elif velocity.y > 0.0:
		_check_jump_pad_landing()

	update_animation()


func activate_jump_pad() -> void:
	_phase_through_platforms = true
	collision_mask = 0


func _update_phase_collisions() -> void:
	if not _phase_through_platforms or velocity.y <= 0.0:
		return
	_phase_through_platforms = false
	collision_mask = _platform_collision_mask


func _check_jump_pad_landing() -> void:
	for pad_node: Node in get_tree().get_nodes_in_group("raph_jump_pad"):
		var pad: Node2D = pad_node as Node2D
		if pad == null or absf(global_position.x - pad.global_position.x) > 38.0:
			continue
		var current_bottom: float = global_position.y + 36.0
		if global_position.y >= pad.global_position.y - 36.0 and global_position.y <= pad.global_position.y + 14.0 and current_bottom >= pad.global_position.y:
			global_position.y = pad.global_position.y - 36.0
			if pad.has_method("bounce_player"):
				pad.bounce_player(self)
			return


func apply_landing_bounce(landed_platform: Node) -> void:
	if landed_platform != null and landed_platform.is_in_group("raph_jump_pad"):
		velocity.y = BOUNCE_FORCE
	elif landed_platform != null and landed_platform.is_in_group("raph_spring_platform"):
		velocity.y = -670.0
		_game_manager.set_score(_game_manager.get_score() + 150)
	elif landed_platform != null and landed_platform.is_in_group("raph_golden_platform"):
		velocity.y = BOUNCE_FORCE
		_game_manager.set_score(_game_manager.get_score() + 250)
	else:
		velocity.y = JUMP_FORCE


func heal(amount: int = 1) -> void:
	if is_dead or health >= max_health or amount <= 0:
		return
	health = mini(max_health, health + amount)
	_game_manager.set_health(health, max_health)


func update_animation() -> void:
	if absf(velocity.x) > 10.0:
		anim.flip_h = velocity.x < 0.0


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
