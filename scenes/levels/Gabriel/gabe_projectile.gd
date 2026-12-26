extends Area2D

@export var speed: float = 560.0
var direction: float = 1.0


func _ready() -> void:
	add_to_group("gabe_projectiles")
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


func _process(delta: float) -> void:
	position.x += direction * speed * delta
	if position.x < -80.0 or position.x > 1360.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	_hit_target(body)


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("gabe_demons"):
		_hit_target(area)
	elif area.has_method("destroy_by_projectile"):
		_hit_target(area)


func _hit_target(target: Node) -> void:
	if target.is_in_group("gabe_projectiles"):
		return
	var game: Node = get_tree().get_first_node_in_group("gabe_game")
	if target.is_in_group("gabe_demons") and target.has_method("take_projectile_hit"):
		target.take_projectile_hit()
		if game != null and game.has_method("record_shot_hit"):
			game.record_shot_hit()
		queue_free()
	elif target.has_method("destroy_by_projectile"):
		target.destroy_by_projectile()
		if game != null and game.has_method("record_shot_hit"):
			game.record_shot_hit()
		queue_free()
