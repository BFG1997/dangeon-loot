## Кадры этапа 59: крупные комнаты/коридоры (этаж 1) и зал босса (этаж 4).
## Запуск (OpenGL/Xvfb): run_godot.sh res://tests/shot_step59.tscn
extends Node

func _ready() -> void:
	# --- этаж 1: общая планировка (крупные комнаты + коридоры 7) ---
	Game.new_run(1, "warrior")
	Game.dungeon_floor = 1
	Game.current_dungeon = "dungeon_1"
	seed(7077)
	var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
		as PackedScene).instantiate()
	add_child(d)
	await get_tree().process_frame
	await get_tree().process_frame
	if not d._doll_stage._rects_ready:
		await d._doll_stage.rects_ready
	for f in d._foes:
		f["stun_until"] = Time.get_ticks_msec() + 100000
	await get_tree().process_frame
	var img: Image = (get_viewport() as Viewport).get_texture().get_image()
	img.save_png("res://test-screenshots/step59_rooms.png")
	print("saved step59_rooms")
	d.free()
	await get_tree().process_frame

	# --- этаж 4: увеличенный зал босса и прихожая ---
	Game.dungeon_floor = 4
	seed(7078)
	var b: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
		as PackedScene).instantiate()
	add_child(b)
	await get_tree().process_frame
	await get_tree().process_frame
	if not b._doll_stage._rects_ready:
		await b._doll_stage.rects_ready
	await get_tree().process_frame
	var img2: Image = (get_viewport() as Viewport).get_texture().get_image()
	img2.save_png("res://test-screenshots/step59_boss_hall.png")
	print("saved step59_boss_hall")
	await get_tree().process_frame
	get_tree().quit(0)
