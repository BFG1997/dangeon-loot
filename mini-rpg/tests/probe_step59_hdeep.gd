## Зонд 59: детальный разбор графа героя на 777-1 (двери открыты).
## Запуск: godot --headless --path . res://tests/probe_step59_hdeep.tscn
extends Node

func _ready() -> void:
	print("=== PROBE 59: глубокий разбор 777-1 ===")
	Game.new_run(1, "warrior")
	Game.dungeon_floor = 1
	seed(777)
	var dn: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
		as PackedScene).instantiate()
	add_child(dn)
	await get_tree().physics_frame
	await get_tree().physics_frame
	for rec in dn._doors:
		if not bool(rec.get("locked", false)) \
				and not bool(rec.get("opened", false)):
			dn._try_open_door(rec)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var astar: AStar2D = dn._hero_astar
	var start_t := FoeNav.tile_of(dn, dn.player.position)
	var goal_t := FoeNav.tile_of(dn, dn._stairs_down["pos"])
	var sv := HeroNav._nearest_hero_cell(dn, start_t)
	var gv := HeroNav._nearest_hero_cell(dn, goal_t)
	print("старт ", start_t, " -> вершина ", sv,
		" (в графе: ", astar.has_point(FoeNav._id(sv, dn._nav_w)), ")")
	print("цель ", goal_t, " -> вершина ", gv,
		" (в графе: ", astar.has_point(FoeNav._id(gv, dn._nav_w)), ")")
	# компонента старта
	var sid := FoeNav._id(sv, dn._nav_w)
	var comp := {sid: true}
	var q: Array = [sid]
	while not q.is_empty():
		var cur: int = q.pop_front()
		for nb in astar.get_point_connections(cur):
			if not comp.has(nb):
				comp[nb] = true
				q.append(nb)
	var gid := FoeNav._id(gv, dn._nav_w)
	print("компонента старта: ", comp.size(), " из ", astar.get_point_count(),
		" вершин; цель в компоненте: ", comp.has(gid))
	# гистограмма: почему клетки выпадают из графа
	var no_vertex := {}
	var solid8 := 0
	var solid46 := 0
	var other := 0
	for y in range(1, DungeonBestiary.MAP_H - 1):
		for x in range(1, DungeonBestiary.MAP_W - 1):
			var t := Vector2i(x, y)
			if not FoeNav.walkable(dn, t):
				continue
			if astar.has_point(FoeNav._id(t, dn._nav_w)):
				continue
			# не вершина: сколько SOLID-соседей (8-соседство)
			var n_sol := 0
			for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1),
					Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1),
					Vector2i(-1, 1), Vector2i(-1, -1)]:
				if DungeonBestiary.SOLID.contains(
						String(dn._grid[t.y + off.y][t.x + off.x])):
					n_sol += 1
			if n_sol >= 6:
				solid8 += 1
			elif n_sol >= 3:
				solid46 += 1
			else:
				other += 1
	print("невершин: solid8+=", solid8, " solid3-6=", solid46,
		" прочих=", other)
	# прочие — от props или иного; сколько prop-клеток
	print("prop-клеток: ", dn._prop_cells.size())
	# если цель не в компоненте: расстояние цели до ближайшей вершины
	# компоненты старта
	if not comp.has(gid):
		var best := Vector2i(-1, -1)
		var best_d := 1e9
		for idv in comp.keys():
			var pos: Vector2 = astar.get_point_position(idv)
			var d: float = pos.distance_to(dn._stairs_down["pos"])
			if d < best_d:
				best_d = d
				best = FoeNav.tile_of(dn, pos)
		print("ближайшая к цели вершина компоненты: ", best, " на ",
			best_d, " px; hero_clear(е)=",
			HeroNav.hero_clear(dn, FoeNav.tile_center(dn, best)))
	get_tree().quit(0)
