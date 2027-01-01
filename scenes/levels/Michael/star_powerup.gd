extends Area2D

const STAR_TEXTURE: Texture2D = preload("res://assets/obstacles/Star.png")
const FRAME_SIZE: int = 32
const FRAME_COUNT: int = 13
const GRAVITY: float = 980.0
const BOUNCE_SPEED: float = -340.0
const MOVE_SPEED: float = 128.0
const STAR_RADIUS: float = 16.0

var velocity: Vector2 = Vector2(MOVE_SPEED, -220.0)
var _sprite: AnimatedSprite2D
var _collected: bool = false


func _ready() -> void:
	add_to_group("star_powerup")
	collision_layer = 0
	collision_mask = 1
	monitoring = false
	z_index = 6
	var collision := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = STAR_RADIUS
	collision.shape = shape
	collision.disabled = true
	add_child(collision)
	collision.set_deferred("disabled", false)
	set_deferred("monitoring", true)
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "StarSprite"
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.sprite_frames = _build_frames()
	_sprite.play(&"spin")
	add_child(_sprite)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	velocity.y += GRAVITY * delta
	global_position += velocity * delta
	if global_position.y < 40.0:
		global_position.y = 40.0
		velocity.y = absf(velocity.y)
	_bounce_off_world()
	if global_position.y > 780.0:
		queue_free()


func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.add_animation(&"spin")
	frames.set_animation_speed(&"spin", 14.0)
	frames.set_animation_loop(&"spin", true)
	for frame_index: int in range(FRAME_COUNT):
		var atlas := AtlasTexture.new()
		atlas.atlas = STAR_TEXTURE
		atlas.region = Rect2(frame_index * FRAME_SIZE, 0, FRAME_SIZE, FRAME_SIZE)
		frames.add_frame(&"spin", atlas)
	return frames


func _bounce_off_world() -> void:
	var world: World2D = get_world_2d()
	if world == null:
		return
	var space: PhysicsDirectSpaceState2D = world.direct_space_state
	if space == null:
		return
	if velocity.y > 0.0:
		var floor_query := PhysicsRayQueryParameters2D.create(
			global_position,
			global_position + Vector2(0.0, STAR_RADIUS + 4.0)
		)
		floor_query.collision_mask = 1
		var floor_hit: Dictionary = space.intersect_ray(floor_query)
		if not floor_hit.is_empty():
			global_position.y = float(floor_hit.position.y) - STAR_RADIUS
			velocity.y = BOUNCE_SPEED
	var wall_query := PhysicsRayQueryParameters2D.create(
		global_position,
		global_position + Vector2(signf(velocity.x) * (STAR_RADIUS + 4.0), 0.0)
	)
	wall_query.collision_mask = 1
	var wall_hit: Dictionary = space.intersect_ray(wall_query)
	if not wall_hit.is_empty():
		velocity.x *= -1.0


func collect(body: Node2D) -> void:
	if _collected or body == null or not body.has_method("activate_star_power"):
		return
	_collected = true
	body.activate_star_power()
	var score_manager: Node = get_node_or_null("/root/ScoreManager")
	if score_manager != null:
		score_manager.add_mike_star_powerup()
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	collect(body)
