extends StaticBody2D

const MikeCollectibleScript: Script = preload("res://scenes/levels/Michael/mike_collectible.gd")

var door_size := Vector2(28, 96)
var collectible_id := -1
var locked := false
var opened := false
var _visual: ColorRect


func _ready() -> void:
	add_to_group("mike_hidden_doors")
	collision_layer = 1
	collision_mask = 0
	z_index = 3
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = door_size
	collision.shape = shape
	add_child(collision)
	_visual = ColorRect.new()
	_visual.name = "Visual"
	_visual.position = -door_size * 0.5
	_visual.size = door_size
	_visual.color = Color(0.34, 0.22, 0.10, 0.96)
	_visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_visual)
	var seam := ColorRect.new()
	seam.position = Vector2(-2, -door_size.y * 0.5)
	seam.size = Vector2(4, door_size.y)
	seam.color = Color(0.55, 0.38, 0.16, 0.9)
	seam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(seam)


func bump() -> void:
	open()


func try_open_from_attack(attacker: Node2D) -> void:
	if opened or locked or attacker == null:
		return
	if attacker.global_position.distance_to(global_position) <= 78.0:
		open()


func open() -> void:
	if opened:
		return
	opened = true
	collision_layer = 0
	visible = false
	if collectible_id >= 0:
		_spawn_collectible()
	var audio_manager: Node = get_node_or_null("/root/AudioManager")
	if audio_manager != null:
		audio_manager.play_sfx("pickup")


func _spawn_collectible() -> void:
	var host: Node = get_parent()
	if host == null:
		return
	var pickup: Area2D = MikeCollectibleScript.new() as Area2D
	pickup.name = "HiddenCollectible_%d" % collectible_id
	if pickup.has_method("setup"):
		pickup.setup(collectible_id)
	pickup.position = global_position + Vector2(-52.0, 18.0)
	host.add_child.call_deferred(pickup)
