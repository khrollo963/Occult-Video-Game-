extends Area2D

@export var speed: float = 700.0
@export var lifetime: float = 6.0
var direction: Vector2 = Vector2.LEFT


func _ready() -> void:
	add_to_group("scorpion_projectiles")
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	direction = direction.normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.LEFT
	rotation = direction.angle()


func _process(delta: float) -> void:
	lifetime -= delta
	position += direction * speed * delta
	if lifetime <= 0.0 or position.x < -100.0 or position.x > 1380.0 or position.y < -100.0 or position.y > 820.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("gabe_player") and body.has_method("take_damage"):
		body.take_damage(1)
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("gabe_projectiles"):
		destroy_by_projectile()


func destroy_by_projectile() -> void:
	set_process(false)
	set_deferred("monitoring", false)
	queue_free()
