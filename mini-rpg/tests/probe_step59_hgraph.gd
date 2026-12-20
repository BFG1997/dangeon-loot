## Зонд 59: статистика графа героя (разреженность) на этажах 4123.
## Запуск: godot --headless --path . res://tests/probe_step59_hgraph.tscn
extends Node

func _ready() -> void:
        print("=== PROBE 59: граф героя seed 4123 ===")
        for fl_num in [1, 2, 3]:
                Game.new_run(1, "warrior")
                Game.dungeon_floor = fl_num
                seed(4123)
                var dn: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                        as PackedScene).instantiate()
                add_child(dn)
                await get_tree().physics_frame
                await get_tree().physics_frame
                var astar: AStar2D = dn._hero_astar
                if astar == null:
                        print("этаж ", fl_num, ": _hero_astar == NULL (не построен)")
                        dn.free()
                        await get_tree().process_frame
                        continue
                var walkable := 0
                for y in range(DungeonBestiary.MAP_H):
                        for x in range(DungeonBestiary.MAP_W):
                                if FoeNav.walkable(dn, Vector2i(x, y)):
                                        walkable += 1
                var pts := astar.get_point_count()
                var w12 := 0
                var w4 := 0
                for pid in astar.get_point_ids():
                        var ws: float = astar.get_point_weight_scale(pid)
                        if ws > 11.0:
                                w12 += 1
                        elif ws > 3.0:
                                w4 += 1
                print("веса: A-простор=", pts - w12 - w4, " A-тесно=", w4, " B-фолбэк=", w12)
                var start_t := FoeNav.tile_of(dn, dn.player.position)
                var goal_t := FoeNav.tile_of(dn, dn._stairs_down["pos"])
                # BFS по компоненте от старта (только если старт в графе)
                var comp := {}
                if astar.has_point(FoeNav._id(start_t, dn._nav_w)):
                        var q: Array = [FoeNav._id(start_t, dn._nav_w)]
                        comp[q[0]] = true
                        while not q.is_empty():
                                var cur: int = q.pop_front()
                                for nb in astar.get_point_connections(cur):
                                        if not comp.has(nb):
                                                comp[nb] = true
                                                q.append(nb)
                var goal_near := HeroNav._nearest_hero_cell(dn, goal_t)
                print("этаж ", fl_num, ": walkable=", walkable,
                        " вершин=", pts, " (", snappedf(float(pts) / maxf(1.0,
                                float(walkable)) * 100.0, 0.1), "% пола)",
                        " комп.старта=", comp.size(),
                        " старт_в_графе=", astar.has_point(FoeNav._id(start_t, dn._nav_w)),
                        " вершина_у_цели=", goal_near,
                        " цель_в_комп=", comp.has(FoeNav._id(goal_near, dn._nav_w)))
                # сколько соседей у клетки застревания (130,91) на этаже 2
                if fl_num == 2:
                        var t91 := Vector2i(130, 91)
                        var id91 := FoeNav._id(t91, dn._nav_w)
                        print("  клетка застревания ", t91, ": в графе=",
                                astar.has_point(id91), " соседей=",
                                astar.get_point_connections(id91).size() if astar.has_point(id91) else -1,
                                " hero_clear=", HeroNav.hero_clear(dn, FoeNav.tile_center(dn, t91)))
                        for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1),
                                        Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1),
                                        Vector2i(-1, 1), Vector2i(-1, -1)]:
                                var n: Vector2i = t91 + off
                                print("   сосед ", off, " '", String(dn._grid[n.y][n.x]),
                                        "' в_графе=", astar.has_point(FoeNav._id(n, dn._nav_w)),
                                        " hero_clear=", HeroNav.hero_clear(dn,
                                                FoeNav.tile_center(dn, n)))
                dn.free()
                await get_tree().process_frame
        get_tree().quit(0)
