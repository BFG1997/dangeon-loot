## Зонд 59: диагностика отказов step58 (5в группа, 7а союзник)
## на новой генерации. Запуск: godot --headless --path . res://tests/probe_step59_step58.tscn
extends Node

func frames(n: int) -> void:
        for i in range(n):
                await get_tree().physics_frame

func far_floor_point(d, from: Vector2, min_d: float) -> Vector2:
        for attempt in range(400):
                var p := Vector2(randf_range(40.0, float(DungeonBestiary.MAP_W) * 16.0),
                        randf_range(40.0, float(DungeonBestiary.MAP_H) * 16.0))
                if not d._tile_is_solid(p) and FoeNav.clear_at(d, p, 5.0) \
                                and p.distance_to(from) > min_d \
                                and not FoeNav.find_path(d, from, p).is_empty():
                        return p
        return from + Vector2(60, 20)

func calm_all(d) -> void:
        for f in d._foes:
                f["stun_until"] = Time.get_ticks_msec() + 1000000
                f["aggro"] = false
                f["sees_now"] = false
                f["speed_override"] = 0.0

func _ready() -> void:
        print("=== PROBE 59: step58 секции 5/7 на новой генерации ===")
        Game.new_run(1, "warrior")
        Game.dungeon_floor = 1
        Game.current_dungeon = "dungeon_1"
        seed(7123)
        var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                        as PackedScene).instantiate()
        add_child(d)
        await get_tree().physics_frame
        await get_tree().physics_frame

        var group: Array = []
        for f in d._foes:
                if group.size() < 6 and not bool(f.get("boss", false)) \
                                and not bool(f.get("dead", false)):
                        group.append(f)
        calm_all(d)
        var hall := far_floor_point(d, d.player.position, 60.0)
        d.player.position = hall
        Game.hp = 999
        print("площадка группы: ", hall, " tile=", d._tile_at(hall),
                " prop=", d._prop_cells.has(d._tile_at(hall)))
        for i in range(group.size()):
                var gf: Dictionary = group[i]
                var gnode: Node2D = gf["node"]
                var p: Vector2 = hall + Vector2.from_angle(TAU * i / 6.0) * 30.0
                gnode.position = p
                gf["home"] = p
                gf["stun_until"] = 0
                gf["aggro"] = true
                gf["sees_now"] = true
                gf["seen_pos"] = d.player.position
                print("враг ", i, " в ", p, " solid=", d._tile_is_solid(p),
                        " prop=", d._prop_cells.has(d._tile_at(p)),
                        " walkable=", FoeNav.walkable(d, d._tile_at(p)))
        for i in range(720):
                await frames(1)
        for i in range(group.size()):
                var gf2: Dictionary = group[i]
                var fn: Node2D = gf2["node"]
                var rng: float = float((gf2["def"] as Dictionary).get("attack_range", 16.0)) * 2.0
                print("итог ", i, ": dist=", fn.position.distance_to(d.player.position),
                        " цель<=", rng, " speed=", gf2.get("speed_override", 1.0),
                        " aggro=", gf2.get("aggro", false))

        # союзник: первая стена с обходом (как find_wall_between)
        for other in d._foes:
                other["stun_until"] = Time.get_ticks_msec() + 1000000
                other["aggro"] = false
                other["sees_now"] = false
                other["speed_override"] = 0.0
                (other["node"] as Node2D).position = far_floor_point(d,
                        d.player.position, 400.0)
        var w := {}
        for y in range(2, DungeonBestiary.MAP_H - 2):
                for x in range(2, DungeonBestiary.MAP_W - 2):
                        if String(d._grid[y][x]) != "#":
                                continue
                        var ff: bool = not DungeonBestiary.SOLID.contains(
                                String(d._grid[y][x - 1]))
                        var bf: bool = not DungeonBestiary.SOLID.contains(
                                String(d._grid[y][x + 1]))
                        if not ff or not bf:
                                continue
                        var fp: Vector2 = d.iso_pos(Vector2(x - 1, y)) + Vector2(0, 2)
                        var bp: Vector2 = d.iso_pos(Vector2(x + 1, y)) + Vector2(0, 2)
                        if FoeNav.find_path(d, fp, bp).is_empty():
                                continue
                        w = {"front": fp, "back": bp}
                        break
                if not w.is_empty():
                        break
        print("стена: ", w)
        var foe0: Dictionary = group[0]
        var ally := Minions.spawn_ally(d, Minions.build_undead_rec(foe0["def"], 60))
        var anode: Node2D = ally["node"]
        d.player.position = w["front"]
        anode.position = w["back"]
        ally["last_good"] = anode.position
        var apath: Array = FoeNav.find_path(d, anode.position, w["front"])
        var plen := 0.0
        var prev := anode.position
        for pt in apath:
                plen += (pt as Vector2).distance_to(prev)
                prev = pt
        print("путь союзника: сегментов=", apath.size(), " длина=", plen)
        var t0 := Time.get_ticks_msec()
        var ally_done := false
        for i in range(900):
                await frames(1)
                var home: Vector2 = Minions.rally_pos(d, d._minions.find(ally))
                if anode.position.distance_to(home) <= Minions.FOLLOW_DIST + 6.0:
                        print("союзник дошёл за ", Time.get_ticks_msec() - t0, " мс (",
                                i, " кадров), dist=", anode.position.distance_to(home))
                        ally_done = true
                        break
        if not ally_done:
                var home2: Vector2 = Minions.rally_pos(d, d._minions.find(ally))
                print("союзник НЕ дошёл за 900 кадров, dist=",
                        anode.position.distance_to(home2), " pos=", anode.position)
        get_tree().quit(0)
