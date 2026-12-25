extends Node

const MIKE_ENEMY_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_enemy.tscn")
const MIKE_PLAYER_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_game.tscn")


func test_enemy_animation_uses_full_smooth_spritesheet_and_advances() -> void:
	var snake: CharacterBody2D = MIKE_ENEMY_SCENE.instantiate() as CharacterBody2D
	snake.enemy_type = "snake"
	add_child(snake)
	await get_tree().process_frame
	var animation: AnimatedSprite2D = snake.get_node("AnimatedSprite2D") as AnimatedSprite2D
	assert(animation.sprite_frames.get_frame_count(&"slither") == 7)
	assert(animation.sprite_frames.get_animation_speed(&"slither") >= 12.0)
	var first_frame: int = animation.frame
	await get_tree().create_timer(0.2).timeout
	assert(animation.frame != first_frame)
	snake.queue_free()
	await get_tree().process_frame


func test_enemy_moves_with_acceleration_and_patrols_without_player() -> void:
	var snake: CharacterBody2D = MIKE_ENEMY_SCENE.instantiate() as CharacterBody2D
	snake.enemy_type = "snake"
	snake.global_position = Vector2(800.0, 520.0)
	add_child(snake)
	await get_tree().process_frame
	var initial_x: float = snake.global_position.x
	await get_tree().create_timer(0.8).timeout
	assert(absf(snake.global_position.x - initial_x) > 25.0)
	assert(absf(snake.velocity.x) > 50.0)
	snake.queue_free()
	await get_tree().process_frame
