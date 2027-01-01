extends Area2D

var direction: float = 1.0
var speed: float = 280.0
var lifetime: float = 1.6
var shot_color: Color = Color(1.0, 0.82, 0.28)
var drift_y: float = 0.0
var hit_radius: float = 10.0
var _age: float = 0.0


func setup(shot_direction: float, color: Color, shot_speed: float = 280.0, shot_drift: float = 0.0, radius: float = 10.0) -> void:
	direction = shot_direction
	shot_color = color
	speed = shot_speed
	drift_y = shot_drift
	hit_radius = radius


func _ready() -> void:
	add_to_group("mike_enemy_shots")
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	z_index = 5
	var glow := Polygon2D.new()
	glow.polygon = PackedVector2Array([
		Vector2(-10, 0), Vector2(-4, -6), Vector2(10, 0), Vector2(-4, 6)
	])
	glow.color = shot_color
	add_child(glow)
	var core := Polygon2D.new()
	core.polygon = PackedVector2Array([
		Vector2(-5, 0), Vector2(-1, -3), Vector2(6, 0), Vector2(-1, 3)
	])
	core.color = Color(1.0, 0.96, 0.82)
	add_child(core)
	var shape := CircleShape2D.new()
	shape.radius = hit_radius
	var hitbox := CollisionShape2D.new()
	hitbox.shape = shape
	add_child(hitbox)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	_age += delta
	position.x += direction * speed * delta
	position.y += drift_y * delta
	if _age >= lifetime:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage") and body.is_in_group("mike_player"):
		body.take_damage(1)
		queue_free()
