extends Node

const YURI_SCENE: PackedScene = preload("res://scenes/levels/Uriel/yuri_game.tscn")
const OVERHEAD_SCENE: PackedScene = preload("res://scenes/levels/Uriel/obstacle_overhead.tscn")


func test_yuri_duck_state_lowers_sprite_and_resizes_hitbox() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var yuri: CharacterBody2D = game.get_node("Yuri")
	yuri.is_ducking = true
	yuri._set_hitbox(true)
	assert(yuri.anim.scale.y <= 0.9)
	assert(yuri.anim.position.y > yuri.STAND_SPRITE_POSITION.y)
	assert(yuri.collision_shape.shape.size.y == yuri.DUCK_SIZE.y)
	game.queue_free()
	await get_tree().process_frame


func test_overhead_bar_hits_standing_yuri_but_clears_ducking_yuri() -> void:
	var game: Node = YURI_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	game.set_process(false)
	var yuri: CharacterBody2D = game.get_node("Yuri")
	var obstacle: Area2D = OVERHEAD_SCENE.instantiate()
	obstacle.set_game(game)
	obstacle.set_meta("lane", 1)
	yuri.position = Vector2(220.0, 446.0)
	yuri.set_lane(1)
	yuri._lane_blend_y = 446.0
	yuri._lane_target_y = 446.0
	yuri.velocity = Vector2.ZERO
	obstacle.position = Vector2(220.0, 408.0)
	game.add_child(obstacle)
	for _frame: int in range(6):
		await get_tree().physics_frame
		if yuri.health < yuri.max_health:
			break
	assert(yuri.health == yuri.max_health - 1)
	assert(not is_instance_valid(obstacle) or obstacle.is_queued_for_deletion())
	game.queue_free()
	await get_tree().process_frame

	var duck_game: Node = YURI_SCENE.instantiate()
	add_child(duck_game)
	await get_tree().process_frame
	duck_game.set_process(false)
	var duck_yuri: CharacterBody2D = duck_game.get_node("Yuri")
	duck_yuri.position = Vector2(220.0, 446.0)
	duck_yuri.set_lane(1)
	duck_yuri._lane_blend_y = 446.0
	duck_yuri._lane_target_y = 446.0
	duck_yuri.velocity = Vector2.ZERO
	Input.action_press("duck")
	duck_yuri.is_ducking = true
	duck_yuri._set_hitbox(true)
	var duck_obstacle: Area2D = OVERHEAD_SCENE.instantiate()
	duck_obstacle.set_game(duck_game)
	duck_obstacle.set_meta("lane", 1)
	duck_obstacle.position = Vector2(220.0, 408.0)
	duck_game.add_child(duck_obstacle)
	for _duck_frame: int in range(6):
		await get_tree().physics_frame
	Input.action_release("duck")
	assert(duck_yuri.health == duck_yuri.max_health)
	assert(is_instance_valid(duck_obstacle))
	assert(duck_obstacle.get_node_or_null("DuckSprite") != null)
	assert(duck_game.LANE_PLAYER_Y[3] == 658.0)
	assert(duck_game.LANE_OBSTACLE_Y[3] == 690.0)
	assert(duck_obstacle.position.y >= 402.0 + 6.0)
	assert(duck_obstacle.position.y <= 508.0 - 36.0)
	var beam_shape: RectangleShape2D = duck_obstacle.get_node("CollisionShape2D").shape as RectangleShape2D
	assert(beam_shape.size.y >= 28.0)
	assert(duck_yuri.collision_shape.shape.size.y == duck_yuri.DUCK_SIZE.y)
	assert(duck_yuri.DUCK_SIZE.y < 50.0)
	assert(duck_yuri.STAND_SIZE.y > duck_yuri.DUCK_SIZE.y)
	assert(duck_yuri.anim.scale == duck_yuri.DUCK_SPRITE_SCALE)
	assert(duck_yuri.anim.position == duck_yuri.DUCK_SPRITE_POSITION)
	assert(duck_yuri.anim.scale.y < duck_yuri.STAND_SPRITE_SCALE.y)
	duck_yuri.is_ducking = false
	duck_yuri._set_hitbox(false)
	assert(duck_yuri.anim.scale == duck_yuri.STAND_SPRITE_SCALE)
	Input.action_release("duck")
	duck_game.queue_free()
	await get_tree().process_frame
