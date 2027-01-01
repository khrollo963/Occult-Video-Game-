extends Node2D

const FIRE_TEXTURE: Texture2D = preload("res://assets/obstacles/fire.png")
const AOE_RADIUS: float = 96.0
const DURATION: float = 0.38
const FLAME_COUNT: int = 8

var _age: float = 0.0
var _hit_ids: Array[int] = []


func _ready() -> void:
	add_to_group("justice_aoe")
	z_index = 7
	for flame_index: int in range(FLAME_COUNT):
		var flame := Sprite2D.new()
		flame.texture = FIRE_TEXTURE
		flame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		flame.scale = Vector2(1.85, 1.85)
		var angle: float = TAU * float(flame_index) / float(FLAME_COUNT)
		flame.position = Vector2(cos(angle), sin(angle)) * 46.0
		add_child(flame)
	var core := Sprite2D.new()
	core.name = "FireCore"
	core.texture = FIRE_TEXTURE
	core.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	core.scale = Vector2(2.2, 2.2)
	add_child(core)


func strike() -> void:
	_damage_nearby()


func _process(delta: float) -> void:
	_age += delta
	modulate.a = clampf(1.0 - (_age / DURATION), 0.0, 1.0)
	rotation += delta * 2.4
	if _age >= DURATION:
		queue_free()


func _damage_nearby() -> void:
	for enemy: Node in get_tree().get_nodes_in_group("mike_enemies"):
		if not is_instance_valid(enemy) or not (enemy is Node2D):
			continue
		if global_position.distance_to((enemy as Node2D).global_position) > AOE_RADIUS:
			continue
		var enemy_id: int = enemy.get_instance_id()
		if enemy_id in _hit_ids:
			continue
		_hit_ids.append(enemy_id)
		if enemy.has_method("take_damage"):
			enemy.take_damage(1)
			var score_manager: Node = get_node_or_null("/root/ScoreManager")
			if score_manager != null and score_manager.has_method("add_mike_combo_hit"):
				score_manager.add_mike_combo_hit()
