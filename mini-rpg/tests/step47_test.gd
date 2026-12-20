## ШАГ 47 — приёмочный тест БЕЗОПАСНОСТИ СТЕН: герои, враги и союзники
## не входят в стены / не ходят по стенам / не проходят сквозь них
## (кроме разрешённых способностей), а для достижения цели ОБХОДЯТ стены:
##   - враг догоняет героя ПО ПУТИ A* вокруг стены, никогда в твёрдой клетке;
##   - союзник (призыв) догоняет врага за стеной ПО ПУТИ, не скребёт фасад;
##   - союзник догоняет героя за стеной по маршруту (телепорт — только
##     когда пути нет вовсе);
##   - отбрасывание в стену гасится об неё, враг остаётся на полу;
##   - прыжок варвара садится на ВАЛИДНУЮ точку пола (free_spot_near);
##   - страховка «в стене» возвращает союзника на подтверждённую позицию.
## Запуск: godot --headless --path . res://tests/step47_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
        print("[OK] " if ok else "[FAIL] ", label)
        if not ok:
                failures += 1

func load_dungeon(hero := "warrior", sd := 4711) -> Node2D:
        Game.new_run(1, hero)
        Game.dungeon_floor = 1
        Game.current_dungeon = "dungeon_1"
        seed(sd)
        var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                as PackedScene).instantiate()
        add_child(dungeon)
        await get_tree().physics_frame
        await get_tree().physics_frame
        return dungeon

func far_floor_point(d, from: Vector2, min_d: float) -> Vector2:
        for attempt in range(400):
                var p := Vector2(randf_range(40.0, float(DungeonBestiary.MAP_W) * 16.0),
                        randf_range(40.0, float(DungeonBestiary.MAP_H) * 16.0))
                if not d._tile_is_solid(p) and FoeNav.clear_at(d, p, 5.0) \
                                and p.distance_to(from) > min_d \
                                and not FoeNav.find_path(d, from, p).is_empty():
                        return p
        return from + Vector2(60, 20)

## Стена с полом по обе стороны (обе точки достижимы от from — один район).
func find_wall(d, from: Vector2) -> Dictionary:
        var best := {}
        var best_len := 1 << 30
        var tried := 0
        var n_walls := 0
        var n_sides := 0
        var n_clear := 0
        var n_conn := 0
        for y in range(2, DungeonBestiary.MAP_H - 2):
                for x in range(2, DungeonBestiary.MAP_W - 2):
                        if String(d._grid[y][x]) != "#":
                                continue
                        n_walls += 1
                        var front_free: bool = not DungeonBestiary.SOLID.contains(
                                String(d._grid[y][x - 1]))
                        var back_free: bool = not DungeonBestiary.SOLID.contains(
                                String(d._grid[y][x + 1]))
                        if not front_free or not back_free:
                                continue
                        n_sides += 1
                        var fp: Vector2 = d.iso_pos(Vector2(x - 1, y)) + Vector2(0, 2)
                        var bp: Vector2 = d.iso_pos(Vector2(x + 1, y)) + Vector2(0, 2)
                        if FoeNav.find_path(d, from, fp).is_empty() \
                                        or FoeNav.find_path(d, from, bp).is_empty():
                                continue
                        n_conn += 1
                        var detour: Array = FoeNav.find_path(d, fp, bp)
                        if detour.is_empty():
                                continue   # нужен ОБХОД: стена между точками без прямого хода
                        # ШАГ 60: из первых 40 кандидатов — с САМЫМ КОРОТКИМ
                        # обходом (первый на карте x3 давал 113 сегментов
                        # марафона — тест «дошёл до строя» не про это)
                        tried += 1
                        if detour.size() < best_len:
                                best_len = detour.size()
                                best = {"front": fp, "back": bp, "wall": Vector2i(x, y)}
                        if tried >= 40:
                                return best
        print("  [dbg] стен=", n_walls, " с полом по бокам=", n_sides,
                " достижимы от героя=", n_conn)
        return best

func any_foe(d) -> Dictionary:
        for f in d._foes:
                if not bool(f.get("dead", false)) and not bool(f.get("boss", false)):
                        return f
        return {}

func calm_all(d, except: Dictionary = {}) -> void:
        for f in d._foes:
                if not except.is_empty() \
                                and (f["node"] as Node2D) == (except["node"] as Node2D):
                        continue
                f["stun_until"] = Time.get_ticks_msec() + 1000000
                f["aggro"] = false
                f["sees_now"] = false

func frames(n: int) -> void:
        for i in range(n):
                await get_tree().physics_frame

func _ready() -> void:
        print("=== STEP47 TEST (wall safety: heroes, foes, allies) ===")

        # ======= 1. враг обходит стену к герою, ни кадра в твёрдой клетке ======
        var d: Node2D = await load_dungeon("warrior")
        var w := find_wall(d, d.player.position)
        check("1а. найдена стена с полом по обе стороны (обход существует)",
                not w.is_empty())
        if not w.is_empty():
                calm_all(d)
                var foe: Dictionary = any_foe(d)
                var fnode: Node2D = foe["node"]
                fnode.position = w["back"]
                foe["home"] = fnode.position
                d.player.position = w["front"]
                foe["aggro"] = true            # погоня к герою
                foe["seen_pos"] = d.player.position
                foe["sees_now"] = false
                var reached := false
                var ever_solid := false
                for i in range(1800):
                        await get_tree().physics_frame
                        if FoeNav.tile_of(d, fnode.position) == Vector2i(-1, -1) \
                                        or d._tile_is_solid(fnode.position):
                                ever_solid = true
                        if fnode.position.distance_to(d.player.position) \
                                        <= float((foe["def"] as Dictionary).get("attack_range", 16)) * 1.2:
                                reached = true
                                break
                check("1б. враг ДОБРАЛСЯ до героя в обход стены", reached)
                check("1в. в погоне враг ни разу не был в твёрдой клетке", not ever_solid)
                foe["aggro"] = false

        # ======= 2. союзник обходит стену к врагу ==============================
        d.player.position = far_floor_point(d, d.player.position, 150.0)
        var w2 := find_wall(d, d.player.position)
        if w2.is_empty():
                check("2а. стена для союзника найдена", false)
        else:
                var foe2: Dictionary = any_foe(d)
                for other in d._foes:
                        if (other["node"] as Node2D) != (foe2["node"] as Node2D):
                                other["stun_until"] = Time.get_ticks_msec() + 1000000
                                other["aggro"] = false
                                other["sees_now"] = false
                                other["speed_override"] = 0.0
                                other["node"]["position"] = far_floor_point(d, d.player.position, 400.0)
                var ally: Dictionary = Minions.spawn_ally(d,
                        Minions.build_undead_rec(foe2["def"], 60))
                var anode: Node2D = ally["node"]
                d.player.position = w2["front"]
                anode.position = w2["front"]
                ally["last_good"] = anode.position
                (foe2["node"] as Node2D).position = w2["back"]   # враг ЗА стеной
                foe2["stun_until"] = Time.get_ticks_msec() + 1000000
                foe2["aggro"] = false
                foe2["sees_now"] = false
                foe2["speed_override"] = 0.0
                var ally_reached := false
                var ally_solid := false
                for i in range(900):
                        await get_tree().physics_frame
                        if d._tile_is_solid(anode.position):
                                ally_solid = true
                        var dist: float = anode.position.distance_to(
                                (foe2["node"] as Node2D).position)
                        if dist <= float(ally["attack_range"]) * 1.2:
                                ally_reached = true
                                break
                check("2а. союзник дошёл до врага ЗА СТЕНОЙ по обходу", ally_reached)
                check("2б. союзник ни разу не был в твёрдой клетке", not ally_solid)
                # убрать союзника и врага с краёв теста
                anode.queue_free()
                d._minions.erase(ally)

        # ======= 3. союзник догоняет героя за стеной ПО МАРШРУТУ (без телепорта)
        var w3 := find_wall(d, d.player.position)
        if w3.is_empty():
                check("3а. стена для догоняющего союзника найдена", false)
        else:
                var ally3: Dictionary = Minions.spawn_ally(d,
                        Minions.build_undead_rec(any_foe(d)["def"], 60))
                var anode3: Node2D = ally3["node"]
                d.player.position = w3["front"]
                anode3.position = w3["back"]   # за стеной от героя
                ally3["last_good"] = anode3.position
                # ШАГ 60: врагов уводим ПОСЛЕ установки союзника и ДАЛЬШЕ ОТ
                # СОЮЗНИКА (враг в радиусе CHASE_RANGE переключал его в
                # погоню вместо строя — как в step58-7а)
                for other in d._foes:
                        other["stun_until"] = Time.get_ticks_msec() + 1000000
                        other["aggro"] = false
                        other["sees_now"] = false
                        other["speed_override"] = 0.0
                        (other["node"] as Node2D).position = far_floor_point(d,
                                anode3.position, 400.0)
                var max_step := 0.0
                var ally_solid3 := false
                var caught := false
                var prev: Vector2 = anode3.position
                for i in range(900):
                        await get_tree().physics_frame
                        var step: float = anode3.position.distance_to(prev)
                        max_step = maxf(max_step, step)
                        prev = anode3.position
                        if d._tile_is_solid(anode3.position):
                                ally_solid3 = true
                        var home: Vector2 = Minions.rally_pos(d,
                                d._minions.find(ally3))
                        if i % 150 == 0:
                                print("  [dbg 3] f", i, " ally=", anode3.position,
                                        " home=", home, " dist=",
                                        anode3.position.distance_to(home),
                                        " path=", ally3.get("path", []).size(),
                                        " hero=", d.player.position)
                        if anode3.position.distance_to(home) <= Minions.FOLLOW_DIST + 4.0:
                                caught = true
                                break
                check("3а. союзник дошёл до героя за стеной (строй)", caught)
                check("3б. догонял МАРШРУТОМ, без телепорта-сквозняка (шаг кадра мал)",
                        max_step < 40.0)
                check("3в. союзник ни разу не был в твёрдой клетке", not ally_solid3)
                anode3.queue_free()
                d._minions.erase(ally3)

        # ======= 4. отбрасывание в стену гасится, враг на полу =================
        var foe4: Dictionary = any_foe(d)
        var fnode4: Node2D = foe4["node"]
        fnode4.position = far_floor_point(d, d.player.position, 120.0)
        d.player.position = fnode4.position + Vector2(0, 20)
        calm_all(d, foe4)
        foe4["stun_until"] = 0
        FoeAi.knockback_foe(d, foe4, 90.0)
        var kb_solid := false
        for i in range(120):
                await get_tree().physics_frame
                if d._tile_is_solid(fnode4.position):
                        kb_solid = true
        check("4. отбрасывание: враг не в твёрдой клетке (стена гасит импульс)",
                not kb_solid)

        # ======= 5. прыжок варвара садится на валидную точку пола ==============
        d.free()
        await get_tree().process_frame
        var b: Node2D = await load_dungeon("barbarian")
        calm_all(b)
        var target: Dictionary = any_foe(b)
        var tnode: Node2D = target["node"]
        tnode.position = far_floor_point(b, b.player.position, 60.0)
        target["stun_until"] = Time.get_ticks_msec() + 1000000
        b.player.position = free_near(b, tnode.position, 90.0)
        b._special_cd = 0.0
        b._on_special_pressed()   # Смертельный прыжок (пробел)
        check("5а. прыжок запущен на цель", not b._leap_flight.is_empty())
        # полёт — способность: дуга может идти НАД стеной, проверяем посадку
        await frames(40)
        print("  [dbg] leap: empty=", b._leap_flight.is_empty(),
                " hero=", b.player.position, " solid=",
                b._tile_is_solid(b.player.position), " hp=", Game.hp)
        check("5б. посадка прыжка — на валидной точке пола (не в стене)",
                b._leap_flight.is_empty()
                and not b._tile_is_solid(b.player.position))

        # ======= 6. страховка «в стене» у союзника =============================
        var ally6: Dictionary = Minions.spawn_ally(b,
                Minions.build_undead_rec(any_foe(b)["def"], 60))
        var anode6: Node2D = ally6["node"]
        # грубо вставляем союзника в твёрдую клетку (редкий выброс/скриптовый сдвиг)
        # ШАГ 59: нужен '#' С ПОЛОМ по соседству — первый попавшийся «#»
        # на новой генерации сидит в толще границы карты, и ближайший
        # пол дальше радиуса поиска страховки (free_spot_near)
        var wall_pos := Vector2.INF
        for y in range(2, DungeonBestiary.MAP_H - 2):
                for x in range(2, DungeonBestiary.MAP_W - 2):
                        if String(b._grid[y][x]) != "#":
                                continue
                        for off in [Vector2i(1, 0), Vector2i(-1, 0),
                                        Vector2i(0, 1), Vector2i(0, -1)]:
                                var nb: Vector2i = Vector2i(x, y) + off
                                if not DungeonBestiary.SOLID.contains(
                                                String(b._grid[nb.y][nb.x])):
                                        wall_pos = b.iso_pos(Vector2(x, y))
                                        break
                        if wall_pos.is_finite():
                                break
                if wall_pos.is_finite():
                        break
        anode6.position = wall_pos
        ally6.erase("last_good")
        await frames(6)
        check("6. страховка: союзник, оказавшийся в стене, вытянут на пол",
                not b._tile_is_solid(anode6.position))
        anode6.queue_free()
        b._minions.erase(ally6)

        print("STEP47 TEST: ПРОВАЛОВ: ", failures)
        await get_tree().process_frame
        get_tree().quit(failures > 0)

func free_near(d, around: Vector2, min_d: float) -> Vector2:
        for i in range(500):
                var p: Vector2 = around + Vector2(randf_range(-1, 1),
                        randf_range(-1, 1)).normalized() * randf_range(min_d, min_d + 30.0)
                if not d._tile_is_solid(p) and FoeNav.clear_at(d, p, 5.0):
                        return p
        return around + Vector2(0, -min_d)
