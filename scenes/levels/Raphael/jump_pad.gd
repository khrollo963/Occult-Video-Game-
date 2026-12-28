extends StaticBody2D

@onready var visual: Polygon2D = $Glow
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var _pad_cooldown: bool = false


func _ready() -> void:
	add_to_group("raph_jump_pad")
	collision_shape.one_way_collision = true


func bounce_player(player: CharacterBody2D) -> void:
	if _pad_cooldown:
		return
	_pad_cooldown = true
	player.activate_jump_pad()
	player.velocity.y = -1120.0
	visual.color = Color(0.8, 0.95, 1.0, 0.35)
	var game: Node = get_tree().get_first_node_in_group("raph_game")
	if game != null and game.has_method("play_jump_pad_effect"):
		game.play_jump_pad_effect(global_position)
	await get_tree().create_timer(0.8).timeout
	visual.color = Color(0.35, 0.95, 1.0, 1.0)
	_pad_cooldown = false
