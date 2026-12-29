extends Area2D

@export var speed: float = 260.0
var direction: float = -1.0


func _ready() -> void:
	add_to_group("gabe_demon_projectiles")


func _process(delta: float) -> void:
	position.x += direction * speed * delta
	if position.x < -80.0 or position.x > 1360.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(1)
		queue_free()


func destroy_by_projectile() -> void:
	queue_free()
