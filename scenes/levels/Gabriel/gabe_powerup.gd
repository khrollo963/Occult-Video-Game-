extends Area2D

@export_enum("clock", "fire", "attract") var powerup_type: String = "clock"
@export var move_speed: float = 190.0
@onready var sprite: Sprite2D = $Sprite2D

var _resolved: bool = false


func _ready() -> void:
	add_to_group("gabe_powerups")
	body_entered.connect(_on_body_entered)
	if powerup_type == "fire":
		var pickup_shape: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
		if pickup_shape != null and pickup_shape.shape is CircleShape2D:
			var phoenix_shape: CircleShape2D = (pickup_shape.shape as CircleShape2D).duplicate() as CircleShape2D
			phoenix_shape.radius = 12.0
			pickup_shape.shape = phoenix_shape
	var game: Node = get_tree().get_first_node_in_group("gabe_game")
	if game != null and game.has_method("setup_powerup_visual"):
		game.setup_powerup_visual(self)


func _process(delta: float) -> void:
	position.x -= move_speed * delta
	if position.x < -80.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _resolved or not body.is_in_group("gabe_player"):
		return
	_resolved = true
	var game: Node = get_tree().get_first_node_in_group("gabe_game")
	if game != null:
		if game.has_method("record_powerup_collected"):
			game.record_powerup_collected()
		if powerup_type == "clock" and game.has_method("activate_clock_powerup"):
			game.activate_clock_powerup()
		elif powerup_type == "fire" and game.has_method("collect_phoenix_powerup"):
			game.collect_phoenix_powerup()
		elif powerup_type == "attract" and game.has_method("activate_attract_powerup"):
			game.activate_attract_powerup()
	queue_free()
