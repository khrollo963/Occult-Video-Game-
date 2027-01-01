extends CharacterBody2D

const MikeDragonArtScript := preload("res://scenes/levels/Michael/mike_dragon_art.gd")
const EnemyShotScript := preload("res://scenes/levels/Michael/mike_enemy_shot.gd")
const MikeCollectibleScript: Script = preload("res://scenes/levels/Michael/mike_collectible.gd")
const BLACK_KEY: Shader = preload("res://assets/characters/mike_black_key.gdshader")
const WIZARD_SHEET: Texture2D = preload("res://assets/enemies/sorcerer_villain_clean.png")

@export var enemy_type: String = "earth_dragon"
@export var max_health: int = 1
@export var move_speed: float = 0.0
@export var contact_damage: int = 1
@export var patrol_half_range: float = 220.0
@export var patrols_without_player: bool = true
@export var behavior_mode: String = "patrol"
@export var contact_range: float = 210.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var hurtbox: Area2D = $Hurtbox
@onready var body_shape: CollisionShape2D = $CollisionShape2D
@onready var hurt_shape: CollisionShape2D = $Hurtbox/CollisionShape2D
var animation_player: AnimatedSprite2D

const GRAVITY: float = 1100.0
const ACCELERATION: float = 1400.0

var health: int = 1
var _flash_token: int = 0
var _home_x: float = 0.0
var _facing: float = 1.0
var _attack_cooldown: float = 0.0
var _action: String = ""
var _action_time: float = 0.0
var _ledge_ray: RayCast2D
var _flying: bool = false
var _knockback_time: float = 0.0
var _fall_stun: float = 0.0
var _defeated: bool = false
var _safe_drop_at: Vector2 = Vector2.ZERO
var _blink_target_x: float = 0.0
var _hover_time: float = 0.0
var _volley_left: int = 0


func _ready() -> void:
	add_to_group("mike_enemies")
	z_index = 4
	_home_x = global_position.x
	_safe_drop_at = global_position
	health = max_health
	animation_player = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	hurtbox.body_entered.connect(_on_hurtbox_body_entered)
	_ledge_ray = RayCast2D.new()
	_ledge_ray.enabled = true
	_ledge_ray.collision_mask = 1
	_ledge_ray.collide_with_areas = false
	add_child(_ledge_ray)
	_setup_sprite()


func _setup_sprite() -> void:
	if enemy_type == "sorcerer":
		max_health = 6
		move_speed = 92.0
		behavior_mode = "blink"
		patrol_half_range = 190.0
		_setup_sorcerer_animation()
	elif MikeDragonArtScript.is_dragon(enemy_type):
		_setup_dragon()
	else:
		enemy_type = "earth_dragon"
		_setup_dragon()
	health = max_health
	if has_meta("stage_health"):
		max_health = int(get_meta("stage_health"))
		health = max_health
	if has_meta("stage_speed"):
		move_speed = float(get_meta("stage_speed"))
	if has_meta("stage_behavior"):
		behavior_mode = str(get_meta("stage_behavior"))
	if has_meta("patrol_lock"):
		patrol_half_range = float(get_meta("patrol_lock"))


func _setup_dragon() -> void:
	max_health = 4 if enemy_type in ["earth_dragon", "verdant_dragon"] else 3
	move_speed = 92.0 if enemy_type == "earth_dragon" else 118.0
	behavior_mode = "dragon"
	patrol_half_range = 150.0
	_flying = enemy_type in ["ice_dragon", "shadow_dragon", "verdant_dragon"]
	if enemy_type == "lightning_dragon":
		move_speed = 142.0
	var frames: SpriteFrames = MikeDragonArtScript.frames_for(enemy_type)
	var start_animation: StringName = &"fly" if _flying and frames.has_animation(&"fly") else &"idle"
	var frame_height: float = 64.0
	if frames.has_animation(start_animation) and frames.get_frame_count(start_animation) > 0:
		var first_frame: Texture2D = frames.get_frame_texture(start_animation, 0)
		if first_frame != null:
			frame_height = maxf(32.0, first_frame.get_height())
	var visual_scale: float = 112.0 / frame_height
	_create_animated_visual(frames, start_animation, Vector2(0.0, -58.0), Vector2(visual_scale, visual_scale), false)
	var enemy_shape := RectangleShape2D.new()
	enemy_shape.size = Vector2(86.0, 72.0)
	body_shape.shape = enemy_shape
	body_shape.position = Vector2(0.0, -36.0)
	var weakpoint_shape := RectangleShape2D.new()
	weakpoint_shape.size = Vector2(92.0, 78.0)
	hurt_shape.shape = weakpoint_shape
	hurt_shape.position = Vector2(0.0, -38.0)


func _setup_sorcerer_animation() -> void:
	var frames := SpriteFrames.new()
	frames.add_animation(&"idle")
	frames.set_animation_loop(&"idle", true)
	frames.set_animation_speed(&"idle", 6.0)
	frames.add_animation(&"walk")
	frames.set_animation_loop(&"walk", true)
	frames.set_animation_speed(&"walk", 8.0)
	frames.add_animation(&"cast")
	frames.set_animation_loop(&"cast", false)
	frames.set_animation_speed(&"cast", 10.0)
	frames.add_animation(&"hurt")
	frames.set_animation_loop(&"hurt", false)
	frames.set_animation_speed(&"hurt", 10.0)
	frames.add_animation(&"burst")
	frames.set_animation_loop(&"burst", false)
	frames.set_animation_speed(&"burst", 9.0)
	for frame_index: int in [0, 1, 2, 1]:
		frames.add_frame(&"idle", _wizard_frame(frame_index))
	for frame_index: int in [1, 2, 3, 2]:
		frames.add_frame(&"walk", _wizard_frame(frame_index))
	for frame_index: int in [3, 4, 5, 6, 7]:
		frames.add_frame(&"cast", _wizard_frame(frame_index))
	for frame_index: int in [2, 0]:
		frames.add_frame(&"hurt", _wizard_frame(frame_index))
	for frame_index: int in [7, 8, 9]:
		frames.add_frame(&"burst", _wizard_frame(frame_index))
	_create_animated_visual(frames, &"idle", Vector2(0.0, -78.0), Vector2(1.22, 1.22), false)
	var enemy_shape := RectangleShape2D.new()
	enemy_shape.size = Vector2(74.0, 112.0)
	body_shape.shape = enemy_shape
	body_shape.position = Vector2(0.0, -56.0)
	var weakpoint_shape := RectangleShape2D.new()
	weakpoint_shape.size = Vector2(82.0, 118.0)
	hurt_shape.shape = weakpoint_shape
	hurt_shape.position = Vector2(0.0, -58.0)


func _wizard_frame(frame_index: int) -> AtlasTexture:
	var frame := AtlasTexture.new()
	frame.atlas = WIZARD_SHEET
	frame.region = Rect2(frame_index * 200, 0, 200, 200)
	return frame


func _create_animated_visual(frames: SpriteFrames, animation_name: StringName, visual_position: Vector2, visual_scale: Vector2, key_black: bool) -> void:
	var animated_sprite := AnimatedSprite2D.new()
	animated_sprite.name = "AnimatedSprite2D"
	animated_sprite.position = visual_position
	animated_sprite.scale = visual_scale
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	animated_sprite.sprite_frames = frames
	if key_black:
		var key_material := ShaderMaterial.new()
		key_material.shader = BLACK_KEY
		animated_sprite.material = key_material
	add_child(animated_sprite)
	sprite.visible = false
	animation_player = animated_sprite
	if frames.has_animation(animation_name):
		animation_player.play(animation_name)


func _physics_process(delta: float) -> void:
	if health <= 0 or _defeated:
		return
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_action_time = maxf(0.0, _action_time - delta)
	_knockback_time = maxf(0.0, _knockback_time - delta)
	_fall_stun = maxf(0.0, _fall_stun - delta)
	_hover_time += delta
	_advance_action()
	var player: Node2D = get_tree().get_first_node_in_group("mike_player") as Node2D
	var hovering: bool = _flying and _fall_stun <= 0.0
	if _knockback_time > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * 0.35 * delta)
	else:
		var target_speed: float = _choose_speed(player)
		if not hovering and _ledge_blocks(target_speed):
			_facing *= -1.0
			_home_x = global_position.x
			target_speed = _facing * move_speed
		var accel: float = 620.0 if enemy_type == "sorcerer" else ACCELERATION
		velocity.x = move_toward(velocity.x, target_speed, accel * delta)
	if hovering:
		var hover_y: float = global_position.y
		if player != null:
			hover_y = player.global_position.y - 36.0
		velocity.y = clampf((hover_y - global_position.y) * 2.4, -140.0, 140.0)
	else:
		velocity.y += GRAVITY * delta
	_update_presentation()
	move_and_slide()
	if is_on_floor():
		velocity.y = 0.0
		_fall_stun = 0.0
		_safe_drop_at = global_position
	elif _flying and _fall_stun <= 0.0:
		_safe_drop_at = global_position
	_check_stage_fall()


func _advance_action() -> void:
	if _action == "blink" and _action_time <= 0.0:
		global_position.x = _blink_target_x
		modulate.a = 1.0
		_action = ""
		_attack_cooldown = 0.55
	elif _action == "windup" and _action_time <= 0.0:
		_action = "strike"
		_action_time = 0.34 if enemy_type == "sorcerer" else 0.28
		_fire_shot()
	elif _action == "strike" and _action_time <= 0.0:
		_action = ""
		_volley_left = 0
		if animation_player != null and enemy_type == "sorcerer":
			animation_player.play(&"idle")


func _choose_speed(player: Node2D) -> float:
	if _action == "windup" or _action == "blink":
		return 0.0
	if _action == "strike" and enemy_type != "sorcerer":
		return _facing * move_speed * 1.8
	var player_delta := Vector2.ZERO
	var chasing := false
	if player != null:
		player_delta = player.global_position - global_position
		chasing = player_delta.length() <= 760.0
	var direction: float = signf(player_delta.x) if chasing and absf(player_delta.x) > 8.0 else _patrol_direction()
	if direction == 0.0:
		direction = _facing
	_facing = direction
	if chasing:
		_try_special(player_delta)
	if _action == "windup":
		return 0.0
	if enemy_type == "sorcerer" and chasing:
		if absf(player_delta.x) < 150.0:
			return -direction * move_speed * 0.85
		if absf(player_delta.x) < 240.0:
			return direction * move_speed * 0.35
	return direction * move_speed


func _try_special(player_delta: Vector2) -> void:
	if _attack_cooldown > 0.0 or _action != "":
		return
	if enemy_type == "sorcerer":
		if player_delta.length() < 168.0 and is_on_floor():
			var away: float = -signf(player_delta.x)
			if away == 0.0:
				away = -_facing
			_blink_target_x = clampf(global_position.x + away * 168.0, _home_x - patrol_half_range, _home_x + patrol_half_range)
			_action = "blink"
			_action_time = 0.16
			modulate.a = 0.18
			velocity = Vector2.ZERO
			_facing = -away
			_attack_cooldown = 1.1
			get_node("/root/VfxManager").spawn("pickup_burst", global_position)
			return
		if player_delta.length() < 540.0:
			_attack_cooldown = 1.35
			_action = "windup"
			_action_time = 0.46
			if animation_player != null:
				animation_player.play(&"cast")
		return
	if absf(player_delta.y) < 90.0 and absf(player_delta.x) < 280.0:
		_attack_cooldown = 1.55
		_action = "windup"
		_action_time = 0.34
		if animation_player != null:
			var attack_animation: StringName = &"breath" if animation_player.sprite_frames.has_animation(&"breath") else &"bite"
			animation_player.play(attack_animation)


func _fire_shot() -> void:
	var host: Node = get_parent()
	if host == null:
		host = self
	if enemy_type == "sorcerer":
		for drift: float in [-78.0, 0.0, 78.0]:
			_spawn_shot(host, Color(0.78, 0.42, 1.0), 340.0, drift, 14.0, -72.0)
		return
	_spawn_shot(host, MikeDragonArtScript.shot_color(enemy_type), 250.0, 0.0, 10.0, -48.0)


func _spawn_shot(host: Node, color: Color, shot_speed: float, drift: float, radius: float, y_offset: float) -> void:
	var shot: Area2D = EnemyShotScript.new() as Area2D
	shot.setup(_facing, color, shot_speed, drift, radius)
	host.add_child(shot)
	shot.global_position = global_position + Vector2(_facing * 52.0, y_offset)


func _ledge_blocks(target_speed: float) -> bool:
	if _ledge_ray == null or not is_on_floor() or absf(target_speed) < 10.0:
		return false
	_ledge_ray.position = Vector2(signf(target_speed) * 30.0, 0.0)
	_ledge_ray.target_position = Vector2(0, 40)
	_ledge_ray.force_raycast_update()
	return not _ledge_ray.is_colliding()


func _update_presentation() -> void:
	if animation_player != null:
		animation_player.flip_h = _facing < 0.0
		if enemy_type == "sorcerer":
			animation_player.position.y = -78.0 + sin(_hover_time * 3.2) * 3.5
	else:
		sprite.flip_h = _facing < 0.0
	if animation_player == null:
		return
	if animation_player.animation == &"death":
		return
	if animation_player.animation == &"hurt" and animation_player.is_playing():
		return
	if _action == "windup" or _action == "strike":
		return
	var next_animation: StringName = &"idle"
	if enemy_type == "sorcerer":
		next_animation = &"walk" if absf(velocity.x) > 18.0 else &"idle"
	elif _flying and animation_player.sprite_frames.has_animation(&"fly"):
		next_animation = &"fly"
	elif absf(velocity.x) > 20.0 and animation_player.sprite_frames.has_animation(&"walk"):
		next_animation = &"walk"
	if animation_player.animation != next_animation and animation_player.sprite_frames.has_animation(next_animation):
		animation_player.play(next_animation)


func _patrol_direction() -> float:
	var left_limit: float = maxf(80.0, _home_x - patrol_half_range)
	var right_limit: float = _home_x + patrol_half_range
	if global_position.x < left_limit:
		return 1.0
	if global_position.x > right_limit:
		return -1.0
	if absf(velocity.x) < 8.0:
		return _facing
	return signf(velocity.x)


func _on_hurtbox_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(1)


func take_damage(amount: int = 1) -> void:
	if amount <= 0 or health <= 0 or _defeated:
		return
	health -= amount
	_apply_hit_knockback()
	_flash_token += 1
	var current_token: int = _flash_token
	var flashing: CanvasItem = animation_player as CanvasItem if animation_player != null else sprite as CanvasItem
	flashing.modulate = Color(1.0, 0.45, 0.45)
	if health <= 0:
		await _defeat()
		return
	if animation_player != null and animation_player.sprite_frames.has_animation(&"hurt"):
		animation_player.play(&"hurt")
	await get_tree().create_timer(0.12).timeout
	if is_instance_valid(self) and current_token == _flash_token:
		flashing.modulate = Color.WHITE


func _apply_hit_knockback() -> void:
	var player: Node2D = get_tree().get_first_node_in_group("mike_player") as Node2D
	var knock_dir: float = -_facing
	if player != null:
		knock_dir = signf(global_position.x - player.global_position.x)
		if knock_dir == 0.0:
			knock_dir = -_facing
	velocity.x = knock_dir * 360.0
	velocity.y = -240.0
	_knockback_time = 0.42
	_fall_stun = 0.72
	_facing = knock_dir


func _check_stage_fall() -> void:
	var death_y: float = _stage_death_y()
	if death_y <= 0.0 or global_position.y <= death_y:
		return
	health = 0
	_defeat()


func _stage_death_y() -> float:
	var host: Node = get_parent()
	if host == null:
		return -1.0
	var death_value: Variant = host.get("_death_y")
	if death_value == null:
		return -1.0
	return float(death_value)


func _drop_hidden_collectible() -> void:
	if not has_meta("drops_collectible"):
		return
	var host: Node = get_parent()
	if host == null:
		return
	var pickup: Area2D = MikeCollectibleScript.new() as Area2D
	var sword_index: int = int(get_meta("drops_collectible"))
	pickup.name = "EnemyCollectible_%d" % sword_index
	if pickup.has_method("setup"):
		pickup.setup(sword_index)
	var drop_at: Vector2 = _safe_drop_at
	if drop_at == Vector2.ZERO:
		drop_at = global_position
	if has_meta("drops_collectible_at") and drop_at == Vector2.ZERO:
		drop_at = get_meta("drops_collectible_at") as Vector2
	drop_at += Vector2(0.0, -28.0)
	var death_y: float = _stage_death_y()
	if death_y > 0.0 and drop_at.y > death_y - 40.0:
		if has_meta("drops_collectible_at"):
			drop_at = (get_meta("drops_collectible_at") as Vector2) + Vector2(0.0, -28.0)
		else:
			drop_at.y = death_y - 72.0
	pickup.position = drop_at
	host.add_child.call_deferred(pickup)


func _defeat() -> void:
	if _defeated:
		return
	_defeated = true
	health = 0
	set_physics_process(false)
	hurtbox.set_deferred("monitoring", false)
	var score_manager: Node = get_node_or_null("/root/ScoreManager")
	if score_manager != null and score_manager.has_method("add_mike_enemy_kill"):
		score_manager.add_mike_enemy_kill()
	get_node("/root/EventBus").enemy_killed.emit()
	get_node("/root/VfxManager").spawn("death_poof", global_position)
	_drop_hidden_collectible()
	if animation_player != null and animation_player.sprite_frames.has_animation(&"death"):
		animation_player.play(&"death")
		await animation_player.animation_finished
	elif animation_player != null and animation_player.sprite_frames.has_animation(&"burst"):
		animation_player.play(&"burst")
		await animation_player.animation_finished
	queue_free()
