extends Area2D

@export var speed := 200.0


func _ready() -> void:
	add_to_group("gabe_triangle_hazards")


func _process(delta: float) -> void:
	position.x -= speed * delta
	var gabe: Node2D = get_tree().get_first_node_in_group("gabe_player") as Node2D
	if gabe != null and _touches_gabe(gabe):
		_on_body_entered(gabe)
	if position.x < -300.0:
		queue_free()


func _touches_gabe(gabe: Node2D) -> bool:
	var hitbox: CollisionShape2D = gabe.get_node_or_null("Hitbox") as CollisionShape2D
	var body_position: Vector2 = gabe.global_position + (hitbox.position if hitbox != null else Vector2.ZERO)
	var box_half: Vector2 = (hitbox.shape as RectangleShape2D).size * 0.5 if hitbox != null and hitbox.shape is RectangleShape2D else Vector2(32.0, 52.0)
	var own_shape: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	var obstacle_half: Vector2 = (own_shape.shape as RectangleShape2D).size * 0.5 if own_shape != null and own_shape.shape is RectangleShape2D else Vector2(12.0, 24.0)
	return absf(global_position.x - body_position.x) <= box_half.x + obstacle_half.x and absf(global_position.y - body_position.y) <= box_half.y + obstacle_half.y


func destroy_by_projectile() -> void:
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(1)
		queue_free()
