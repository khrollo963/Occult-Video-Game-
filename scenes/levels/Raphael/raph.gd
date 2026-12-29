extends CharacterBody2D

const HitFlashEffect := preload("res://scripts/hit_flash.gd")

const GRAVITY := 980.0
const MOVE_SPEED := 340.0
const JUMP_FORCE := -700.0
const BOUNCE_FORCE := -900.0

@export var max_health := 3

@onready var _game_manager: Node = get_node("/root/GameManager")
@onready var anim: Sprite2D = $AnimatedSprite2D

var health := max_health
var is_dead := false
var _phase_through_platforms: bool = false
var _phase_time_left: float = 0.0
var _boost_iframes: bool = false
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

	if _phase_through_platforms:
		_phase_time_left = maxf(0.0, _phase_time_left - delta)
		if velocity.y > 0.0 or (_phase_time_left <= 0.0 and velocity.y >= 0.0):
			_end_jump_pad_phase()
	velocity.y += GRAVITY * delta
	var flight_axis: float = Input.get_axis("move_up", "move_down")
	if not is_zero_approx(flight_axis):
		velocity.y += flight_axis * 920.0 * delta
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
	var mobile_vertical_axis: float = 0.0
	if _mobile_action_pressed("move_up") or _mobile_action_pressed("jump"):
		mobile_vertical_axis -= 1.0
	if _mobile_action_pressed("move_down") or _mobile_action_pressed("duck"):
		mobile_vertical_axis += 1.0
	if not is_zero_approx(mobile_vertical_axis):
		velocity.y += mobile_vertical_axis * 920.0 * delta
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
	_boost_iframes = true
	_phase_time_left = 2.4
	collision_mask = 0
	modulate = Color(0.55, 0.9, 1.0, 0.75)


func _update_phase_collisions() -> void:
	if not _phase_through_platforms:
		return
	if velocity.y > 0.0:
		_end_jump_pad_phase()


func _end_jump_pad_phase() -> void:
	_phase_through_platforms = false
	_boost_iframes = false
	_phase_time_left = 0.0
	collision_mask = _platform_collision_mask
	modulate = Color.WHITE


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
		if landed_platform.has_method("bounce_player"):
			landed_platform.bounce_player(self)
		else:
			velocity.y = BOUNCE_FORCE
			activate_jump_pad()
	elif landed_platform != null and landed_platform.is_in_group("raph_spring_platform"):
		velocity.y = -920.0
		_game_manager.set_score(_game_manager.get_score() + 150)
	elif landed_platform != null and landed_platform.is_in_group("raph_golden_platform"):
		velocity.y = BOUNCE_FORCE
		_game_manager.set_score(_game_manager.get_score() + 250)
	else:
		velocity.y = JUMP_FORCE
	if landed_platform != null and landed_platform.has_method("on_player_landed"):
		landed_platform.on_player_landed(self)


func heal(amount: int = 1) -> void:
	if is_dead or health >= max_health or amount <= 0:
		return
	health = mini(max_health, health + amount)
	_game_manager.set_health(health, max_health)


func update_animation() -> void:
	if absf(velocity.x) > 10.0:
		anim.flip_h = velocity.x < 0.0


func take_damage(amount := 1) -> void:
	if is_dead or _phase_through_platforms or _boost_iframes:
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
