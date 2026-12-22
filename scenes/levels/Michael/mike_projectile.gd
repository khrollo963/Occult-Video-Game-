extends Area2D

const SPEED: float = 620.0
const LIFETIME: float = 1.4

var direction: float = 1.0
var _age: float = 0.0
var _hit_targets: Array[int] = []


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	add_to_group("mike_projectiles")


func _physics_process(delta: float) -> void:
	_age += delta
	position.x += direction * SPEED * delta
	if _age >= LIFETIME:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if not body.has_method("take_damage"):
		return
	var target_id: int = body.get_instance_id()
	if target_id in _hit_targets:
		return
	_hit_targets.append(target_id)
	body.take_damage(1)
	var score_manager: Node = get_node_or_null("/root/ScoreManager")
	if score_manager != null:
		score_manager.add_mike_ranged_hit()
