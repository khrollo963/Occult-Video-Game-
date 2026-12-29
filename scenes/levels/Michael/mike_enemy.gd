extends CharacterBody2D

@export var enemy_type: String = "snake"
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


func _ready() -> void:
	add_to_group("mike_enemies")
	z_index = 4
	_home_x = global_position.x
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
	match enemy_type:
		"snake":
			max_health = 1
			move_speed = 180.0
			behavior_mode = "dash"
			patrol_half_range = 260.0
			var frames: SpriteFrames = SpriteFrames.new()
			frames.add_animation(&"slither")
			frames.set_animation_loop(&"slither", true)
			frames.set_animation_speed(&"slither", 14.0)
			var sheet: Texture2D = preload("res://assets/enemies/snake.png")
			var frame_width: float = float(sheet.get_width()) / 7.0
			var frame_height: float = float(sheet.get_height()) / 2.0
			for frame_index: int in range(7):
				var frame: AtlasTexture = AtlasTexture.new()
				frame.atlas = sheet
				frame.region = Rect2(float(frame_index) * frame_width, 0.0, frame_width, frame_height)
				frames.add_frame(&"slither", frame)
			_create_animated_visual(frames, &"slither", Vector2(0.0, -40.0), Vector2(0.85, 0.85))
		"goblinsmasher":
			max_health = 4
			move_speed = 105.0
			behavior_mode = "heavy"
			patrol_half_range = 280.0
			_setup_goblinsmasher_animations()
			var enemy_shape: RectangleShape2D = RectangleShape2D.new()
			enemy_shape.size = Vector2(104.0, 100.0)
			body_shape.shape = enemy_shape
			body_shape.position = Vector2(0.0, -50.0)
			var weakpoint_shape: RectangleShape2D = RectangleShape2D.new()
			weakpoint_shape.size = Vector2(100.0, 108.0)
			hurt_shape.shape = weakpoint_shape
			hurt_shape.position = Vector2(0.0, -52.0)
			sprite.scale = Vector2(2.4, 2.4)
		"sorcerer":
			max_health = 3
			move_speed = 125.0
			behavior_mode = "blink"
			patrol_half_range = 190.0
			_setup_sorcerer_animation()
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


func _create_animated_visual(frames: SpriteFrames, animation_name: StringName, visual_position: Vector2, visual_scale: Vector2) -> void:
	var animated_sprite: AnimatedSprite2D = AnimatedSprite2D.new()
	animated_sprite.name = "AnimatedSprite2D"
	animated_sprite.position = visual_position
	animated_sprite.scale = visual_scale
	animated_sprite.sprite_frames = frames
	add_child(animated_sprite)
	sprite.visible = false
	animation_player = animated_sprite
	animation_player.play(animation_name)


func _setup_goblinsmasher_animations() -> void:
	var idle_frames: SpriteFrames = SpriteFrames.new()
	idle_frames.add_animation(&"idle")
	idle_frames.set_animation_loop(&"idle", true)
	idle_frames.set_animation_speed(&"idle", 5.0)
	_add_sheet_frames(idle_frames, &"idle", preload("res://assets/enemies/goblinsmasher_idle_outline.png"), 8, Vector2(0.0, -48.0), Vector2(2.5, 2.5))
	idle_frames.add_animation(&"run")
	idle_frames.set_animation_loop(&"run", true)
	idle_frames.set_animation_speed(&"run", 10.0)
	_add_sheet_frames(idle_frames, &"run", preload("res://assets/enemies/goblinsmasher_run_outline.png"), 8, Vector2(0.0, -48.0), Vector2(2.5, 2.5))
	idle_frames.add_animation(&"attack")
	idle_frames.set_animation_loop(&"attack", false)
	idle_frames.set_animation_speed(&"attack", 12.0)
	_add_sheet_frames(idle_frames, &"attack", preload("res://assets/enemies/goblinsmasher_attack_outline.png"), 16, Vector2(0.0, -48.0), Vector2(2.5, 2.5))
	idle_frames.add_animation(&"hurt")
	idle_frames.set_animation_loop(&"hurt", false)
	idle_frames.set_animation_speed(&"hurt", 8.0)
	_add_sheet_frames(idle_frames, &"hurt", preload("res://assets/enemies/goblinsmasher_hurt_outline.png"), 2, Vector2(0.0, -48.0), Vector2(2.5, 2.5))
	idle_frames.add_animation(&"death")
	idle_frames.set_animation_loop(&"death", false)
	idle_frames.set_animation_speed(&"death", 8.0)
	_add_sheet_frames(idle_frames, &"death", preload("res://assets/enemies/goblinsmasher_death_outline.png"), 12, Vector2(0.0, -48.0), Vector2(2.5, 2.5))
	_create_animated_visual(idle_frames, &"idle", Vector2(0.0, -48.0), Vector2(4.0, 4.0))


func _add_sheet_frames(frames: SpriteFrames, animation_name: StringName, texture: Texture2D, frame_count: int, _visual_position: Vector2, _visual_scale: Vector2) -> void:
	var frame_width: float = float(texture.get_width()) / float(frame_count)
	var frame_height: float = float(texture.get_height())
	for frame_index: int in range(frame_count):
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = texture
		frame.region = Rect2(float(frame_index) * frame_width, 0.0, frame_width, frame_height)
		frames.add_frame(animation_name, frame)


func _setup_sorcerer_animation() -> void:
	var frames: SpriteFrames = SpriteFrames.new()
	frames.add_animation(&"cast")
	frames.set_animation_loop(&"cast", true)
	frames.set_animation_speed(&"cast", 15.0)
	var sheet: Texture2D = preload("res://assets/enemies/sorcerer_villain.png")
	var frame_width: float = float(sheet.get_width()) / 10.0
	for frame_index: int in range(10):
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = sheet
		frame.region = Rect2(float(frame_index) * frame_width, 0.0, frame_width, float(sheet.get_height()))
		frames.add_frame(&"cast", frame)
	_create_animated_visual(frames, &"cast", Vector2(0.0, -56.0), Vector2(0.55, 0.55))


func _physics_process(delta: float) -> void:
	if health <= 0:
		return
	_attack_cooldown = maxf(0.0, _attack_cooldown - delta)
	_action_time = maxf(0.0, _action_time - delta)
	_advance_action()
	var player: Node2D = get_tree().get_first_node_in_group("mike_player") as Node2D
	var target_speed: float = _choose_speed(player)
	if _ledge_blocks(target_speed):
		target_speed = 0.0
		velocity.x = 0.0
	else:
		velocity.x = move_toward(velocity.x, target_speed, ACCELERATION * delta)
	velocity.y += GRAVITY * delta
	_update_presentation()
	move_and_slide()
	if is_on_floor():
		velocity.y = 0.0


func _advance_action() -> void:
	if _action == "windup" and _action_time <= 0.0:
		_action = "strike"
		_action_time = 0.26
	elif _action == "strike" and _action_time <= 0.0:
		_action = ""


func _choose_speed(player: Node2D) -> float:
	if _action == "windup":
		return 0.0
	if _action == "strike":
		return _facing * move_speed * 2.35
	var player_delta: Vector2 = Vector2.ZERO
	var chasing: bool = false
	if player != null:
		player_delta = player.global_position - global_position
		var chase_range: float = 640.0 if behavior_mode == "blink" else 820.0
		chasing = player_delta.length() <= chase_range
	var direction: float = signf(player_delta.x) if chasing and absf(player_delta.x) > 8.0 else _patrol_direction()
	if direction == 0.0:
		direction = _facing
	_facing = direction
	if chasing:
		_try_special(player_delta)
	if _action == "windup":
		return 0.0
	if _action == "strike":
		return _facing * move_speed * 2.35
	if behavior_mode == "blink" and chasing and absf(player_delta.x) < 150.0 and absf(player_delta.y) < 90.0:
		return -direction * move_speed
	return direction * move_speed


func _try_special(player_delta: Vector2) -> void:
	if _attack_cooldown > 0.0 or _action != "":
		return
	var aligned: bool = absf(player_delta.y) < 80.0
	match behavior_mode:
		"dash":
			if aligned and absf(player_delta.x) < contact_range:
				_attack_cooldown = 1.15
				_action = "strike"
				_action_time = 0.28
		"heavy":
			if aligned and absf(player_delta.x) < 150.0:
				_attack_cooldown = 1.7
				_action = "windup"
				_action_time = 0.42
				if animation_player != null:
					animation_player.play(&"attack")
		"blink":
			if player_delta.length() < 170.0 and is_on_floor():
				var away: float = -signf(player_delta.x)
				if away == 0.0:
					away = -_facing
				global_position.x = _home_x + away * patrol_half_range * 0.85
				velocity = Vector2.ZERO
				_facing = -away
				_attack_cooldown = 2.2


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
	else:
		sprite.flip_h = _facing < 0.0
	if enemy_type == "goblinsmasher" and animation_player != null:
		if animation_player.animation == &"death":
			return
		if animation_player.animation == &"hurt" and animation_player.is_playing():
			return
		if _action == "windup" or _action == "strike":
			if animation_player.animation != &"attack":
				animation_player.play(&"attack")
			return
		var next_animation: StringName = &"run" if absf(velocity.x) > 20.0 else &"idle"
		if animation_player.animation != next_animation:
			animation_player.play(next_animation)
		return
	if animation_player != null and enemy_type != "goblinsmasher":
		var base_y: float = -56.0 if enemy_type == "sorcerer" else -40.0
		animation_player.position.y = base_y + sin(Time.get_ticks_msec() * 0.006 + float(get_instance_id() % 100) * 0.1) * 2.5


func _patrol_direction() -> float:
	var left_limit: float = maxf(80.0, _home_x - patrol_half_range)
	var right_limit: float = minf(1200.0, _home_x + patrol_half_range)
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
	if amount <= 0 or health <= 0:
		return
	health -= amount
	_flash_token += 1
	var current_token: int = _flash_token
	var flashing: CanvasItem
	if animation_player != null:
		flashing = animation_player as CanvasItem
	else:
		flashing = sprite as CanvasItem
	flashing.modulate = Color(1.0, 0.45, 0.45)
	if health <= 0:
		set_physics_process(false)
		hurtbox.set_deferred("monitoring", false)
		if enemy_type == "goblinsmasher" and animation_player != null:
			animation_player.play("death")
			get_node("/root/EventBus").enemy_killed.emit()
			get_node("/root/VfxManager").spawn("death_poof", global_position)
			await animation_player.animation_finished
			queue_free()
			return
		get_node("/root/EventBus").enemy_killed.emit()
		get_node("/root/VfxManager").spawn("death_poof", global_position)
		queue_free()
		return
	if enemy_type == "goblinsmasher" and animation_player != null:
		animation_player.play("hurt")
	await get_tree().create_timer(0.12).timeout
	if is_instance_valid(self) and current_token == _flash_token:
		flashing.modulate = Color.WHITE
		if enemy_type == "goblinsmasher" and animation_player != null:
			animation_player.play("idle")
