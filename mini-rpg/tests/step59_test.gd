## ШАГ 59 — приёмочный тест задачи «увеличить комнаты и коридоры»:
##   1. Статистика генерации (30 сид x этажи 1-3): комнат в среднем >= 14,
##      средняя площадь >= 380 клеток (база шага 58: 285), средние размеры
##      >= 22 x 17, просторных (w>=22 и h>=14) >= 8/этаж (было 4.7),
##      проходимых клеток 9700..12800 (верх — граница шага 42).
##   2. Коридоры шириной 7: полосы-вырезы режут 7 клеток, проход зала
##      босса — 8 открытых клеток (было 6), зал босса 54x30, прихожая 12x10.
##   3. Связность: BFS спавн -> лестницы/босс, 4 сид x 4 данжа x 4 этажа
##      (64 этажа) — герметизация дверей не рвёт маршрут.
##   4. Атмосфера не оскудела: обычных дверей >= 4/этаж, запертых >= 2.5,
##      сундуков >= 7 (шаг 34: 2+6..9+запертые).
##   5. Интеграция в сцене: герой на открытом полу, все враги на полу,
##      путь A* (граф врага) от героя к самому дальнему врагу существует
##      (новая геометрия проходима навигацией).
## Запуск: godot --headless --path . res://tests/step59_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
        print("[OK] " if ok else "[FAIL] ", label)
        if not ok:
                failures += 1

func _ready() -> void:
        print("=== STEP59 TEST (задача 2: комнаты и коридоры крупнее) ===")

        # ============ 1. Статистика генерации (30 сид x этажи 1-3) ============
        var rooms_n := 0
        var area_sum := 0
        var w_sum := 0
        var h_sum := 0
        var rooms_cnt := 0
        var walk_sum := 0
        var big_cnt := 0
        var floors := 0
        var plain_sum := 0
        var locked_sum := 0
        var chest_sum := 0
        var stats_by_floor := {}
        # ШАГ 60: карта x3 — статистика по 12 сидам (было 30)
        for s in range(12):
                seed(5900 + s)
                for f in range(1, 4):
                        var fl: Dictionary = DungeonBestiary.generate_floor(f,
                                false, "dungeon_1")
                        var rooms: Array[Rect2i] = fl["rooms"]
                        rooms_n += rooms.size()
                        plain_sum += (fl["plain_doors"] as Array).size()
                        locked_sum += (fl["door_tiles"] as Array).size()
                        chest_sum += (fl["chest_tiles"] as Array).size()
                        for r in rooms:
                                area_sum += r.size.x * r.size.y
                                w_sum += r.size.x
                                h_sum += r.size.y
                                rooms_cnt += 1
                                if r.size.x >= 22 and r.size.y >= 14:
                                        big_cnt += 1
                        var g: Array[String] = fl["grid"]
                        var w := 0
                        for y in range(DungeonBestiary.MAP_H):
                                for x in range(DungeonBestiary.MAP_W):
                                        if not DungeonBestiary.SOLID.contains(String(g[y][x])):
                                                w += 1
                        walk_sum += w
                        floors += 1
        var mean_rooms := float(rooms_n) / floors
        var mean_area := float(area_sum) / rooms_cnt
        var mean_w := float(w_sum) / rooms_cnt
        var mean_h := float(h_sum) / rooms_cnt
        var mean_big := float(big_cnt) / floors
        var mean_walk := float(walk_sum) / floors
        check("1а. комнат на этаж в среднем >= 40 (%.1f, было 24 до x3)" % mean_rooms,
                mean_rooms >= 40.0)
        check("1б. средняя площадь комнаты >= 380 (%.0f)" % mean_area,
                mean_area >= 380.0)
        check("1в. средние размеры >= 22 x 17 (%.1f x %.1f)"
                        % [mean_w, mean_h], mean_w >= 22.0 and mean_h >= 17.0)
        check("1г. просторных (w>=22 и h>=14) >= 25/этаж (%.1f)"
                        % mean_big, mean_big >= 25.0)
        check("1д. проходимых клеток 26000..36000 (%.0f, x3 к шагу 59)" % mean_walk,
                mean_walk >= 26000.0 and mean_walk <= 36000.0)

        # ============ 2. Коридоры: ширина 7, геометрия этажа босса ============
        check("2а. CORR_W == 7 (ширина коридоров)", DungeonBestiary.CORR_W == 7)
        var sg1: Array[String] = []
        for i in range(9):
                sg1.append("#########")
        DungeonBestiary._carve_strip_h(sg1, 2, 1)
        var h_ok := true
        for dy in range(7):
                if String(sg1[1 + dy][2]) != ".":
                        h_ok = false
        check("2б. горизонтальная полоса режет 7 клеток", h_ok \
                and String(sg1[8][2]) == "#")
        var sg2: Array[String] = []
        for i in range(9):
                sg2.append("#########")
        DungeonBestiary._carve_strip_v(sg2, 2, 1)
        var v_ok := true
        for dx in range(7):
                if String(sg2[1][2 + dx]) != ".":
                        v_ok = false
        check("2в. вертикальная полоса режет 7 клеток", v_ok \
                and String(sg2[2][8]) == "#")
        var pass_ok := true
        var hall_ok := true
        for s in [591, 592, 593]:
                seed(s)
                var bf: Dictionary = DungeonBestiary.generate_floor(
                        DungeonBestiary.FLOORS, true, "dungeon_1")
                var bg: Array[String] = bf["grid"]
                # ШАГ 60: средний ряд прохода (y=58, клетки 131..140) — весь открыт
                for dx in range(10):
                        if String(bg[58][131 + dx]) == "#":
                                pass_ok = false
                var rooms: Array[Rect2i] = bf["rooms"]
                if rooms.size() < 2 \
                                or rooms[0].size != Vector2i(80, 44) \
                                or rooms[1].size != Vector2i(20, 15):
                        hall_ok = false
        check("2г. проход зала босса — 10 открытых клеток (было 8)", pass_ok)
        check("2д. зал босса 80x44 и прихожая 20x15 (было 54x30 и 12x10)",
                hall_ok)

        # ============ 3. Связность: 4 сид x 4 данжа x 4 этажа ============
        var conn_ok := true
        for s in range(4):
                for d_id in ["dungeon_1", "dungeon_2", "dungeon_3", "dungeon_4"]:
                        for f in range(1, DungeonBestiary.FLOORS + 1):
                                seed(6100 + s * 17 + f)
                                var fl: Dictionary = DungeonBestiary.generate_floor(f,
                                        f == DungeonBestiary.FLOORS, d_id)
                                var g: Array[String] = fl["grid"]
                                var start: Vector2i = fl["spawn"]
                                var up_t: Vector2i = fl["up"]
                                var down_t: Vector2i = fl["down"]
                                var boss_t: Vector2i = fl["boss_tile"]
                                var seen := {start: true}
                                var queue: Array[Vector2i] = [start]
                                while not queue.is_empty():
                                        var cur: Vector2i = queue.pop_front()
                                        for off in [Vector2i(1, 0), Vector2i(-1, 0),
                                                        Vector2i(0, 1), Vector2i(0, -1)]:
                                                var nxt: Vector2i = cur + off
                                                if nxt.x <= 0 or nxt.y <= 0 \
                                                                or nxt.x >= DungeonBestiary.MAP_W - 1 \
                                                                or nxt.y >= DungeonBestiary.MAP_H - 1 \
                                                                or seen.has(nxt):
                                                        continue
                                                var ch := String(g[nxt.y][nxt.x])
                                                if ch == "d":
                                                        seen[nxt] = true
                                                        queue.append(nxt)
                                                elif not DungeonBestiary.SOLID.contains(ch):
                                                        seen[nxt] = true
                                                        queue.append(nxt)
                                                elif ch == "<" or ch == ">":
                                                        seen[nxt] = true
                                if not seen.has(up_t):
                                        conn_ok = false
                                if down_t.x >= 0 and not seen.has(down_t):
                                        conn_ok = false
                                if f == DungeonBestiary.FLOORS and not seen.has(boss_t):
                                        conn_ok = false
        check("3а. все 64 этажей (4 сид x 4 данжа) связны", conn_ok)

        # ============ 4. Атмосфера: двери и сундуки не оскудели ============
        var mean_plain := float(plain_sum) / floors
        var mean_locked := float(locked_sum) / floors
        var mean_chest := float(chest_sum) / floors
        check("4а. обычных дверей >= 4/этаж (%.1f)" % mean_plain,
                mean_plain >= 4.0)
        check("4б. запертых дверей >= 2.5/этаж (%.1f)" % mean_locked,
                mean_locked >= 2.5)
        check("4в. сундуков >= 20/этаж (%.1f)" % mean_chest, mean_chest >= 20.0)

        # ============ 5. Интеграция в сцене: спавн, враги, A* ============
        Game.new_run(1, "warrior")
        Game.dungeon_floor = 1
        Game.current_dungeon = "dungeon_1"
        seed(7077)
        var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                        as PackedScene).instantiate()
        add_child(d)
        await get_tree().physics_frame
        await get_tree().physics_frame
        check("5а. герой заспавнен на открытом полу",
                not d._tile_is_solid(d.player.position))
        var live_foes := 0
        var foes_on_floor := true
        var farthest := {}
        var far_d := -1.0
        for f in d._foes:
                if bool(f.get("dead", false)):
                        continue
                live_foes += 1
                var fn: Node2D = f["node"]
                if d._tile_is_solid(fn.position):
                        foes_on_floor = false
                # ШАГ 59: дальняя цель должна быть ДОСТИЖИМОЙ — хранитель
                # запертой комнаты честно недостижим (дверь «D» без ключа)
                var dd: float = (fn.position as Vector2).distance_to(d.player.position)
                if dd > far_d and not FoeNav.find_path(d, d.player.position,
                                fn.position).is_empty():
                        farthest = f
                        far_d = dd
        check("5б. враги заспавнены (>= 8) и все на открытом полу",
                live_foes >= 8 and foes_on_floor)
        if farthest.is_empty():
                check("5в. путь A* к дальнему врагу существует", false)
        else:
                var far_node: Node2D = farthest["node"]
                var far_pos: Vector2 = (far_node as Node2D).position
                var path := FoeNav.find_path(d, d.player.position, far_pos)
                check("5в. путь A* к дальнему врагу существует (%d сегм., %.0f px)"
                                % [path.size(), far_d], not path.is_empty())

        print("STEP59 TEST: ПРОВАЛОВ: ", failures)
        get_tree().quit(0 if failures == 0 else 1)
