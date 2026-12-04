## Быстрый зонд: клик-движение в мышиной схеме после шага 46.
extends Node

func _ready() -> void:
	Game.new_run(1, "warrior")
	Game.dungeon_floor = 1
	Game.current_dungeon = "dungeon_1"
	seed(4123)
	var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
		as PackedScene).instantiate()
	add_child(d)
	await get_tree().physics_frame
	await get_tree().physics_frame
	for f in d._foes:
		f["stun_until"] = Time.get_ticks_msec() + 1000000
		f["aggro"] = false
		f["sees_now"] = false
	print("probe: cmd_mode=", d._cmd_mode, " wasd_active=", d._wasd_active,
		" pos=", d.player.position, " speed=", d.SPEED)
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	var target: Vector2 = d.player.position + Vector2(120, -40)
	ev.position = d._walk_view.get_canvas_transform() * target
	d._on_walk_click(ev)
	print("probe: after click cmd=", d._cmd_mode, " goal=", d._cmd_goal,
		" path_size=", d._cmd_path.size())
	for i in range(700):
		await get_tree().physics_frame
		if i % 100 == 0 or d._cmd_mode == "":
			print("probe f", i, " cmd=", d._cmd_mode, " vel=", d.player.velocity,
				" pos=", d.player.position, " goal=", d._cmd_goal,
				" dist=", d.player.position.distance_to(d._cmd_goal))
			if d._cmd_mode == "":
				break
	print("probe: final pos=", d.player.position, " target=", target)
	get_tree().quit(0)
