extends Area2D

@export var heal_amount: int = 1
@onready var sprite: Sprite2D = $Sprite2D

var bob_time: float = 0.0
var _base_y: float = 0.0


func _ready() -> void:
	add_to_group("raph_chalices")
	_base_y = position.y


func _process(delta: float) -> void:
	bob_time += delta
	position.y = _base_y + sin(bob_time * 2.4) * 5.0


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("heal"):
		body.heal(heal_amount)
		queue_free()
