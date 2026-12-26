extends CharacterBody2D

const HitFlashEffect := preload("res://scripts/hit_flash.gd")

const GRAVITY := 1200.0
const JUMP_FORCE := -550.0
const STAND_SIZE := Vector2(72, 54)
const DUCK_SIZE := Vector2(72, 36)
const STAND_OFFSET := Vector2(0, -22)
const DUCK_OFFSET := Vector2(0, 8)
const STAND_SPRITE_POSITION := Vector2(0, -14)
const DUCK_SPRITE_POSITION := Vector2(0, 5)
const STAND_SPRITE_SCALE := Vector2(1.1, 1.1)
const DUCK_SPRITE_SCALE := Vector2(1.1, 0.6)
const LEFT_LIMIT := 100.0
const RIGHT_LIMIT := 1130.0
const LANE_Y: Array[float] = [340.0, 446.0, 552.0, 658.0]
const LANE_MOVE_COOLDOWN: float = 0.14
const RUN_SPEED: float = 360.0
const X_FRICTION: float = 1800.0
const LANE_Y_SPEED: float = 920.0
const JUMP_HEIGHT: float = 58.0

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
var _lane_target_y: float = LANE_Y[1]
var _lane_blend_y: float = LANE_Y[1]
var _lane_switching: bool = false
var _jump_offset: float = 0.0
var _lane_switch_lock: float = 0.0
var _lane_hold_direction: int = 0
var _charge_visual_time: float = 0.0
var _charge_speed_time: float = 0.0
var _charge_velocity_x: float = 0.0
var _charge_trigger_lock: bool = false
var salt_boost_time: float = 0.0

var gameover_scene := preload("res://scenes/UI/gameover.tscn")
var gameover_instance: CanvasLayer = null


func _ready() -> void:
	add_to_group("yuri_player")
	health = max_health
	anim.flip_h = true
	_game_manager.set_health(health, max_health)
	_lane_blend_y = global_position.y
	_lane_target_y = global_position.y
	_set_hitbox(false)


func draw_lane_shadow(shadow_lane: int) -> void:
	var shadow: Polygon2D = Polygon2D.new()
	shadow.name = "LaneShadow_%d" % shadow_lane
	shadow.polygon = PackedVector2Array([Vector2(-30.0, -4.0), Vector2(30.0, -4.0), Vector2(21.0, 4.0), Vector2(-21.0, 4.0)])
	shadow.position = Vector2(0.0, LANE_Y[shadow_lane] + 48.0)
	shadow.color = Color(0.06, 0.035, 0.02, 0.55)
	shadow.z_index = -1
	shadow.visible = shadow_lane == lane_index
	add_child(shadow)


func _update_lane_shadow_visibility() -> void:
	for shadow_lane: int in range(LANE_Y.size()):
		var shadow: Polygon2D = get_node_or_null("LaneShadow_%d" % shadow_lane) as Polygon2D
		if shadow != null:
			shadow.visible = shadow_lane == lane_index


func _mobile_action_pressed(action_name: String) -> bool:
	var controls: Node = get_tree().get_first_node_in_group("mobile_game_controls")
	return controls != null and controls.has_method("is_action_pressed") and controls.is_action_pressed(action_name)


func _mobile_action_just_pressed(action_name: String) -> bool:
	var controls: Node = get_tree().get_first_node_in_group("mobile_game_controls")
	return controls != null and controls.has_method("is_action_just_pressed") and controls.is_action_just_pressed(action_name)


func _get_lane_direction() -> int:
	var up_pressed: bool = Input.is_action_just_pressed("ui_up") or (InputMap.has_action("move_up") and Input.is_action_just_pressed("move_up")) or _mobile_action_just_pressed("move_up")
	var down_pressed: bool = Input.is_action_just_pressed("ui_down") or (InputMap.has_action("move_down") and Input.is_action_just_pressed("move_down")) or _mobile_action_just_pressed("move_down")
	if Input.is_action_just_pressed("ui_up") or Input.is_action_just_pressed("ui_down") or (InputMap.has_action("move_up") and Input.is_action_just_pressed("move_up")) or (InputMap.has_action("move_down") and Input.is_action_just_pressed("move_down")):
		_lane_switch_lock = 0.0
	var direction: int = lane_direction_from_buttons(up_pressed, down_pressed)
	if direction != 0:
		return direction
	var horizontal_pressed: bool = Input.is_action_just_pressed("ui_left") or Input.is_action_just_pressed("ui_right") or Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right") or _mobile_action_just_pressed("move_left") or _mobile_action_just_pressed("move_right")
	if horizontal_pressed:
		return 0
	var joypads: Array[int] = Input.get_connected_joypads()
	if not joypads.is_empty() and _lane_hold_direction == 0:
		var vertical_axis: float = Input.get_joy_axis(joypads[0], JOY_AXIS_LEFT_Y)
		if absf(vertical_axis) > 0.65:
			return 1 if vertical_axis > 0.0 else -1
	return 0


func lane_direction_from_buttons(up_pressed: bool, down_pressed: bool) -> int:
	if up_pressed == down_pressed:
		return 0
	return -1 if up_pressed else 1


func set_lane(new_lane: int) -> void:
	var new_lane_index: int = clampi(new_lane, 0, LANE_Y.size() - 1)
	if new_lane_index == lane_index and _lane_switching:
		return
	lane_index = new_lane_index
	_lane_target_y = LANE_Y[lane_index]
	_lane_switching = true
	_update_lane_shadow_visibility()


func shift_lane(direction: int) -> void:
	set_lane(lane_index + direction)


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadMotion and (event as InputEventJoypadMotion).axis == JOY_AXIS_LEFT_Y:
		var axis_value: float = (event as InputEventJoypadMotion).axis_value
		if absf(axis_value) < 0.35:
			_lane_hold_direction = 0
		elif _lane_hold_direction == 0 and _lane_switch_lock <= 0.0:
			_lane_hold_direction = 1 if axis_value > 0.0 else -1
			shift_lane(_lane_hold_direction)
			_lane_switch_lock = LANE_MOVE_COOLDOWN


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if sprint_cooldown > 0.0:
		sprint_cooldown = maxf(0.0, sprint_cooldown - delta)
	if sprint_boost_time > 0.0:
		sprint_boost_time = maxf(0.0, sprint_boost_time - delta)
	if _charge_visual_time > 0.0:
		_charge_visual_time = maxf(0.0, _charge_visual_time - delta)
	if _charge_speed_time > 0.0:
		_charge_speed_time = maxf(0.0, _charge_speed_time - delta)
	anim.modulate = Color(1.0, 0.16, 0.12, 1.0) if _charge_visual_time > 0.0 else (Color(1.0, 0.3, 0.3, 1.0) if invincible else Color.WHITE)
	if salt_boost_time > 0.0:
		salt_boost_time = maxf(0.0, salt_boost_time - delta)

	_lane_switch_lock = maxf(0.0, _lane_switch_lock - delta)
	var move_axis: float = Input.get_axis("move_left", "move_right")
	if Input.is_action_pressed("ui_left"):
		move_axis -= 1.0
	if Input.is_action_pressed("ui_right"):
		move_axis += 1.0
	move_axis = clampf(move_axis, -1.0, 1.0)
	var wants_duck: bool = (Input.is_action_pressed("duck") or Input.is_key_pressed(KEY_SHIFT) or _mobile_action_pressed("duck")) and _jump_offset <= 0.0
	var lane_direction: int = _get_lane_direction()
	if lane_direction != 0 and _lane_switch_lock <= 0.0:
		shift_lane(lane_direction)
		_lane_switch_lock = LANE_MOVE_COOLDOWN
	var mobile_attack: bool = _mobile_action_just_pressed("attack")
	var enter_charge_pressed: bool = Input.is_key_pressed(KEY_ENTER) or Input.is_key_pressed(KEY_KP_ENTER)
	if not enter_charge_pressed:
		_charge_trigger_lock = false
	var enter_charge: bool = enter_charge_pressed and not _charge_trigger_lock
	if enter_charge:
		_charge_trigger_lock = true
	if (Input.is_action_just_pressed("attack") or mobile_attack or enter_charge) and not is_dead:
		bull_charge_attack()
	var joypads: Array[int] = Input.get_connected_joypads()
	if not joypads.is_empty():
		var vertical_axis: float = Input.get_joy_axis(joypads[0], JOY_AXIS_LEFT_Y)
		if absf(vertical_axis) < 0.35:
			_lane_hold_direction = 0
		elif _lane_hold_direction == 0 and _lane_switch_lock <= 0.0:
			_lane_hold_direction = 1 if vertical_axis > 0.0 else -1
			shift_lane(_lane_hold_direction)
			_lane_switch_lock = LANE_MOVE_COOLDOWN
	if _charge_speed_time > 0.0:
		_charge_velocity_x = RUN_SPEED * 2.8
		velocity.x = _charge_velocity_x
	else:
		velocity.x = move_axis * RUN_SPEED
	_lane_blend_y = move_toward(_lane_blend_y, _lane_target_y, LANE_Y_SPEED * delta)
	if is_equal_approx(_lane_blend_y, _lane_target_y):
		_lane_switching = false
	if _jump_offset > 0.0:
		_jump_offset = minf(1.0, _jump_offset + delta * 1.35)
		if _jump_offset >= 1.0:
			_jump_offset = 0.0
			velocity.y = 0.0
	z_index = lane_index + 5
	if wants_duck:
		is_ducking = true
	elif is_ducking:
		is_ducking = false

	if (Input.is_action_just_pressed("jump") or _mobile_action_just_pressed("jump")) and not is_ducking and _jump_offset <= 0.0:
		_jump_offset = 0.01
		velocity.y = JUMP_FORCE

	update_sprint_charge(delta, move_axis, wants_duck, _jump_offset <= 0.0)

	move_and_slide()
	global_position.x = clampf(global_position.x, LEFT_LIMIT, RIGHT_LIMIT)
	if _charge_speed_time > 0.0:
		for group_name: String in ["yuri_obstacles", "yuri_overhead_obstacles"]:
			for obstacle: Node in get_tree().get_nodes_in_group(group_name):
				if obstacle is Node2D and int(obstacle.get_meta("lane", 1)) == lane_index:
					var obstacle_distance: float = (obstacle as Node2D).global_position.x - global_position.x
					if obstacle_distance >= -36.0 and obstacle_distance <= 80.0:
						obstacle.queue_free()
						var game: Node = get_parent()
						if game.has_method("register_obstacle_dodged"):
							game.register_obstacle_dodged((obstacle as Node2D).global_position)
	if global_position.x >= RIGHT_LIMIT or global_position.x <= LEFT_LIMIT:
		_charge_velocity_x = 0.0
		_charge_speed_time = 0.0
	global_position.y = _lane_blend_y - sin(_jump_offset * PI) * JUMP_HEIGHT
	z_index = lane_index + 5
	update_animation()
	_track_overhead_near_misses()
	_track_duck_chain_bonus(wants_duck)
	handle_invincibility(delta)


func bull_charge_attack() -> void:
	if _charge_speed_time > 0.0:
		return
	_charge_speed_time = 0.7
	_charge_visual_time = 0.7
	sprint_boost_time = 0.7
	_charge_velocity_x = RUN_SPEED * 2.8
	anim.modulate = Color(1.0, 0.16, 0.12, 1.0)
	velocity.x = _charge_velocity_x
	get_node("/root/AudioManager").play_sfx("attack")
	for group_name: String in ["yuri_obstacles", "yuri_overhead_obstacles"]:
		for obstacle: Node in get_tree().get_nodes_in_group(group_name):
			if obstacle is Node2D and int(obstacle.get_meta("lane", 1)) == lane_index:
				var distance_to_obstacle: float = (obstacle as Node2D).global_position.x - global_position.x
				if distance_to_obstacle >= -36.0 and distance_to_obstacle <= 900.0:
					obstacle.queue_free()
					var game: Node = get_parent()
					if game.has_method("register_obstacle_dodged"):
						game.register_obstacle_dodged((obstacle as Node2D).global_position)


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
		if int(obstacle.get_meta("lane", 1)) == lane_index and distance_to_obstacle <= 80.0 and not bool(obstacle.get_meta("near_miss_awarded", false)): 
			var game: Node = get_parent()
			if game.has_method("register_near_miss"):
				game.register_near_miss()
				obstacle.set_meta("near_miss_awarded", true)


func update_sprint_charge(delta: float, _move_axis: float, wants_duck: bool, _grounded: bool) -> void:
	if not wants_duck and sprint_cooldown <= 0.0:
		run_charge_time += delta
		if run_charge_time >= 3.0:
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
	var airborne: bool = _jump_offset > 0.0
	var ducking: bool = is_ducking and not airborne
	_set_hitbox(ducking)

	if ducking:
		anim.play("duck")
	elif airborne:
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
