extends CharacterBody2D

const SPEED := 220.0
const JUMP_FORCE := -520.0
const GRAVITY := 900.0
const ATTACK_LUNGE := 380.0
const ATTACK_DURATION := 0.5
const MAX_JUMPS := 2
const RANGED_COOLDOWN := 0.6
const JUSTICE_RANGED_COOLDOWN := 0.12
const JUSTICE_DURATION := 10.0
const ANOINTED_DURATION := 10.0
const ANOINTED_MODE_NAME := "Anointed Mode"
const JUSTICE_MODE_NAME := "Justice Mode"
const ETERNAL_JUSTICE_NAME := "Eternal Justice"
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_projectile.tscn")
const JusticeAoeScript: Script = preload("res://scenes/levels/Michael/justice_aoe.gd")

@export var max_health := 5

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
var justice_mode := false
var justice_timer := 0.0
var eternal_justice := false
var original_frames: SpriteFrames = null
var base_frames: SpriteFrames = null
var powerup_frames: SpriteFrames = null
var justice_frames: SpriteFrames = null
var is_dead := false
const WHITE_LION_FRAMES: SpriteFrames = preload("res://assets/characters/frames/WhiteLion.tres")
const WHITE_LION_ATTACK_FRAMES: SpriteFrames = preload("res://assets/characters/frames/white_lion_attack.tres")
const BLACK_LION_FRAMES: SpriteFrames = preload("res://assets/characters/frames/BlackLion.tres")

var anointed_mode: bool:
	get:
		return star_power
	set(value):
		star_power = value

var gameover_scene := preload("res://scenes/UI/gameover.tscn")
var gameover_instance: CanvasLayer = null
var climbing := false
var _ladder: Area2D = null
const CLIMB_SPEED := 168.0


func _ready() -> void:
	add_to_group("mike_player")
	floor_snap_length = 8.0
	health = max_health
	original_frames = anim.sprite_frames
	base_frames = original_frames
	powerup_frames = WHITE_LION_FRAMES.duplicate(true) as SpriteFrames
	justice_frames = BLACK_LION_FRAMES.duplicate(true) as SpriteFrames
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

	_refresh_ladder()
	if climbing:
		_climb_physics(delta)
	else:
		velocity.y += GRAVITY * delta
		if is_on_floor():
			jumps_used = 0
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
	if ranged_cooldown_left > 0.0:
		ranged_cooldown_left = maxf(0.0, ranged_cooldown_left - delta)

	if _wants_projectile() and ranged_cooldown_left <= 0.0:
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
	_try_open_hidden_doors()
	# Collect nearby Anointed stars and Justice swords
	for star in get_tree().get_nodes_in_group("star_powerup"):
		if is_instance_valid(star) and star is Node2D:
			if global_position.distance_to((star as Node2D).global_position) < 40.0:
				if star.has_method("collect"):
					star.collect(self)
				else:
					activate_star_power()
					star.queue_free()
	for justice_item in get_tree().get_nodes_in_group("justice_powerup"):
		if is_instance_valid(justice_item) and justice_item is Node2D:
			if global_position.distance_to((justice_item as Node2D).global_position) < 40.0:
				if justice_item.has_method("collect"):
					justice_item.collect(self)
	for collectible in get_tree().get_nodes_in_group("mike_collectibles"):
		if is_instance_valid(collectible) and collectible is Node2D:
			if global_position.distance_to((collectible as Node2D).global_position) < 42.0:
				if collectible.has_method("collect"):
					collectible.collect(self)
	for heart in get_tree().get_nodes_in_group("mike_hearts"):
		if is_instance_valid(heart) and heart is Node2D:
			if global_position.distance_to((heart as Node2D).global_position) < 40.0:
				if heart.has_method("collect"):
					heart.collect(self)
	if is_on_floor():
		jumps_used = 0
	update_animation()
	handle_invincibility(delta)


func _wants_projectile() -> bool:
	var tapped: bool = _mobile_action_just_pressed("projectile") or _mobile_action_just_pressed("duck") or (InputMap.has_action("projectile") and Input.is_action_just_pressed("projectile")) or Input.is_action_just_pressed("duck")
	if tapped:
		return true
	if not justice_mode:
		return false
	return _mobile_action_pressed("projectile") or _mobile_action_pressed("duck") or (InputMap.has_action("projectile") and Input.is_action_pressed("projectile")) or Input.is_action_pressed("duck")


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
	ranged_cooldown_left = JUSTICE_RANGED_COOLDOWN if justice_mode else RANGED_COOLDOWN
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
	elif justice_mode and justice_frames != null:
		anim.sprite_frames = justice_frames
	if anim.sprite_frames != null and anim.sprite_frames.has_animation(&"attack"):
		anim.play(&"attack")
	attack_hitbox.monitoring = true
	_try_open_hidden_doors()
	if justice_mode:
		_emanate_justice_aoe()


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
	invincible = true
	invincible_timer = 1.0
	anim.modulate = Color(1.0, 0.35, 0.35)

	if health <= 0:
		die()


func handle_invincibility(delta: float) -> void:
	if star_power:
		star_timer -= delta
		if star_timer <= 0.0:
			_end_anointed_mode()
		return
	if justice_mode:
		if eternal_justice:
			return
		justice_timer -= delta
		if justice_timer <= 0.0:
			_end_justice_mode()
		return
	if not invincible:
		return

	invincible_timer -= delta
	if invincible_timer <= 0.0:
		invincible = false
		anim.modulate = Color.WHITE


func activate_star_power() -> void:
	activate_anointed_mode()


func activate_anointed_mode() -> void:
	if eternal_justice:
		justice_mode = false
	else:
		_end_justice_mode()
	star_power = true
	star_timer = ANOINTED_DURATION
	anim.material = null
	if powerup_frames != null:
		anim.sprite_frames = powerup_frames
		anim.play(&"walk")
	get_node("/root/AudioManager").play_sfx("pickup")


func activate_justice_mode() -> void:
	_end_anointed_mode()
	if eternal_justice:
		_apply_justice_form(false)
		return
	_apply_justice_form(true)
	justice_timer = JUSTICE_DURATION
	get_node("/root/AudioManager").play_sfx("pickup")


func activate_eternal_justice() -> void:
	eternal_justice = true
	_end_anointed_mode()
	_apply_justice_form(false)


func _apply_justice_form(reset_timer: bool) -> void:
	justice_mode = true
	if reset_timer:
		justice_timer = JUSTICE_DURATION
	elif eternal_justice:
		justice_timer = 99999.0
	anim.material = null
	if justice_frames != null:
		anim.sprite_frames = justice_frames
		anim.play(&"walk")


func _end_anointed_mode() -> void:
	if not star_power:
		return
	star_power = false
	star_timer = 0.0
	if eternal_justice:
		_apply_justice_form(false)
		return
	if not justice_mode and base_frames != null:
		anim.sprite_frames = base_frames
	if not justice_mode:
		anim.material = null
		anim.modulate = Color.WHITE


func _end_justice_mode() -> void:
	if eternal_justice:
		return
	if not justice_mode:
		return
	justice_mode = false
	justice_timer = 0.0
	if not star_power and base_frames != null:
		anim.sprite_frames = base_frames
	if not star_power:
		anim.material = null
		anim.modulate = Color.WHITE


func _emanate_justice_aoe() -> void:
	var aoe: Node2D = JusticeAoeScript.new() as Node2D
	aoe.name = "JusticeAoe"
	var game_root: Node = get_tree().current_scene
	if game_root == null:
		game_root = get_parent()
	if game_root == null:
		aoe.free()
		return
	game_root.add_child(aoe)
	aoe.global_position = global_position
	if aoe.has_method("strike"):
		aoe.strike()

func die() -> void:
	if _game_manager.has_method("consume_mike_extra_life") and _game_manager.consume_mike_extra_life():
		is_dead = false
		health = max_health
		velocity = Vector2.ZERO
		invincible = true
		invincible_timer = 1.6
		global_position = _respawn_point()
		_game_manager.set_health(health, max_health)
		_game_manager.set_stat("Lives", int(_game_manager.mike_extra_lives))
		get_node("/root/AudioManager").play_sfx("pickup")
		get_node("/root/VfxManager").spawn("pickup_burst", global_position)
		return
	is_dead = true
	velocity = Vector2.ZERO
	get_node("/root/AudioManager").play_sfx("death")
	get_node("/root/VfxManager").spawn("death_poof", global_position)
	_game_manager.end_run("mike", _game_manager.get_score())
	_game_manager.show_game_over()
	gameover_instance = gameover_scene.instantiate()
	var host: Node = get_tree().current_scene
	if host == null:
		host = get_parent()
	if host != null:
		host.add_child(gameover_instance)


func _try_open_hidden_doors() -> void:
	if not attacking:
		return
	for door in get_tree().get_nodes_in_group("mike_hidden_doors"):
		if is_instance_valid(door) and door.has_method("try_open_from_attack"):
			door.try_open_from_attack(self)


func apply_boost(force: float) -> void:
	if is_dead:
		return
	climbing = false
	_ladder = null
	velocity.y = force
	jumps_used = 1
	get_node("/root/VfxManager").spawn("landing_dust", global_position)


func _respawn_point() -> Vector2:
	var host: Node = get_parent()
	if host != null and host.has_method("mike_respawn_point"):
		return host.mike_respawn_point()
	return Vector2(160.0, 500.0)


func _wants_climb_up() -> bool:
	return Input.is_action_pressed("move_up") or Input.is_action_pressed("ui_up") or _mobile_action_pressed("move_up")


func _wants_climb_down() -> bool:
	return Input.is_action_pressed("move_down") or Input.is_action_pressed("ui_down") or _mobile_action_pressed("move_down")


func _refresh_ladder() -> void:
	_ladder = null
	for ladder in get_tree().get_nodes_in_group("mike_ladders"):
		if is_instance_valid(ladder) and ladder is Area2D and (ladder as Area2D).overlaps_body(self):
			_ladder = ladder as Area2D
			break
	if _ladder == null:
		climbing = false
		return
	if not climbing and (_wants_climb_up() or _wants_climb_down()):
		climbing = true
		jumps_used = 0


func _climb_physics(_delta: float) -> void:
	if _ladder == null:
		climbing = false
		return
	if Input.is_action_just_pressed("jump") or _mobile_action_just_pressed("jump"):
		climbing = false
		velocity.y = JUMP_FORCE
		jumps_used = 1
		get_node("/root/AudioManager").play_sfx("jump")
		return
	var climb_axis: float = 0.0
	if _wants_climb_up():
		climb_axis -= 1.0
	if _wants_climb_down():
		climb_axis += 1.0
	velocity.y = climb_axis * CLIMB_SPEED
	var movement_axis: float = Input.get_axis("move_left", "move_right")
	velocity.x = movement_axis * SPEED * 0.45
	if _ladder.has_method("climb_center_x"):
		global_position.x = move_toward(global_position.x, float(_ladder.climb_center_x()), 10.0)
	if _ladder.has_method("climb_top_y") and global_position.y <= float(_ladder.climb_top_y()) + 28.0 and climb_axis < 0.0:
		climbing = false
		global_position.y = float(_ladder.climb_top_y()) - 36.0
		velocity = Vector2.ZERO
		jumps_used = 0
	if not is_zero_approx(movement_axis):
		last_facing = signf(movement_axis)
		anim.flip_h = last_facing > 0.0


func current_mode_name() -> String:
	if star_power:
		return ANOINTED_MODE_NAME
	if justice_mode and eternal_justice:
		return ETERNAL_JUSTICE_NAME
	if justice_mode:
		return JUSTICE_MODE_NAME
	return ""


func current_mode_time_left() -> float:
	if star_power:
		return star_timer
	if justice_mode and eternal_justice:
		return 99999.0
	if justice_mode:
		return justice_timer
	return 0.0


func current_mode_display() -> String:
	var mode_name: String = current_mode_name()
	if mode_name.is_empty():
		return ""
	if eternal_justice and justice_mode and not star_power:
		return "ETERNAL JUSTICE"
	var short_name: String = "ANOINTED" if star_power else "JUSTICE"
	return "%s  %d" % [short_name, maxi(1, ceili(current_mode_time_left()))]


func update_animation() -> void:
	if star_power and powerup_frames != null:
		anim.sprite_frames = powerup_frames
	elif justice_mode and justice_frames != null:
		anim.sprite_frames = justice_frames
	if attacking:
		if star_power:
			_ensure_powerup_attack_animation()
			if powerup_frames != null:
				anim.sprite_frames = powerup_frames
		elif justice_mode and justice_frames != null:
			anim.sprite_frames = justice_frames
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
