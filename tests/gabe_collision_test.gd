extends Node

const GABE_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/gabe_game.tscn")
const APPLE_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/apple.tscn")
const OBSTACLE_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/obstacle.tscn")
const DEMON_PROJECTILE_SCENE: PackedScene = preload("res://scenes/levels/Gabriel/demon_projectile.tscn")


func test_gabe_body_hits_ground_and_detects_pickups_and_hazards() -> void:
	var game: Node = GABE_SCENE.instantiate()
	add_child(game)
	await get_tree().physics_frame
	var gabe: CharacterBody2D = game.get_node("Gabe") as CharacterBody2D
	var hitbox: CollisionShape2D = gabe.get_node("Hitbox") as CollisionShape2D
	assert((hitbox.shape as RectangleShape2D).size.x >= 50.0)
	assert(gabe.collision_mask & 1 == 1)
	assert(gabe.global_position.y < 670.0)
	assert(gabe.anim.position.y + 84.0 * gabe.anim.scale.y <= 590.0)
	assert((hitbox.shape as RectangleShape2D).size == Vector2(84.0, 120.0))
	assert(is_zero_approx(hitbox.position.y))

	gabe.position = Vector2(640.0, 600.0)
	gabe.velocity = Vector2(0.0, 350.0)
	for physics_frame_index: int in range(8):
		await get_tree().physics_frame
	assert(gabe.is_on_floor())
	assert(gabe.get_slide_collision_count() > 0)

	var apple: Area2D = APPLE_SCENE.instantiate() as Area2D
	game.add_child(apple)
	apple.global_position = gabe.global_position
	await get_tree().physics_frame
	var apple_is_touching: bool = apple._touches_gabe(gabe)
	assert(apple_is_touching)
	var score_before: int = gabe.score
	apple._process(0.0)
	assert(gabe.score >= score_before + apple.point_value)

	var hazard: Area2D = OBSTACLE_SCENE.instantiate() as Area2D
	game.add_child(hazard)
	hazard.global_position = gabe.global_position
	await get_tree().physics_frame
	var hazard_contacts_gabe: bool = hazard._touches_gabe(gabe)
	assert(hazard_contacts_gabe)
	var health_before: int = gabe.health
	gabe.is_flashing = false
	gabe.take_damage(1)
	assert(gabe.health == health_before - 1)

	game.queue_free()
	await get_tree().process_frame


func test_phoenix_form_ignores_hazard_and_projectile_hits() -> void:
	var game: Node = GABE_SCENE.instantiate()
	add_child(game)
	await get_tree().process_frame
	var gabe: CharacterBody2D = game.get_node("Gabe") as CharacterBody2D
	game.activate_phoenix_powerup()
	assert(gabe.phoenix_form)
	assert(gabe.invincible)
	var health_before: int = gabe.health
	var hazard: Area2D = OBSTACLE_SCENE.instantiate() as Area2D
	game.add_child(hazard)
	hazard.global_position = gabe.global_position
	hazard._on_body_entered(gabe)
	var shot: Area2D = DEMON_PROJECTILE_SCENE.instantiate() as Area2D
	game.add_child(shot)
	shot._on_body_entered(gabe)
	assert(gabe.health == health_before)
	assert(not gabe.is_dead)
	assert(gabe.phoenix_form)
	assert(gabe.invincible)
	game.queue_free()
	await get_tree().process_frame
