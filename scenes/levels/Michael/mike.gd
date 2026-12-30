extends CharacterBody2D

const SPEED := 220.0
const JUMP_FORCE := -520.0
const GRAVITY := 900.0
const ATTACK_LUNGE := 380.0
const ATTACK_DURATION := 0.5
const MAX_JUMPS := 2
const RANGED_COOLDOWN := 0.6
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_projectile.tscn")

@export var max_health := 5

const HitFlashEffect := preload("res://scripts/hit_flash.gd")

@onready var _game_manager: Node = get_node("/root/GameManager")
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_hitbox_shape: CollisionShape2D = $AttackHitbox/CollisionShape2D

const ATTACK_HITBOX_OFFSET_X := 36.0

var health: int = max_health
var attacking: bool = false
var attack_timer: float = 0.0
var jumps_used: int = 0
var ranged_cooldown_left: float = 0.0
var last_facing: float = 1.0
var invincible := false
var invincible_timer := 0.0
var star_power := false
var star_timer := 0.0
var original_frames: SpriteFrames = null
var base_frames: SpriteFrames = null
var powerup_frames: SpriteFrames = null
var is_dead := false
const WHITE_LION_FRAMES: SpriteFrames = preload("res://assets/characters/frames/WhiteLion.tres")
const WHITE_LION_ATTACK_FRAMES: SpriteFrames = preload("res://assets/characters/frames/white_lion_attack.tres")

var gameover_scene := preload("res://scenes/UI/gameover.tscn")
var gameover_instance: CanvasLayer = null


func _ready() -> void:
	add_to_group("mike_player")
	health = max_health
	original_frames = anim.sprite_frames
	base_frames = original_frames
	powerup_frames = WHITE_LION_FRAMES.duplicate(true) as SpriteFrames
	_ensure_powerup_attack_animation()
	attack_hitbox.monitoring = false
	_game_manager.set_health(health, max_health)


func _mobile_action_pressed(action_name: String) -> bool:
	var controls: Node = get_tree().get_first_node_in_group("mobile_game_controls")
	return controls != null and controls.has_method("is_action_pressed") and controls.is_action_pressed(action_name)


func _mobile_action_just_pressed(action_name: String) -> bool:
	var controls: Node = get_tree().get_first_node_in_group("mobile_game_controls")
	return controls != null and controls.has_method("is_action_just_pressed") and controls.is_action_just_pressed(action_name)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if Input.is_action_just_pressed("pause"):
		_game_manager.show_game_over()
		gameover_instance = gameover_scene.instantiate()
		gameover_instance.set_paused_menu(true)
		get_tree().current_scene.add_child(gameover_instance)
		return

	velocity.y += GRAVITY * delta
	if is_on_floor():
		jumps_used = 0
	if ranged_cooldown_left > 0.0:
		ranged_cooldown_left = maxf(0.0, ranged_cooldown_left - delta)

	if not attacking:
		var movement_axis: float = Input.get_axis("move_left", "move_right")
		if not is_zero_approx(movement_axis):
			last_facing = signf(movement_axis)
			anim.flip_h = last_facing > 0.0
		velocity.x = movement_axis * SPEED

	if (Input.is_action_just_pressed("jump") or _mobile_action_just_pressed("jump")) and not attacking and jumps_used < MAX_JUMPS:
		velocity.y = JUMP_FORCE
		jumps_used += 1
		get_node("/root/AudioManager").play_sfx("jump")
		get_node("/root/VfxManager").spawn("landing_dust", global_position)

	if (_mobile_action_just_pressed("projectile") or _mobile_action_just_pressed("duck") or (InputMap.has_action("projectile") and Input.is_action_just_pressed("projectile")) or Input.is_action_just_pressed("duck")) and ranged_cooldown_left <= 0.0:
		fire_projectile()
	elif (Input.is_action_just_pressed("attack") or _mobile_action_just_pressed("attack")) and not attacking:
		start_attack()

	if attacking:
		attack_timer -= delta
		if attack_timer <= 0.0:
			end_attack()

	move_and_slide()
	if is_on_ceiling():
		for i in get_slide_collision_count():
			var col := get_slide_collision(i)
			if col.get_collider() != null and col.get_collider().has_method("bump"):
				col.get_collider().bump()
	# Collect nearby stars
	for star in get_tree().get_nodes_in_group("star_powerup"):
		if is_instance_valid(star) and star is Node2D:
			if global_position.distance_to((star as Node2D).global_position) < 40.0:
				if star.has_method("collect"):
					star.collect(self)
				else:
					activate_star_power()
					star.queue_free()
	if is_on_floor():
		jumps_used = 0
	update_animation()
	handle_invincibility(delta)


func fire_projectile() -> void:
	var projectile: Area2D = PROJECTILE_SCENE.instantiate()
	var direction: float = last_facing
	projectile.direction = direction
	var game_root: Node = get_tree().current_scene
	if game_root == null:
		game_root = get_parent()
	if game_root == null:
		projectile.free()
		return
	game_root.add_child(projectile)
	projectile.global_position = global_position + Vector2(direction * 34.0, -8.0)
	ranged_cooldown_left = RANGED_COOLDOWN
	var audio_manager: Node = get_node_or_null("/root/AudioManager")
	if audio_manager != null:
		audio_manager.play_sfx("pickup")


func _ensure_powerup_attack_animation() -> void:
	if powerup_frames == null or WHITE_LION_ATTACK_FRAMES == null:
		return
	if powerup_frames.has_animation(&"attack") and powerup_frames.get_frame_count(&"attack") == WHITE_LION_ATTACK_FRAMES.get_frame_count(&"attack"):
		var current_frame: AtlasTexture = powerup_frames.get_frame_texture(&"attack", 0) as AtlasTexture
		var expected_frame: AtlasTexture = WHITE_LION_ATTACK_FRAMES.get_frame_texture(&"attack", 0) as AtlasTexture
		if current_frame != null and expected_frame != null and current_frame.region == expected_frame.region:
			return
	if powerup_frames.has_animation(&"attack"):
		powerup_frames.remove_animation(&"attack")
	powerup_frames.add_animation(&"attack")
	powerup_frames.set_animation_loop(&"attack", false)
	powerup_frames.set_animation_speed(&"attack", WHITE_LION_ATTACK_FRAMES.get_animation_speed(&"attack"))
	for frame_index: int in range(WHITE_LION_ATTACK_FRAMES.get_frame_count(&"attack")):
		powerup_frames.add_frame(&"attack", WHITE_LION_ATTACK_FRAMES.get_frame_texture(&"attack", frame_index))


func start_attack() -> void:
	attacking = true
	attack_timer = ATTACK_DURATION
	var attack_dir: float = last_facing
	velocity.x = attack_dir * ATTACK_LUNGE
	attack_hitbox_shape.position.x = ATTACK_HITBOX_OFFSET_X * attack_dir

	if star_power and powerup_frames != null:
		_ensure_powerup_attack_animation()
		anim.sprite_frames = powerup_frames
	if anim.sprite_frames != null and anim.sprite_frames.has_animation(&"attack"):
		anim.play(&"attack")
	attack_hitbox.monitoring = true


func end_attack() -> void:
	attacking = false
	attack_hitbox.monitoring = false
	velocity.x = 0.0


func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(1)
		get_node("/root/ScoreManager").add_mike_combo_hit()


func heal(amount: int = 1) -> void:
	if is_dead or amount <= 0 or health >= max_health:
		return
	health = mini(max_health, health + amount)
	_game_manager.set_health(health, max_health)
	get_node("/root/AudioManager").play_sfx("pickup")
	get_node("/root/VfxManager").spawn("pickup_burst", global_position)


func take_damage(amount := 1) -> void:
	if is_dead or invincible or star_power:
		return

	health -= amount
	_game_manager.set_health(health, max_health)
	get_node("/root/EventBus").player_damaged.emit(amount)
	get_node("/root/VfxManager").spawn("hit_spark", global_position)
	HitFlashEffect.flash(anim)
	invincible = true
	invincible_timer = 1.0
	anim.modulate = Color(1.0, 0.35, 0.35)

	if health <= 0:
		die()


func handle_invincibility(delta: float) -> void:
	if star_power:
		star_timer -= delta
		if star_timer <= 0.0:
			star_power = false
			if base_frames != null:
				anim.sprite_frames = base_frames
			anim.modulate = Color.WHITE
		return
	if not invincible:
		return

	invincible_timer -= delta
	if invincible_timer <= 0.0:
		invincible = false
		anim.modulate = Color.WHITE


func activate_star_power() -> void:
	star_power = true
	star_timer = 10.0
	if powerup_frames != null:
		anim.sprite_frames = powerup_frames
		anim.play(&"walk")
	get_node("/root/AudioManager").play_sfx("pickup")

func die() -> void:
	is_dead = true
	velocity = Vector2.ZERO
	get_node("/root/AudioManager").play_sfx("death")
	get_node("/root/VfxManager").spawn("death_poof", global_position)
	_game_manager.end_run("mike", _game_manager.get_score())
	_game_manager.show_game_over()
	gameover_instance = gameover_scene.instantiate()
	get_tree().current_scene.add_child(gameover_instance)


func update_animation() -> void:
	if attacking:
		if star_power:
			_ensure_powerup_attack_animation()
			if powerup_frames != null:
				anim.sprite_frames = powerup_frames
		if anim.sprite_frames != null and anim.sprite_frames.has_animation(&"attack") and anim.animation != &"attack":
			anim.play(&"attack")
		return

	if not is_on_floor():
		if anim.sprite_frames.has_animation("jump"):
			anim.play("jump")
	elif absf(velocity.x) > 10.0:
		if anim.sprite_frames.has_animation("walk"):
			anim.play("walk")
			anim.flip_h = velocity.x > 0.0
	else:
		if anim.sprite_frames.has_animation("idle"):
			anim.play("idle")
	if anim.sprite_frames != null and anim.sprite_frames.has_animation(anim.animation):
		anim.speed_scale = clampf(absf(velocity.x) / SPEED, 0.75, 1.4) if anim.animation == &"walk" else 1.0
