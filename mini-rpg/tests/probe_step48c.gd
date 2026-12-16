## Зонд: почему step42 падает с дверьми — где hall и что мешает бегу.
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
	await get_tree().physics_frame
	await get_tree().physics_frame
	var hall := open_hall(d)
	print("probe42: hall=", hall, " fallback? ", hall == Vector2.INF)
	if hall == Vector2.INF:
		hall = d.player.position
		print("probe42: fallback на позицию героя ", hall)
	# диагональный бег из hall на север-восток: что на пути?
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
	for i in range(40):
		await get_tree().physics_frame
	Input.action_release("move_up")
	Input.action_release("move_right")
	var diag: Vector2 = d.player.position - p0
	print("probe42: diag=", diag, " len=", diag.length(),
		" pos=", d.player.position)
	# какие тайлы на пути?
	d.player.position = hall
	d.player.velocity = Vector2.ZERO
	for i in range(3):
		await get_tree().physics_frame
	var p1: Vector2 = d.player.position
	Input.action_press("move_up")
	for i in range(40):
		await get_tree().physics_frame
	Input.action_release("move_up")
	var straight: Vector2 = d.player.position - p1
	print("probe42: straight=", straight, " len=", straight.length(),
		" pos=", d.player.position)
	var straight_dir := Vector2(1, -1).normalized()
	for i in range(8):
		var probe: Vector2 = hall + straight_dir * 14.0 * float(i + 1)
		print("probe42: вдоль диагонали ", i, " tile ", FoeNav.tile_of(d, probe),
			" solid=", d._tile_is_solid(probe))
	get_tree().quit(0)
