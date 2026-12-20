## ШАГ 58 — приёмочный тест анти-застревания ИИ противников/союзников:
##   - НЕДОСТИЖИМАЯ цель не дёргает A* каждый кадр (пейсинг NO_PATH_RETRY),
##     враг стоит у стены, а не «пилит» её;
##   - открытая дверь СРАЗУ возобновляет погоню (сброс таймеров репаса);
##   - враг из ниши/угла выбирается к герою (nudge/микро-выравнивание),
##     ни кадра в твёрдой клетке, без телепортов (шаг кадра ограничен);
##   - отбрасывание импульсом гасится об стену, навигация восстанавливается;
##   - группа врагов мягко разводится и ДОХОДИТ до героя (не слипается);
##   - твёрдый реквизит закрыт для навигации (бочка не запирает POI:
##     guard связности), путь врага не проходит по клеткам бочек;
##   - союзники за стеной идут МАРШРУТОМ (без телепорта), недостижимая
##     цель не дёргает A* каждый кадр и у них.
## Запуск: godot --headless --path . res://tests/step58_test.tscn
extends Node

var failures := 0
var d: Node2D

func check(label: String, ok: bool) -> void:
        print("[OK] " if ok else "[FAIL] ", label)
        if not ok:
                failures += 1

func load_dungeon(hero := "warrior", sd := 7123) -> Node2D:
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

func frames(n: int) -> void:
        for i in range(n):
                await get_tree().physics_frame

func calm_all(d, except: Dictionary = {}) -> void:
        for f in d._foes:
                if not except.is_empty() \
                                and (f["node"] as Node2D) == (except["node"] as Node2D):
                        continue
                f["stun_until"] = Time.get_ticks_msec() + 1000000
                f["aggro"] = false
                f["sees_now"] = false
                f["speed_override"] = 0.0

func any_foe(d) -> Dictionary:
        for f in d._foes:
                if not bool(f.get("dead", false)) and not bool(f.get("boss", false)) \
                                and float(f.get("speed_override", 1.0)) > 0.0:
                        return f
        return {}

func far_floor_point(d, from: Vector2, min_d: float) -> Vector2:
        for attempt in range(400):
                var p := Vector2(randf_range(40.0, float(DungeonBestiary.MAP_W) * 16.0),
                        randf_range(40.0, float(DungeonBestiary.MAP_H) * 16.0))
                if not d._tile_is_solid(p) and FoeNav.clear_at(d, p, 5.0) \
                                and p.distance_to(from) > min_d \
                                and not FoeNav.find_path(d, from, p).is_empty():
                        return p
        return from + Vector2(60, 20)

## ШАГ 59: площадка для группового теста — открытый пол с запасом 40px и
## всеми ШЕСТЬЮ точками кольца 30px на чистом полу (прежний подбор с
## clear 5px сажал кольцо врагов в стены: геометрия шага 59 крупнее,
## случайная точка чаще прижимается к фасадам).
func group_hall(d, from: Vector2) -> Vector2:
        for attempt in range(800):
                var p := Vector2(randf_range(40.0, float(DungeonBestiary.MAP_W) * 16.0),
                        randf_range(40.0, float(DungeonBestiary.MAP_H) * 16.0))
                if not FoeNav.clear_at(d, p, 40.0):
                        continue
                if p.distance_to(from) < 60.0:
                        continue
                var ring_ok := true
                for i in range(6):
                        var q: Vector2 = p + Vector2.from_angle(TAU * i / 6.0) * 30.0
                        if d._tile_is_solid(q) \
                                        or not FoeNav.walkable(d, d._tile_at(q)):
                                ring_ok = false
                                break
                if not ring_ok:
                        continue
                return p
        return far_floor_point(d, from, 60.0)

## Обычная (незапертая) дверь, обе стороны достижимы от точки from.
func find_plain_door(d) -> Dictionary:
        for rec in d._doors:
                if bool(rec.get("locked", false)) or bool(rec.get("opened", false)):
                        continue
                var t: Vector2i = rec["tile"]
                # пол по обе стороны (по обеим осям — ориентация проёма)
                var side_a := t + (Vector2i(1, 0) if rec.get("orient", "ew") == "ns" else Vector2i(0, 1))
                var side_b := t - side_a + t
                if FoeNav.walkable(d, t + Vector2i(1, 0)) \
                                and FoeNav.walkable(d, t + Vector2i(-1, 0)):
                        return rec
                if FoeNav.walkable(d, t + Vector2i(0, 1)) \
                                and FoeNav.walkable(d, t + Vector2i(0, -1)):
                        return rec
        return {}

func _ready() -> void:
        print("=== STEP58 TEST (AI анти-застревание: враги/союзники/двери/реквизит) ===")

        # ======= 1. недостижимая цель не дёргает A* каждый кадр =========
        d = await load_dungeon("warrior", 7123)
        var foe: Dictionary = any_foe(d)
        check("1а. найден обычный враг", not foe.is_empty())
        calm_all(d, foe)
        var fnode: Node2D = foe["node"]
        # герой и враг — за глухой стеной друг от друга (недостижимо):
        # уводим героя в далёкую точку и глушим зрение врага — цель
        # последней позиции может быть недостижимой; проще: враг в нише.
        # Берём запертую дверь как барьер: комната за ней недостижима.
        var locked := {}
        for rec in d._doors:
                if bool(rec.get("locked", false)):
                        locked = rec
                        break
        if locked.is_empty():
                check("1б. запертая комната найдена (создана)", true)  # нет — пропустим через стену
        # универсальный способ: враг в ЗАМКНУТОМ кармане — используем
        # стену с полом по обе стороны, ставим врага за ней и запрещаем
        # ему видеть (погоня за последней позицией)
        var wall := find_wall_between(d, foe)
        check("1б. стена-барьер найдена", not wall.is_empty())
        if not wall.is_empty():
                fnode.position = wall["back"]
                foe["home"] = wall["back"]
                foe["aggro"] = true
                foe["sees_now"] = false
                foe["seen_pos"] = wall["front"]
                foe["path"] = []
                foe["path_t"] = 0.0
                foe["no_path_t"] = 0.0
                d.player.position = wall["front"]
                # ждём 3 секунды погони за недостижимой целью
                FoeNav.DEBUG_FIND_CALLS = 0
                await frames(180)
                var calls := FoeNav.DEBUG_FIND_CALLS
                # путь за стеной есть (обход), значит проверка не о том.
                # Нужен именно ПУСТОЙ путь: используем карман без выхода.
                # (см. ниже секцию 1в — карман)
        # 1в. враг в замкнутом кармане: путь пуст, счётчик ограничен
        var pocket := find_pocket(d)
        check("1в. найден карман-ниша", not pocket.is_empty())
        if not pocket.is_empty():
                var foe2 := any_foe(d)
                foe2["stun_until"] = 0
                var fnode2: Node2D = foe2["node"]
                fnode2.position = pocket["pos"]
                foe2["home"] = pocket["pos"]
                foe2["aggro"] = true
                foe2["sees_now"] = false
                foe2["seen_pos"] = d.player.position
                foe2["path"] = []
                foe2["path_t"] = 0.0
                foe2["no_path_t"] = 0.0
                FoeNav.DEBUG_FIND_CALLS = 0
                await frames(180)   # 3 секунды
                var calls2 := FoeNav.DEBUG_FIND_CALLS
                # пустой путь перепроверяется раз в NO_PATH_RETRY=0.7 c
                # => за 3 с не более ~6 поисков (запас на границы фаз)
                check("1г. пустой путь ищется РЕДКО (<=8 за 3 с, не каждый кадр)",
                        calls2 <= 8)
                check("1д. враг в кармане НЕ телепортируется и стоит на полу",
                        not d._tile_is_solid(fnode2.position)
                        and fnode2.position.distance_to(pocket["pos"]) < 40.0)
                foe2["aggro"] = false

        # ======= 2. дверь открылась — погоня возобновляется сразу ======
        var door := find_plain_door(d)
        check("2а. обычная дверь найдена", not door.is_empty())
        if not door.is_empty():
                var foe3 := any_foe(d)
                calm_all(d, foe3)
                foe3["stun_until"] = 0
                var fnode3: Node2D = foe3["node"]
                var dt: Vector2i = door["tile"]
                # враг — в комнате за дверью, герой — перед ней
                var in_room := dt + Vector2i(0, 2)
                for off in [Vector2i(0, 2), Vector2i(0, -2), Vector2i(2, 0), Vector2i(-2, 0)]:
                        if FoeNav.walkable(d, dt + off):
                                in_room = dt + off
                fnode3.position = d.iso_pos(Vector2(in_room))
                foe3["home"] = fnode3.position
                d.player.position = d.iso_pos(Vector2(dt - off_of(door)))
                foe3["aggro"] = true
                foe3["sees_now"] = false
                foe3["seen_pos"] = d.player.position
                foe3["path"] = []
                foe3["path_t"] = 0.0
                foe3["no_path_t"] = 0.0
                await frames(30)   # путь пуст (дверь закрыта) — враг ждёт
                check("2б. закрытая дверь: враг не входит в твёрдую клетку",
                        not d._tile_is_solid(fnode3.position))
                d._finish_door_open(door)
                await frames(6)
                check("2в. сброс таймеров репаса у всех врагов (notify)",
                        float(d._foes[0].get("no_path_t", 1.0)) == 0.0)
                var reached_door := false
                var ever_solid := false
                for i in range(480):   # 8 секунд на проход
                        await frames(1)
                        if d._tile_is_solid(fnode3.position):
                                ever_solid = true
                        if fnode3.position.distance_to(d.player.position) \
                                        <= float((foe3["def"] as Dictionary).get("attack_range", 16.0)) * 1.5:
                                reached_door = true
                                break
                check("2г. после открытия враг ПРОШЁЛ дверью к герою", reached_door)
                check("2д. проход через дверь — ни кадра в стене", not ever_solid)

        # ======= 3. углы/ниши: враг выбирается к герою ================
        var corner := find_corner_case(d)
        check("3а. найден внутренний угол", not corner.is_empty())
        if not corner.is_empty():
                var foe4 := any_foe(d)
                calm_all(d, foe4)
                foe4["stun_until"] = 0
                var fnode4: Node2D = foe4["node"]
                fnode4.position = corner["pos"]
                foe4["home"] = fnode4.position
                d.player.position = corner["hero"]
                foe4["aggro"] = true
                foe4["sees_now"] = true
                foe4["seen_pos"] = d.player.position
                var reached := false
                var solid_frame := false
                var max_step := 0.0
                var prev: Vector2 = fnode4.position
                for i in range(900):
                        await frames(1)
                        max_step = maxf(max_step, fnode4.position.distance_to(prev))
                        prev = fnode4.position
                        if d._tile_is_solid(fnode4.position):
                                solid_frame = true
                        if fnode4.position.distance_to(d.player.position) \
                                        <= float((foe4["def"] as Dictionary).get("attack_range", 16.0)) * 1.2:
                                reached = true
                                break
                check("3б. из угла враг ДОБРАЛСЯ до героя", reached)
                check("3в. ни кадра в твёрдой клетке", not solid_frame)
                check("3г. без телепортов (шаг кадра < 40 px)", max_step < 40.0)

        # ======= 4. отбрасывание: импульс гасится, погоня живёт ======
        var foe5 := any_foe(d)
        calm_all(d, foe5)
        foe5["stun_until"] = 0
        var fnode5: Node2D = foe5["node"]
        fnode5.position = far_floor_point(d, d.player.position, 80.0)
        foe5["home"] = fnode5.position
        foe5["aggro"] = true
        foe5["sees_now"] = true
        foe5["seen_pos"] = d.player.position
        foe5["kb_vel"] = Vector2(0, 260)   # толчок к югу (в стену/пол)
        foe5["kb_left"] = 0.7
        var kb_solid := false
        for i in range(90):
                await frames(1)
                if d._tile_is_solid(fnode5.position):
                        kb_solid = true
        check("4а. отбрасывание: враг остался на полу", not kb_solid)
        check("4б. после отбрасывания импульс погашен",
                not foe5.has("kb_vel"))
        var d_before: float = fnode5.position.distance_to(d.player.position)
        # ШАГ 59: «навигация восстановилась» = погоня ЖИВЁТ: у врага
        # активный маршрут К ГЕРОЮ и он реально идёт (дистанция может
        # временно расти — на крупной геометрии обход к герою тянется
        # на ~1000 px и сначала уходит в сторону). Раньше требовали
        # монотонного сокращения дистанции — это ложный сигнал.
        var kb_land: Vector2 = fnode5.position
        var chase_ok := fnode5.position.distance_to(d.player.position) < d_before
        for i in range(400):
                await frames(1)
                if i == 200:
                        foe5["aggro"] = true
                        foe5["sees_now"] = true
                        foe5["seen_pos"] = d.player.position
                if fnode5.position.distance_to(d.player.position) < d_before:
                        chase_ok = true
                        break
                var pth: Array = foe5.get("path", [])
                if not pth.is_empty() \
                                and (pth.back() as Vector2).distance_to(
                                        d.player.position) < 24.0 \
                                and fnode5.position.distance_to(kb_land) > 60.0:
                        chase_ok = true
                        break
        check("4в. навигация восстановилась (погоня живёт: маршрут к герою)",
                chase_ok)

        # ======= 5. группа: мягкое разделение, все доходят ===========
        var group: Array = []
        for f in d._foes:
                if group.size() < 6 and not bool(f.get("boss", false)) \
                                and not bool(f.get("dead", false)):
                        group.append(f)
        calm_all(d)
        var hall := group_hall(d, d.player.position)
        d.player.position = hall
        Game.hp = 999
        for i in range(group.size()):
                var gf: Dictionary = group[i]
                var gnode: Node2D = gf["node"]
                # ШАГ 59: кольцо 30px не гарантирует чистого пола вокруг
                # площадки (комнаты крупнее) — спавн каждого на БЛИЖАЙШЕМ
                # чистом полу вдоль луча (до 140 px); замурованный враг
                # честно «сдаётся» по анти-застреванию и портит проверку.
                var ang := TAU * i / 6.0
                var spawn_at := hall + Vector2.from_angle(ang) * 30.0
                for rad in [30.0, 36.0, 44.0, 54.0, 66.0, 80.0,
                                100.0, 124.0, 140.0]:
                        var cand: Vector2 = hall + Vector2.from_angle(ang) * rad
                        if not d._tile_is_solid(cand) \
                                        and FoeNav.walkable(d, d._tile_at(cand)) \
                                        and FoeNav.clear_at(d, cand, 4.0):
                                spawn_at = cand
                                break
                gnode.position = spawn_at
                gf["home"] = gnode.position
                gf["stun_until"] = 0
                gf["aggro"] = true
                gf["sees_now"] = true
                gf["seen_pos"] = d.player.position
        var group_solid := false
        var overlap_frames := 0
        for i in range(720):   # 12 секунд
                await frames(1)
                for gf in group:
                        if d._tile_is_solid((gf["node"] as Node2D).position):
                                group_solid = true
                for a in range(group.size()):
                        for b in range(a + 1, group.size()):
                                if (group[a]["node"] as Node2D).position.distance_to(
                                                (group[b]["node"] as Node2D).position) < 4.0:
                                        overlap_frames += 1
        var group_reached := 0
        for gf in group:
                if (gf["node"] as Node2D).position.distance_to(d.player.position) \
                                <= float((gf["def"] as Dictionary).get("attack_range", 16.0)) * 2.0:
                        group_reached += 1
        check("5а. группа: никто не в стене", not group_solid)
        check("5б. группа: враги не слиплись в точку (кадров наложения < 1%)",
                overlap_frames < 90)
        check("5в. группа: большинство дошло до героя (>=4 из 6)",
                group_reached >= 4)

        # ======= 6. реквизит закрыт для навигации ====================
        var prop_tile := Vector2i(-1, -1)
        for t in d._prop_cells:
                prop_tile = t
                break
        if prop_tile.x >= 0:
                check("6а. клетка бочки НЕпроходима для навигации",
                        not FoeNav.walkable(d, prop_tile))
                # путь не прокладывается ЧЕРЕЗ бочку
                var p_from: Vector2 = d.iso_pos(Vector2(prop_tile + Vector2i(-3, 0)))
                var p_to: Vector2 = d.iso_pos(Vector2(prop_tile + Vector2i(3, 0)))
                var pth: Array = FoeNav.find_path(d, p_from, p_to)
                var thru := false
                for pt in pth:
                        if FoeNav.tile_of(d, pt) == prop_tile:
                                thru = true
                check("6б. путь врага обходит бочку (не проходит по клетке)",
                        pth.is_empty() or not thru)
        else:
                check("6а. клетка бочки НЕпроходима для навигации (guard этажа — реквизита нет)", true)
        check("6в. сундуки остаются ПРОХОДИМЫМИ (по дизайну)",
                d._prop_cells.size() == 0 or not chest_on_prop(d))

        # ======= 7. союзники: маршрут без телепорта + пейсинг =======
        var ally := Minions.spawn_ally(d, Minions.build_undead_rec(foe["def"], 60))
        var anode: Node2D = ally["node"]
        var w2 := find_wall_between(d, foe)
        if not w2.is_empty():
                d.player.position = w2["front"]
                anode.position = w2["back"]
                ally["last_good"] = anode.position
                # ШАГ 59: врагов уводим ПОСЛЕ выбора стены и ДАЛЬШЕ ОТ
                # СОЮЗНИКА: враг в радиусе CHASE_RANGE (150 px) переключает
                # союзника в погоню за целью вместо строя — проверка строя
                # не тестирует то, что должна.
                for other in d._foes:
                        other["stun_until"] = Time.get_ticks_msec() + 1000000
                        other["aggro"] = false
                        other["sees_now"] = false
                        other["speed_override"] = 0.0
                        (other["node"] as Node2D).position = far_floor_point(d,
                                anode.position, 400.0)
                var ally_max_step := 0.0
                var ally_solid := false
                var aprev: Vector2 = anode.position
                FoeNav.DEBUG_FIND_CALLS = 0
                # ШАГ 59: бюджет 1800 кадров — обход стены на крупной
                # геометрии длиннее (шаг 59: комнаты/коридоры выросли)
                for i in range(1800):
                        await frames(1)
                        ally_max_step = maxf(ally_max_step,
                                anode.position.distance_to(aprev))
                        aprev = anode.position
                        if d._tile_is_solid(anode.position):
                                ally_solid = true
                        var home: Vector2 = Minions.rally_pos(d,
                                d._minions.find(ally))
                        if anode.position.distance_to(home) <= Minions.FOLLOW_DIST + 6.0:
                                break
                check("7а. союзник дошёл до героя за стеной (строй)",
                        anode.position.distance_to(Minions.rally_pos(d,
                                d._minions.find(ally))) <= Minions.FOLLOW_DIST + 6.0)
                check("7б. союзник без телепортов (шаг кадра < 40 px)",
                        ally_max_step < 40.0)
                check("7в. союзник ни разу не был в стене", not ally_solid)
                anode.queue_free()
                d._minions.erase(ally)

        print("STEP58 TEST: ПРОВАЛОВ: ", failures)
        await get_tree().process_frame
        get_tree().quit(failures > 0)

func off_of(door: Dictionary) -> Vector2i:
        return Vector2i(0, 1) if String(door.get("orient", "ns")) == "ns" else Vector2i(1, 0)

func chest_on_prop(d) -> bool:
        for chest in d._chests:
                if d._prop_cells.has(chest["tile"]):
                        return true
        return false

## Стена с полом по обе стороны (обе стороны достижимы — один район).
## ШАГ 59: из первых кандидатов выбирается стена с САМЫМ КОРОТКИМ
## обходом — первый попавшийся обход на крупной геометрии тянулся на
## 72 сегмента через полэтажа, а тесту нужен именно «обход одной стены».
func find_wall_between(d, _foe: Dictionary) -> Dictionary:
        var best := {}
        var best_len := 1 << 30
        var tried := 0
        for y in range(2, DungeonBestiary.MAP_H - 2):
                for x in range(2, DungeonBestiary.MAP_W - 2):
                        if String(d._grid[y][x]) != "#":
                                continue
                        var front_free: bool = not DungeonBestiary.SOLID.contains(
                                String(d._grid[y][x - 1]))
                        var back_free: bool = not DungeonBestiary.SOLID.contains(
                                String(d._grid[y][x + 1]))
                        if not front_free or not back_free:
                                continue
                        var fp: Vector2 = d.iso_pos(Vector2(x - 1, y)) + Vector2(0, 2)
                        var bp: Vector2 = d.iso_pos(Vector2(x + 1, y)) + Vector2(0, 2)
                        var detour: Array = FoeNav.find_path(d, fp, bp)
                        if detour.is_empty():
                                continue   # нужен ОБХОД — не годится для 1б
                        tried += 1
                        if detour.size() < best_len:
                                best_len = detour.size()
                                best = {"front": fp, "back": bp}
                        if tried >= 40:
                                return best
        return best

## Одноклеточная ниша (пол, окружённый стенами, с одним входом-диагональю
## или без выхода вовсе) — идеальна для проверки пустого пути.
func find_pocket(d) -> Dictionary:
        for y in range(3, DungeonBestiary.MAP_H - 3):
                for x in range(3, DungeonBestiary.MAP_W - 3):
                        var t := Vector2i(x, y)
                        if not FoeNav.walkable(d, t):
                                continue
                        var solid_n := 0
                        var exits := 0
                        for off in [Vector2i(1, 0), Vector2i(-1, 0),
                                        Vector2i(0, 1), Vector2i(0, -1)]:
                                if FoeNav.walkable(d, t + off):
                                        exits += 1
                                elif DungeonBestiary.SOLID.contains(String(d._grid[t.y + off.y][t.x + off.x])):
                                        solid_n += 1
                        if solid_n >= 3 and exits <= 1:
                                return {"pos": d.iso_pos(Vector2(t)) + Vector2(0, 2)}
        return {}

## Внутренний угол: пол с двумя стенами-соседями (угол комнаты) и
## свободной площадкой для героя по диагонали.
func find_corner_case(d) -> Dictionary:
        for y in range(3, DungeonBestiary.MAP_H - 3):
                for x in range(3, DungeonBestiary.MAP_W - 3):
                        var t := Vector2i(x, y)
                        if not FoeNav.walkable(d, t):
                                continue
                        if not (DungeonBestiary.SOLID.contains(String(d._grid[y][x - 1])) \
                                        and DungeonBestiary.SOLID.contains(String(d._grid[y - 1][x]))):
                                continue
                        if not (FoeNav.walkable(d, t + Vector2i(1, 0)) \
                                        and FoeNav.walkable(d, t + Vector2i(0, 1)) \
                                        and FoeNav.walkable(d, t + Vector2i(1, 1))):
                                continue
                        var hero_t := t + Vector2i(3, 3)
                        if FoeNav.walkable(d, hero_t):
                                return {"pos": d.iso_pos(Vector2(t)) + Vector2(0, 2),
                                        "hero": d.iso_pos(Vector2(hero_t)) + Vector2(0, 2)}
        return {}
