## Кадры ЭТАПА 65: экран концовки (арт + титры) и туман у пола данжа 3.
## Запуск (OpenGL/Xvfb): run_godot.sh res://tests/shot_step65.tscn
extends Node

func _ready() -> void:
	# --- кадр 1: экран концовки ---
	Game.new_run(1, "warrior")
	Game.meta["last_slot"] = 0
	Game.save_meta()
	var world: Node2D = (load("res://scenes/world/world.tscn")
		as PackedScene).instantiate()
	add_child(world)
	world._mouse_scheme = false
	await get_tree().process_frame
	await get_tree().process_frame
	world._show_ending()
	await get_tree().create_timer(2.2).timeout
	var img: Image = (get_viewport() as Viewport).get_texture().get_image()
	img.save_png("res://test-screenshots/step65_ending.png")
	print("saved step65_ending")
	world.free()
	await get_tree().process_frame

	# --- кадр 2: туман у пола данжа 3 (Скит Пустоты) ---
	Game.new_run(1, "warrior")
	Game.dungeon_floor = 1
	Game.current_dungeon = "dungeon_3"
	seed(6517)
	var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
		as PackedScene).instantiate()
	add_child(d)
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not d._doll_stage._rects_ready:
		await d._doll_stage.rects_ready
	for f in d._foes:
		f["stun_until"] = Time.get_ticks_msec() + 100000
	await get_tree().process_frame
	var img2: Image = (get_viewport() as Viewport).get_texture().get_image()
	img2.save_png("res://test-screenshots/step65_floor_fog.png")
	print("saved step65_floor_fog")
	await get_tree().process_frame
	get_tree().quit(0)
