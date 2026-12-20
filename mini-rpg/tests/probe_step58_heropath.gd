## Сколько этажей имеют РАЗОРВАННЫЙ граф героя (спавн -> лестница вниз)?
extends Node

func _ready() -> void:
    var checked := 0
    var empty_path := 0
    for sd in [4123, 5555, 7123]:
        for fl in [1]:
            Game.new_run(1, "warrior")
            Game.dungeon_floor = fl
            Game.current_dungeon = "dungeon_1"
            seed(sd)
            var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                    as PackedScene).instantiate()
            add_child(d)
            await get_tree().physics_frame
            await get_tree().physics_frame
            checked += 1
            var goal: Vector2 = d._stairs_down["pos"] if not d._stairs_down.is_empty() else Vector2.INF
            if not goal.is_finite():
                goal = (d._stairs_exit.get("pos", Vector2.INF) as Vector2)
            var astar: AStar2D = d._hero_astar
            var start_id := -1
            var start_t := FoeNav.tile_of(d, d.player.position)
            for r in range(6):
                var found := false
                for dy in range(-r, r + 1):
                    for dx in range(-r, r + 1):
                        if r > 0 and (absi(dx) != r and absi(dy) != r):
                            continue
                        var tt := start_t + Vector2i(dx, dy)
                        if astar.has_point(FoeNav._id(tt, d._nav_w)):
                            start_id = FoeNav._id(tt, d._nav_w)
                            found = true
                            break
                    if found: break
                if found: break
            var comp_size := 0
            if start_id >= 0:
                var ids := astar.get_id_path(start_id, start_id)
                # BFS по точкам: размер компоненты спавна
                var seen := {}
                var stack := [start_id]
                seen[start_id] = true
                while not stack.is_empty():
                    var cur: int = stack.pop_back()
                    comp_size += 1
                    for nid in astar.get_point_connections(cur):
                        if not seen.has(nid):
                            seen[nid] = true
                            stack.append(nid)
            print("GRAPH seed=", sd, " floor=", fl, " points=", astar.get_point_count(),
                    " spawn_comp=", comp_size,
                    " goal_in_graph=", astar.has_point(FoeNav._id(
                        FoeNav.tile_of(d, goal), d._nav_w)))
            # лестница или далёкая комната?
            var g_tile := FoeNav.tile_of(d, goal)
            var near_goal := HeroNav._nearest_hero_cell(d, g_tile)
            var far_room := Vector2i(-1, -1)
            var comp_of_spawn := -1
            # найдём далёкую точку в компоненте спавна: пробуем клетки пола
            var best_d := -1.0
            var spawn_tile := FoeNav.tile_of(d, d.player.position)
            for y2 in range(2, DungeonBestiary.MAP_H - 2, 3):
                for x2 in range(2, DungeonBestiary.MAP_W - 2, 3):
                    var t2 := Vector2i(x2, y2)
                    if not FoeNav.walkable(d, t2):
                        continue
                    var dd := t2.distance_squared_to(spawn_tile)
                    if dd > best_d and d._hero_astar.has_point(FoeNav._id(t2, d._nav_w)):
                        best_d = dd
                        far_room = t2
            var p_far: Array = []
            if far_room.x >= 0:
                p_far = HeroNav.find_path(d, d.player.position,
                        FoeNav.tile_center(d, far_room))
            print("DETAIL seed=", sd, " fl=", fl, " stairs_tile=", g_tile,
                    " near_stairs=", near_goal, " far_comp_point=", far_room,
                    " path_to_far=", p_far.size())
            var p: Array = HeroNav.find_path(d, d.player.position, goal)
            if p.is_empty():
                empty_path += 1
                print("EMPTY hero path: seed=", sd, " floor=", fl,
                        " start=", d.player.position, " goal=", goal,
                        " props=", d._prop_cells.size())
            d.free()
            await get_tree().process_frame
    print("HERO PATHS: checked=", checked, " empty=", empty_path)
    await get_tree().process_frame
    get_tree().quit(0)
