extends SceneTree

const ENEMY_SCENE: PackedScene = preload("res://scenes/levels/Michael/mike_enemy.tscn")
const OUT_DIR := "res://tools/_tmp_capture"


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var bg := ColorRect.new()
	bg.size = Vector2(1280, 720)
	bg.color = Color(0.18, 0.22, 0.38, 1.0)
	root.add_child(bg)
	var wizard: CharacterBody2D = ENEMY_SCENE.instantiate() as CharacterBody2D
	wizard.enemy_type = "sorcerer"
	root.add_child(wizard)
	wizard.global_position = Vector2(420, 520)
	await process_frame
	await process_frame
	var anim: AnimatedSprite2D = wizard.get_node("AnimatedSprite2D") as AnimatedSprite2D
	anim.play(&"idle")
	await process_frame
	await _save("wizard_idle.png")
	anim.play(&"cast")
	await process_frame
	await process_frame
	await _save("wizard_cast.png")
	print("WIZARD SCALE ", anim.scale, " FRAME ", anim.sprite_frames.get_frame_texture(&"idle", 0))
	quit()


func _save(file_name: String) -> void:
	await process_frame
	var image: Image = root.get_viewport().get_texture().get_image()
	image.save_png("%s/%s" % [OUT_DIR, file_name])
	print("SAVED ", file_name)
