extends Node

const MIKE_ENEMY_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_enemy.tscn")


func test_enemy_animation_uses_full_smooth_spritesheet_and_advances() -> void:
	var dragon: CharacterBody2D = MIKE_ENEMY_SCENE.instantiate() as CharacterBody2D
	dragon.enemy_type = "earth_dragon"
	add_child(dragon)
	await get_tree().process_frame
	var animation: AnimatedSprite2D = dragon.get_node("AnimatedSprite2D") as AnimatedSprite2D
	assert(animation.sprite_frames.get_frame_count(&"idle") >= 8)
	assert(animation.sprite_frames.get_animation_speed(&"idle") >= 7.0)
	var first_frame: int = animation.frame
	await get_tree().create_timer(0.25).timeout
	assert(animation.frame != first_frame or animation.sprite_frames.get_frame_count(&"idle") == 1)
	dragon.queue_free()
	await get_tree().process_frame


func test_enemy_moves_with_acceleration_and_patrols_without_player() -> void:
	var dragon: CharacterBody2D = MIKE_ENEMY_SCENE.instantiate() as CharacterBody2D
	dragon.enemy_type = "earth_dragon"
	dragon.global_position = Vector2(800.0, 520.0)
	add_child(dragon)
	await get_tree().process_frame
	var initial_x: float = dragon.global_position.x
	await get_tree().create_timer(0.8).timeout
	assert(absf(dragon.global_position.x - initial_x) > 25.0)
	assert(absf(dragon.velocity.x) > 50.0)
	dragon.queue_free()
	await get_tree().process_frame
