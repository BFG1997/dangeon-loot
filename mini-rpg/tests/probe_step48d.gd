## Зонд: точная реплика секции 6 step42 в легаси-режиме — почему диагональ медленнее.
extends Node

func open_hall(d, want := 7) -> Vector2:
	for attempt in range(3000):
		var t := Vector2i(randi_range(6, DungeonBestiary.MAP_W - 7),
			randi_range(6, DungeonBestiary.MAP_H - 7))
		var ok := true
		for dy in range(-want, want + 1):
			for dx in range(-want, want + 1):
				if d._tile_is_solid(d.iso_pos(
						Vector2(t + Vector2i(dx, dy)))):
					ok = false
		if ok:
			return d.iso_pos(Vector2(t)) + Vector2(0, 2)
	return Vector2.INF

func _ready() -> void:
	Game.new_run(1, "warrior")
	Game.dungeon_floor = 1
	Game.current_dungeon = "dungeon_1"
	seed(4123)
	var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
		as PackedScene).instantiate()
	add_child(d)
	d._mouse_scheme = false
	await get_tree().physics_frame
	await get_tree().physics_frame
	var hall := open_hall(d)
	print("probe42l: hall=", hall)
	for f in d._foes:
		f["stun_until"] = Time.get_ticks_msec() + 1000000
		f["aggro"] = false
		f["sees_now"] = false
	d.player.position = hall
	d.player.velocity = Vector2.ZERO
	d._aim_override = hall + Vector2(0, -120)
	for i in range(3):
		await get_tree().physics_frame
	var p0: Vector2 = d.player.position
	Input.action_press("move_up")
	Input.action_press("move_right")
	var last := p0
	for i in range(40):
		await get_tree().physics_frame
		if i % 8 == 7:
			var step_len: float = d.player.position.distance_to(last)
			if d.player.get_slide_collision_count() > 0:
				var col: KinematicCollision2D = d.player.get_slide_collision(0)
				var collider = col.get_collider()
				print("probe42l: столкновение с ", collider,
					" class=", collider.get_class() if collider != null else "?")
			print("probe42l: кадр ", i, " шаг=", step_len, " vel=",
				d.player.velocity, " pos=", d.player.position,
				" слайд=", d.player.get_slide_collision_count())
			last = d.player.position
	Input.action_release("move_up")
	Input.action_release("move_right")
	# что у точки соударения (134,850)?
	var hit_pt := Vector2(134.0, 850.0)
	print("probe42l: соударение: tile_solid=", d._tile_is_solid(hit_pt),
		" tile=", FoeNav.tile_of(d, hit_pt))
	for pr in d._interactives:
		var pn: Node2D = pr.get("node")
		if pn != null and pn.position.distance_to(hit_pt) < 60.0:
			print("probe42l: интерактив ", pr.get("kind"), " на ", pn.position)
	for ch in d._chests:
		var cn: Node2D = ch.get("node")
		if cn != null and cn.position.distance_to(hit_pt) < 60.0:
			print("probe42l: сундук на ", cn.position)
	for f2 in d._foes:
		var fn2: Node2D = f2.get("node")
		if fn2 != null and fn2.position.distance_to(hit_pt) < 60.0:
			print("probe42l: враг ", (f2.get("def", {}) as Dictionary).get("name", "?"),
				" на ", fn2.position, " body=", f2.has("body"))
	var diag: Vector2 = d.player.position - p0
	print("probe42l: diag=", diag, " len=", diag.length())
	# прямой бег для сравнения
	d.player.position = hall
	d.player.velocity = Vector2.ZERO
	d._aim_override = hall + Vector2(0, -120)
	for i in range(3):
		await get_tree().physics_frame
	var p1: Vector2 = d.player.position
	Input.action_press("move_up")
	for i in range(40):
		await get_tree().physics_frame
	Input.action_release("move_up")
	var straight: Vector2 = d.player.position - p1
	print("probe42l: straight=", straight, " len=", straight.length())
	get_tree().quit(0)
