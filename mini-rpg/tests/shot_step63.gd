## Кадры ЭТАПА 63: мир — вариации тайлов + свет + туман космоса.
## Запуск (OpenGL/Xvfb): run_godot.sh res://tests/shot_step63.tscn
extends Node

func _ready() -> void:
	Game.new_run(1, "warrior")
	Game.meta["last_slot"] = 0
	Game.save_meta()
	var world: Node2D = (load("res://scenes/world/world.tscn")
		as PackedScene).instantiate()
	add_child(world)
	world._mouse_scheme = false
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame

	# --- кадр 1: замок изнутри (спавн): мрамор с вариациями, факелы,
	# окна, герой со светом, вечерний тон ---
	var img: Image = (get_viewport() as Viewport).get_texture().get_image()
	img.save_png("res://test-screenshots/step63_world_castle.png")
	print("saved step63_world_castle")

	# --- кадр 2: юг, космос: туманные полосы над Пустотой, кристаллы ---
	world.player.position = Vector2(30, 49) * 16.0 + Vector2(8, 8)
	await get_tree().physics_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var img2: Image = (get_viewport() as Viewport).get_texture().get_image()
	img2.save_png("res://test-screenshots/step63_world_cosmos.png")
	print("saved step63_world_cosmos")

	# --- кадр 3: двор — брусчатка/земля/трава с вариантами, фонари ---
	world.player.position = Vector2(30, 34) * 16.0 + Vector2(8, 8)
	await get_tree().physics_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var img3: Image = (get_viewport() as Viewport).get_texture().get_image()
	img3.save_png("res://test-screenshots/step63_world_yard.png")
	print("saved step63_world_yard")
	get_tree().quit(0)
