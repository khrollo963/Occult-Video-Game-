extends CharacterBody2D

const HitFlashEffect := preload("res://scripts/hit_flash.gd")

const GRAVITY := 1200.0
const JUMP_FORCE := -550.0
const STAND_SIZE := Vector2(100, 88)
const DUCK_SIZE := Vector2(100, 42)
const STAND_OFFSET := Vector2(0, -25)
const DUCK_OFFSET := Vector2(0, 8)
const STAND_SPRITE_POSITION := Vector2(0, -20)
const DUCK_SPRITE_POSITION := Vector2(0, 10)
const STAND_SPRITE_SCALE := Vector2(2.2, 2.2)
const DUCK_SPRITE_SCALE := Vector2(2.2, 0.9)
const LEFT_LIMIT := 35.0
const RIGHT_LIMIT := 1245.0
const LANE_X: Array[float] = [300.0, 640.0, 980.0]
const LANE_Y: Array[float] = [470.0, 520.0, 570.0]
const BODY_OFFSET_BY_LANE: Array[float] = [-50.0, 0.0, 50.0]

@export var max_health := 3

@onready var _game_manager: Node = get_node("/root/GameManager")
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var health := max_health
var invincible := false
var invincible_timer := 0.0
var is_dead := false
var is_ducking := false
var run_charge_time: float = 0.0
var sprint_cooldown: float = 0.0
var sprint_boost_time: float = 0.0
var _duck_was_held: bool = false
var lane_index: int = 1
var _lane_target_x: float = 640.0
var _lane_target_y: float = 520.0
var _lane_switch_lock: float = 0.0
var salt_boost_time: float = 0.0

var gameover_scene := preload("res://scenes/UI/gameover.tscn")
var gameover_instance: CanvasLayer = null


func _ready() -> void:
	health = max_health
	anim.flip_h = true
	_game_manager.set_health(health, max_health)
	_set_hitbox(false)


func _mobile_action_pressed(action_name: String) -> bool:
	var controls: Node = get_tree().get_first_node_in_group("mobile_game_controls")
	return controls != null and controls.has_method("is_action_pressed") and controls.is_action_pressed(action_name)


func _mobile_action_just_pressed(action_name: String) -> bool:
	var controls: Node = get_tree().get_first_node_in_group("mobile_game_controls")
	return controls != null and controls.has_method("is_action_just_pressed") and controls.is_action_just_pressed(action_name)


func _get_lane_direction() -> int:
	var direction: int = 0
	if Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("ui_left") or _mobile_action_just_pressed("lane_left"):
		direction = -1
	if Input.is_action_just_pressed("move_right") or Input.is_action_just_pressed("ui_right") or _mobile_action_just_pressed("lane_right"):
		direction = 1
	var joypads: Array[int] = Input.get_connected_joypads()
	if not joypads.is_empty():
		var horizontal_axis: float = Input.get_joy_axis(joypads[0], JOY_AXIS_LEFT_X)
		if absf(horizontal_axis) > 0.6 and _lane_switch_lock <= 0.0:
			direction = 1 if horizontal_axis > 0.0 else -1
	return direction


func set_lane(new_lane: int) -> void:
	lane_index = clampi(new_lane, 0, LANE_Y.size() - 1)
	_lane_target_x = LANE_X[lane_index]
	_lane_target_y = 520.0 + BODY_OFFSET_BY_LANE[lane_index]


func shift_lane(direction: int) -> void:
	set_lane(lane_index + direction)


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	velocity.y += GRAVITY * delta
	if sprint_cooldown > 0.0:
		sprint_cooldown = maxf(0.0, sprint_cooldown - delta)
	if sprint_boost_time > 0.0:
		sprint_boost_time = maxf(0.0, sprint_boost_time - delta)
	if salt_boost_time > 0.0:
		salt_boost_time = maxf(0.0, salt_boost_time - delta)

	_lane_switch_lock = maxf(0.0, _lane_switch_lock - delta)
	var wants_duck: bool = (Input.is_action_pressed("duck") or _mobile_action_pressed("duck")) and is_on_floor()
	var lane_direction: int = _get_lane_direction()
	if lane_direction != 0 and _lane_switch_lock <= 0.0:
		set_lane(lane_index + lane_direction)
		_lane_switch_lock = 0.16
	var move_speed: float = 320.0 if sprint_boost_time > 0.0 else 220.0
	if lane_direction == 0 and absf(Input.get_axis("move_left", "move_right")) > 0.15:
		velocity.x = Input.get_axis("move_left", "move_right") * move_speed
	else:
		velocity.x = 0.0 if wants_duck else move_toward(global_position.x, _lane_target_x, move_speed * 3.0 * delta) - global_position.x
		velocity.x /= maxf(delta, 0.001)
	if wants_duck:
		is_ducking = true
	elif is_ducking and is_on_floor():
		is_ducking = false

	if (Input.is_action_just_pressed("jump") or _mobile_action_just_pressed("jump")) and is_on_floor() and not is_ducking:
		velocity.y = JUMP_FORCE
		is_ducking = false

	update_sprint_charge(delta, 0.0 if is_zero_approx(velocity.x) else signf(velocity.x), wants_duck, is_on_floor())

	move_and_slide()
	if is_on_floor() and not wants_duck and velocity.y >= 0.0:
		global_position.y = move_toward(global_position.y, _lane_target_y, 420.0 * delta)
	global_position.x = clampf(global_position.x, LEFT_LIMIT, RIGHT_LIMIT)
	global_position.y = clampf(global_position.y, 480.0, 610.0)
	if (global_position.x <= LEFT_LIMIT and velocity.x < 0.0) or (global_position.x >= RIGHT_LIMIT and velocity.x > 0.0):
		velocity.x = 0.0
	update_animation()
	_track_overhead_near_misses()
	_track_duck_chain_bonus(wants_duck)
	handle_invincibility(delta)


func _track_duck_chain_bonus(wants_duck: bool) -> void:
	if wants_duck and not _duck_was_held:
		var game: Node = get_parent()
		if game.has_method("register_duck_chain"):
			game.register_duck_chain()
	_duck_was_held = wants_duck


func _track_overhead_near_misses() -> void:
	if not is_ducking or not is_on_floor():
		return
	for obstacle: Node in get_tree().get_nodes_in_group("yuri_overhead_obstacles"):
		if not obstacle is Node2D:
			continue
		var distance_to_obstacle: float = absf((obstacle as Node2D).global_position.x - global_position.x)
		if distance_to_obstacle <= 80.0 and not bool(obstacle.get_meta("near_miss_awarded", false)):
			var game: Node = get_parent()
			if game.has_method("register_near_miss"):
				game.register_near_miss()
				obstacle.set_meta("near_miss_awarded", true)


func update_sprint_charge(delta: float, move_axis: float, wants_duck: bool, grounded: bool) -> void:
	if grounded and absf(move_axis) > 0.0 and not wants_duck and sprint_cooldown <= 0.0:
		run_charge_time += delta
		if run_charge_time >= 0.9:
			sprint_boost_time = 0.45
			run_charge_time = 0.0
			sprint_cooldown = 1.8
	else:
		run_charge_time = 0.0


func take_damage(amount := 1) -> void:
	if is_dead or invincible:
		return

	health -= amount
	_game_manager.set_health(health, max_health)
	get_node("/root/EventBus").player_damaged.emit(amount)
	get_node("/root/VfxManager").spawn("hit_spark", global_position)
	HitFlashEffect.flash(anim)
	invincible = true
	invincible_timer = 1.0
	anim.modulate = Color(1.0, 0.3, 0.3)

	if health <= 0:
		die()


func handle_invincibility(delta: float) -> void:
	if not invincible:
		return

	invincible_timer -= delta
	if invincible_timer <= 0.0:
		invincible = false
		anim.modulate = Color.WHITE


func update_animation() -> void:
	var ducking: bool = is_ducking and is_on_floor()
	_set_hitbox(ducking)

	if ducking:
		anim.play("duck")
	elif not is_on_floor():
		anim.play("jump")
	else:
		anim.play("run")


func _set_hitbox(ducking: bool) -> void:
	var rect: RectangleShape2D = collision_shape.shape as RectangleShape2D
	if ducking:
		rect.size = DUCK_SIZE
		collision_shape.position = DUCK_OFFSET
		anim.position = DUCK_SPRITE_POSITION
		anim.scale = DUCK_SPRITE_SCALE
	else:
		rect.size = STAND_SIZE
		collision_shape.position = STAND_OFFSET
		anim.position = STAND_SPRITE_POSITION
		anim.scale = STAND_SPRITE_SCALE


func die() -> void:
	if is_dead:
		return

	is_dead = true
	velocity = Vector2.ZERO
	get_node("/root/AudioManager").play_sfx("death")
	_game_manager.end_run("yuri", _game_manager.get_score())
	_game_manager.show_game_over()
	gameover_instance = gameover_scene.instantiate()
	get_tree().current_scene.add_child(gameover_instance)
