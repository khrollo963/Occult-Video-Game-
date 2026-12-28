extends Area2D

@export var speed: float = 560.0
@export var homing_turn_rate: float = 8.0
var direction: float = 1.0
var homing: bool = false
var damage: int = 1
var _velocity: Vector2 = Vector2.ZERO


func _ready() -> void:
	add_to_group("gabe_projectiles")
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


func _process(delta: float) -> void:
	if _velocity == Vector2.ZERO:
		_velocity = Vector2(direction * speed, 0.0)
	if homing:
		var target: Node2D = _nearest_scorpion_or_demon()
		if target != null:
			var desired: Vector2 = (target.global_position - global_position).normalized() * speed
			_velocity = _velocity.lerp(desired, clampf(homing_turn_rate * delta, 0.0, 1.0)).normalized() * speed
	position += _velocity * delta
	if position.x < -80.0 or position.x > 1360.0 or position.y < -80.0 or position.y > 800.0:
		queue_free()


func _nearest_scorpion_or_demon() -> Node2D:
	if not is_inside_tree():
		return null
	var nearest: Node2D = null
	var nearest_distance: float = INF
	for group_name: String in ["gabe_scorpions", "gabe_demons"]:
		for target: Node in get_tree().get_nodes_in_group(group_name):
			if target is Node2D:
				var distance: float = global_position.distance_squared_to((target as Node2D).global_position)
				if distance < nearest_distance:
					nearest = target as Node2D
					nearest_distance = distance
	return nearest


func _on_body_entered(body: Node2D) -> void:
	_hit_target(body)


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("gabe_demons") or area.is_in_group("gabe_scorpions"):
		_hit_target(area)
	elif area.has_method("destroy_by_projectile"):
		area.destroy_by_projectile()
		queue_free()


func _hit_target(target: Node) -> void:
	if target.is_in_group("gabe_projectiles"):
		return
	var game: Node = get_tree().get_first_node_in_group("gabe_game")
	if (target.is_in_group("gabe_demons") or target.is_in_group("gabe_scorpions")) and target.has_method("take_projectile_hit"): 
		for hit_index: int in range(damage):
			target.take_projectile_hit()
		if game != null and game.has_method("record_shot_hit"):
			game.record_shot_hit()
		queue_free()
	elif target.has_method("destroy_by_projectile"):
		target.destroy_by_projectile()
		if game != null and game.has_method("record_shot_hit"):
			game.record_shot_hit()
		queue_free()
