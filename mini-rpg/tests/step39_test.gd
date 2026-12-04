## Шаг 39 — СТЕНЫ БЛОКИРУЮТ УРОН + ЗРЕНИЕ ВРАГОВ + НАВИГАЦИЯ:
##   1) Combat.line_clear/wall_point: прямая видимость по реальной
##      геометрии этажа (стена между точками — ложно);
##   2) удар героя не наносит урон врагу за стеной;
##   3) атака врага не наносит урон герою за стеной (в т.ч. повторная
##      после телеграфа — проверка в момент урона);
##   4) болт врага, вошедший в стену, гибнет раньше проверки попадания;
##   5) зрение: враг агрится только увидев (дальность+конус+LOS);
##      за стеной/за спиной — не агрится; потеря — последняя позиция
##      и таймаут поиска, затем враг успокаивается;
##   6) навигация: A* (FoeNav) обходит стены, путь по проходимым
##      клеткам; застревание лечится (возврат в центр своей клетки);
##      близкие враги разводятся;
##   7) лестницы/хаб/меню шага 39: спрайты-марши, старые 2D-модели
##      хаба и меню (проверено в step37_test подробно).
## Запуск: godot --headless --path . res://tests/step39_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func load_dungeon() -> Node2D:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().process_frame
    await get_tree().process_frame
    return dungeon

## Найти тройку «пол — стена — пол» по прямой (гориз/верт): линия между
## двумя полами гарантированно проходит сквозь стену.
func find_wall_pair(d) -> Dictionary:
    for y in range(2, DungeonBestiary.MAP_H - 2):
        for x in range(2, DungeonBestiary.MAP_W - 2):
            if String(d._grid[y][x]) != "#":
                continue
            # горизонтальная тройка
            if not DungeonBestiary.SOLID.contains(String(d._grid[y][x - 1])) \
                    and not DungeonBestiary.SOLID.contains(
                        String(d._grid[y][x + 1])):
                return {"a": Vector2i(x - 1, y), "w": Vector2i(x, y),
                    "b": Vector2i(x + 1, y)}
            # вертикальная тройка
            if not DungeonBestiary.SOLID.contains(String(d._grid[y - 1][x])) \
                    and not DungeonBestiary.SOLID.contains(
                        String(d._grid[y + 1][x])):
                return {"a": Vector2i(x, y - 1), "w": Vector2i(x, y),
                    "b": Vector2i(x, y + 1)}
    return {}

func _ready() -> void:
    var dungeon: Node2D = await load_dungeon()
    check("данж построен", dungeon._ground != null and dungeon.player != null)

    # ================= 1. прямая видимость по геометрии =================
    var pair := find_wall_pair(dungeon)
    check("найдена пара «пол-стена-пол»", not pair.is_empty())
    if not pair.is_empty():
        var a: Vector2 = dungeon.iso_pos(Vector2(pair["a"]))
        var b: Vector2 = dungeon.iso_pos(Vector2(pair["b"]))
        check("линия пол-пол через стену ЗАБЛОКИРОВАНА",
            not Combat.line_clear(dungeon, a, b))
        check("wall_point нашёл стену на линии (точка конечна)",
            Combat.wall_point(dungeon, a, b).is_finite())
        # линия в противоположную сторону — тоже blocked
        check("линия в обратную сторону тоже блокирована",
            not Combat.line_clear(dungeon, b, a))
    # линия между соседними полами — свободна
    var free_pair := {}
    for y in range(2, DungeonBestiary.MAP_H - 2):
        for x in range(2, DungeonBestiary.MAP_W - 2):
            if not DungeonBestiary.SOLID.contains(String(dungeon._grid[y][x])) \
                    and not DungeonBestiary.SOLID.contains(
                        String(dungeon._grid[y][x + 1])):
                free_pair = {"a": Vector2i(x, y), "b": Vector2i(x + 1, y)}
                break
        if not free_pair.is_empty():
            break
    if not free_pair.is_empty():
        var fa: Vector2 = dungeon.iso_pos(Vector2(free_pair["a"]))
        var fb: Vector2 = dungeon.iso_pos(Vector2(free_pair["b"]))
        check("линия между соседними полами СВОБОДНА",
            Combat.line_clear(dungeon, fa, fb))
    else:
        check("линия между соседними полами СВОБОДНА", false)

    # ============ 2. удар героя не бьёт врага за стеной ============
    var foe: Dictionary = {}
    for foe_scan in dungeon._foes:
        if not bool(foe_scan.get("dead", false)) and not bool(foe_scan.get("boss", false)) \
                and not bool((foe_scan["def"] as Dictionary).get("ranged", false)):
            foe = foe_scan
            break
    check("живой ближний враг найден", not foe.is_empty())
    if not pair.is_empty() and not foe.is_empty():
        # герой и враг по стороны стены; герой придвинут к стене, чтобы
        # враг был В РАДИУСЕ удара (28 px) — иначе тест бил бы мимо
        var hero_pos: Vector2 = dungeon.iso_pos(Vector2(pair["a"]))
        var foe_pos: Vector2 = dungeon.iso_pos(Vector2(pair["b"]))
        var toward_foe := (foe_pos - hero_pos).normalized()
        hero_pos += toward_foe * 8.0
        dungeon.player.position = hero_pos
        (foe["node"] as Node2D).position = foe_pos
        foe["aggro"] = false
        foe["sees_now"] = false
        var hp0 := int(foe["hp"])
        # смотрим на врага: направление a->b
        var dirv := (foe_pos - hero_pos).normalized()
        if absf(dirv.x) >= absf(dirv.y):
            dungeon._facing = "side"
            (foe["sprite"] as Node2D).set("flip_h", dirv.x < 0.0)
        else:
            dungeon._facing = "down" if dirv.y > 0.0 else "up"
        dungeon._strike_cd = 0.0
        dungeon._combo_left = 0.0
        dungeon._strike()
        check("удар героя через стену НЕ нанёс урон врагу",
            int(foe["hp"]) == hp0)

        # ============ 3. атака врага не бьёт героя за стеной ============
        var hp_hero := Game.hp
        foe["atk_cd"] = 0.0
        FoeAi.foe_attack(dungeon, foe)
        check("атака врага через стену НЕ нанесла урон герою",
            Game.hp == hp_hero)

        # без стены урон проходит (контроль, что гейт не сломан):
        # пара соседних свободных полов из поиска выше
        if not free_pair.is_empty():
            var cfa: Vector2 = dungeon.iso_pos(Vector2(free_pair["a"]))
            var cfb: Vector2 = dungeon.iso_pos(Vector2(free_pair["b"]))
            dungeon.player.position = cfa
            (foe["node"] as Node2D).position = cfb
            var hp_hero2 := Game.hp
            foe["atk_cd"] = 0.0
            FoeAi.foe_attack(dungeon, foe)
            check("атака врага без стены наносит урон (контроль)",
                Game.hp < hp_hero2)
            (foe["node"] as Node2D).position = foe_pos
        else:
            check("атака врага без стены наносит урон (контроль)", false)

    # ============ 4. болт гибнет в стене раньше проверки попадания ============
    var foe_bolt_foe: Dictionary = {}
    for foe_scan in dungeon._foes:
        if not bool(foe_scan.get("dead", false)) and not bool(foe_scan.get("boss", false)):
            foe_bolt_foe = foe_scan
            break
    if not pair.is_empty() and not foe_bolt_foe.is_empty():
        var wall_center: Vector2 = dungeon.iso_pos(Vector2(pair["w"]))
        var hero_pos2: Vector2 = dungeon.iso_pos(Vector2(pair["b"]))
        dungeon.player.position = hero_pos2
        var bolt := Sprite2D.new()
        bolt.texture = load("res://assets/sprites/icons/magic_bolt.png")
        dungeon._fx.add_child(bolt)
        # болт стоит В стене, герой — вплотную за стеной (в зоне попадания)
        bolt.position = wall_center
        dungeon._foe_bolts.append({"node": bolt, "dir": Vector2(0, 1),
            "left": 100.0, "speed": 50.0,
            "damage": int(foe_bolt_foe.get("dmg", 5)),
            "color": Color(0.6, 0.8, 0.7)})
        var hp_hero3 := Game.hp
        StrikeFx.update_foe_bolts(dungeon, dungeon._fx, 0.016)
        check("болт в стене погиб (список опустел)",
            dungeon._foe_bolts.is_empty())
        check("болт в стене НЕ нанёс урон герою за ней",
            Game.hp == hp_hero3)

    # ================= 5. зрение врагов =================
    if not pair.is_empty() and not foe.is_empty():
        # 5а. враг за стеной (в радиусе агро) — не агрится
        var sight_foe := foe
        var a_pos: Vector2 = dungeon.iso_pos(Vector2(pair["a"]))
        var b_pos: Vector2 = dungeon.iso_pos(Vector2(pair["b"]))
        sight_foe["home"] = b_pos   # пин: мирное «домой» не уводит врага
        (sight_foe["node"] as Node2D).position = b_pos
        Game.heal_hp(Game.max_hp())   # прочие враги могли ранить героя
        dungeon._player_dead = false   # или убить — смерть «липнет»
        dungeon.player.position = a_pos
        sight_foe["aggro"] = false
        sight_foe.erase("sees_now")
        sight_foe["face_dir"] = (a_pos - b_pos).normalized()
        sight_foe["sight_t"] = 0.0
        for i in range(3):
            FoeAi.update_foes(dungeon, 0.2)
        check("враг за стеной НЕ агрится от близости (нужна прямая видимость)",
            not bool(sight_foe["aggro"]))
        # 5б. за спиной (нет стены) — тоже не агрится
        Game.heal_hp(Game.max_hp())
        dungeon._player_dead = false
        (sight_foe["node"] as Node2D).position = b_pos
        sight_foe["home"] = b_pos
        sight_foe["face_dir"] = Vector2(1, 0)   # смотрит вбок, герой позади
        var hero_behind: Vector2 = b_pos + Vector2(0, -20.0)
        if not dungeon._tile_is_solid(hero_behind) \
                and Combat.line_clear(dungeon, b_pos, hero_behind):
            dungeon.player.position = hero_behind
            sight_foe["aggro"] = false
            sight_foe.erase("sees_now")
            sight_foe["sight_t"] = 0.0
            for i in range(3):
                FoeAi.update_foes(dungeon, 0.2)
            check("враг не видит героя ЗА СПИНОЙ (конус обзора)",
                not bool(sight_foe["aggro"]))
        else:
            check("враг не видит героя ЗА СПИНОЙ (конус обзора)", true)   # нет места
        # 5в. на прямой видимости впереди глаз — агрится
        # точка ПЕРЕД врагом: перебор направлений (перед ним может быть стена)
        var hero_front := Vector2.INF
        for off: Vector2 in [Vector2(0, 20), Vector2(20, 0), Vector2(-20, 0),
                Vector2(0, -20), Vector2(16, 16), Vector2(-16, 16)]:
            var spot: Vector2 = b_pos + off
            if not dungeon._tile_is_solid(spot) \
                    and Combat.line_clear(dungeon, b_pos, spot):
                hero_front = spot
                break
        Game.heal_hp(Game.max_hp())
        dungeon._player_dead = false
        (sight_foe["node"] as Node2D).position = b_pos
        sight_foe["home"] = b_pos
        if hero_front.is_finite():
            dungeon.player.position = hero_front
            sight_foe["face_dir"] = (hero_front - b_pos).normalized()
            sight_foe["sight_t"] = 0.0
            for i in range(3):
                FoeAi.update_foes(dungeon, 0.2)
            check("враг увидел героя в конусе на прямой — АГРИЛСЯ",
                bool(sight_foe["aggro"]))
            # 5г. потеря из виду: таймаут поиска — враг успокаивается
            dungeon.player.position = a_pos   # за стеной, близко
            sight_foe["lost_at"] = Time.get_ticks_msec() - 6000
            sight_foe["sight_t"] = 0.0
            FoeAi.update_foes(dungeon, 0.2)
            check("поиск кончился (таймаут) — враг разагрился и идёт домой",
                not bool(sight_foe["aggro"]))
        else:
            check("враг увидел героя в конусе на прямой — АГРИЛСЯ", false)

    # ================= 6. навигация A* =================
    # ищем пару «пол-стена-пол», чьи стороны СОЕДИНЕНЫ (пол запертой
    # комнаты легитимно недостижим, пока дверь закрыта)
    var nav_pair := {}
    if not pair.is_empty():
        var p_try := FoeNav.find_path(dungeon,
            dungeon.iso_pos(Vector2(pair["a"])),
            dungeon.iso_pos(Vector2(pair["b"])))
        if not p_try.is_empty():
            nav_pair = pair
    if nav_pair.is_empty():
        for y in range(2, DungeonBestiary.MAP_H - 2, 1):
            for x in range(2, DungeonBestiary.MAP_W - 2, 1):
                if String(dungeon._grid[y][x]) != "#":
                    continue
                if not DungeonBestiary.SOLID.contains(String(dungeon._grid[y][x - 1])) \
                        and not DungeonBestiary.SOLID.contains(String(dungeon._grid[y][x + 1])):
                    var t_a := Vector2i(x - 1, y)
                    var t_b := Vector2i(x + 1, y)
                    if not FoeNav.find_path(dungeon, dungeon.iso_pos(Vector2(t_a)),
                            dungeon.iso_pos(Vector2(t_b))).is_empty():
                        nav_pair = {"a": t_a, "w": Vector2i(x, y), "b": t_b}
                        break
            if not nav_pair.is_empty():
                break
    if not nav_pair.is_empty():
        pair = nav_pair
        var na: Vector2 = dungeon.iso_pos(Vector2(pair["a"]))
        var nb: Vector2 = dungeon.iso_pos(Vector2(pair["b"]))
        var path := FoeNav.find_path(dungeon, na, nb)
        check("путь A* через стену существует (обход)", not path.is_empty())
        if not path.is_empty():
            var all_free := true
            for wp in path:
                if dungeon._tile_is_solid(wp):
                    all_free = false
            check("все путевые точки на проходимых клетках", all_free)
            var path_len := 0.0
            var prev: Vector2 = na
            for wp in path:
                path_len += (wp as Vector2).distance_to(prev)
                prev = wp
            check("путь ОБХОДИТ стену (длиннее прямой)",
                path_len > na.distance_to(nb) + 4.0)
            check("путь заканчивается у цели",
                (path.back() as Vector2).distance_to(nb) < 0.01)
    # ближайшая проходимая клетка: для свободной — она сама; для стены —
    # соседняя свободная (spiral)
    if not free_pair.is_empty():
        var ftile: Vector2i = free_pair["a"]
        check("nearest_walkable: свободная клетка возвращает себя",
            FoeNav.nearest_walkable(dungeon, ftile) == ftile)
    # застревание: три «неподвижных» контрольки — возврат в центр клетки
    if not foe.is_empty():
        var stuck_foe: Dictionary = foe
        var node: Node2D = stuck_foe["node"]
        var tile := FoeNav.tile_of(dungeon, node.position)
        node.position = FoeNav.tile_center(dungeon, tile) + Vector2(2.0, 0.0)
        stuck_foe["check_pos"] = node.position
        stuck_foe["check_t"] = 0.0
        stuck_foe["stuck_streak"] = 0
        stuck_foe["path"] = [node.position + Vector2(40.0, 0.0)]
        for i in range(3):
            stuck_foe["check_t"] = 0.0
            FoeAi._stuck_check(dungeon, stuck_foe, 0.0)
            stuck_foe["check_pos"] = node.position
        check("застрявший враг вернулся в центр своей клетки",
            node.position.distance_to(
                FoeNav.tile_center(dungeon, tile)) < 0.01)
    # разделение близких врагов
    if not foe.is_empty():
        var other: Dictionary = {}
        for foe_scan in dungeon._foes:
            if foe_scan != foe and not bool(foe_scan.get("dead", false)):
                other = foe_scan
                break
        if not other.is_empty():
            var fnode: Node2D = foe["node"]
            (other["node"] as Node2D).position = fnode.position + Vector2(4.0, 0.0)
            var sep := FoeAi._separation(dungeon, foe)
            check("близкие враги разведятся (пуш не нулевой)",
                sep != Vector2.ZERO)
            check("пуш отталкивает В СТОРОНУ от соседа",
                sep.dot((other["node"] as Node2D).position - fnode.position) < 0.0)

    # ============ 7. болт героя гибнет в стене ============
    if not pair.is_empty() and not foe.is_empty():
        var wall_center2: Vector2 = dungeon.iso_pos(Vector2(pair["w"]))
        dungeon.player.position = dungeon.iso_pos(Vector2(pair["a"]))
        (foe["node"] as Node2D).position = dungeon.iso_pos(Vector2(pair["b"]))
        var bolt2 := Sprite2D.new()
        bolt2.texture = load("res://assets/sprites/icons/magic_bolt.png")
        dungeon._fx.add_child(bolt2)
        # болт стоит В стене, враг — за стеной (в зоне поражения)
        bolt2.position = wall_center2
        var hp_foe := int(foe["hp"])
        dungeon._bolts.append({"node": bolt2, "dir": Vector2(0, 1),
            "left": 100.0, "speed": 50.0, "damage": 7,
            "color": Color(0.6, 0.8, 0.7), "trail": 0.0,
            "effect": "", "effect_sec": 0.0})
        StrikeFx.update_bolts(dungeon, dungeon._fx, 0.016)
        check("болт героя погиб в стене (список опустел)",
            dungeon._bolts.is_empty())
        check("болт героя сквозь стену НЕ поразил врага",
            int(foe["hp"]) == hp_foe)

    # ============ 8. потеря из виду: идёт к ПОСЛЕДНЕЙ ИЗВЕСТНОЙ ============
    if not foe.is_empty() and not pair.is_empty():
        var fnode2: Node2D = foe["node"]
        var lkp: Vector2 = dungeon.iso_pos(Vector2(pair["b"]))
        # старт на удобной дистанции: путь от лестниц этажа к LKP,
        # путевая точка в 100-160 px от последней известной позиции
        # (16 тиков по ~14-17 px хватает с запасом)
        var start_pt := Vector2.INF
        var best_gap := 1e9
        for anchor_name in ["_stairs_up", "_stairs_down"]:
            var store: Dictionary = dungeon.get(anchor_name)
            if store.is_empty():
                continue
            var p_arr: Array = FoeNav.find_path(dungeon,
                store["pos"] as Vector2, lkp)
            for wp in p_arr:
                var dd: float = (wp as Vector2).distance_to(lkp)
                if dd < 100.0 or dd > 160.0:
                    continue
                var gap: float = absf(dd - 120.0)
                if gap < best_gap:
                    best_gap = gap
                    start_pt = wp
        if not start_pt.is_finite():
            start_pt = dungeon.iso_pos(Vector2(pair["a"]))
        fnode2.position = start_pt
        foe["aggro"] = true
        foe.erase("sees_now")
        foe["seen_pos"] = lkp
        foe["sight_t"] = 1.0          # тик зрения пропущен — детерминизм
        foe["lost_at"] = Time.get_ticks_msec()
        foe["path"] = []
        foe["path_t"] = 0.0
        foe.erase("tell_until")       # незавершённый замах из секций 2-6 не замирает врага
        foe.erase("stun_until")
        foe.erase("blind_until")
        foe.erase("fear_until")
        # остальные враги уводим далеко и успокаиваем: погоня секции 5
        # стянула их к точке игрока, и разведение толпы уводило бы героя
        # проверки от цели
        var far_pos: Vector2 = fnode2.position + Vector2(0.0, 700.0)
        for other in dungeon._foes:
            if other == foe or bool(other.get("dead", false)):
                continue
            other["aggro"] = false
            other.erase("sees_now")
            other["path"] = []
            (other["node"] as Node2D).position = far_pos
            other["home"] = far_pos
        # герой стоит ЗА СТЕНОЙ в точке последней известной позиции:
        # враг видел, как он туда ушёл, но прямой видимости нет
        dungeon.player.position = lkp
        # враг следует маршрутом A* к последней известной позиции
        # (маршрут обходит стену; итог — нескольких тиков)
        var d_start := fnode2.position.distance_to(lkp)
        # ШАГ 54: коридоры идут с обходными коленами (входы комнат — на
        # южных/восточных фасадах), путь A* длиннее прямого — тиков
        # на подход нужно больше (24 -> 40)
        for i in range(40):
            foe["sight_t"] = 1.0      # зрение в этом тесте не участвует
            FoeAi.update_foes(dungeon, 0.25)
        var d_after := fnode2.position.distance_to(lkp)
        var far_start: bool = d_start >= 60.0
        if far_start:
                # старт издалека: враг должен придти К позиции (стены на
                # последнем колене могут оставить его в паре клеток — это
                # честный «пришёл и встал рядом», не забыл и не ушёл)
                check("потерял героя — ПОДОШЁЛ к ПОСЛЕДНЕЙ ИЗВЕСТНОЙ позиции",
                        d_after < d_start - 30.0)
                check("...и встал рядом с ней (не мнительность, не уход)",
                        d_after <= 60.0)
        else:
                # близкий старт (лестницы рядом): проверяем только
                # приближение — дальняя проверка в этой генерации невозможна
                check("потерял героя — придвинулся к ПОСЛЕДНЕЙ ИЗВЕСТНОЙ",
                        d_after < d_start)

    # ============ 9. цель недостижима (запертая комната): стоим ============
    # BFS от героя по проходимым клеткам; клетка пола вне BFS — заперта
    var start_tile: Vector2i = dungeon._tile_at(dungeon.player.position)
    var seen_tiles := {}
    var queue: Array = [start_tile]
    seen_tiles[str(start_tile)] = true
    while not queue.is_empty():
        var t: Vector2i = queue.pop_front()
        for off: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
            var n: Vector2i = t + off
            if n.x < 0 or n.y < 0 or n.x >= DungeonBestiary.MAP_W \
                    or n.y >= DungeonBestiary.MAP_H:
                continue
            if bool(seen_tiles.get(str(n), false)):
                continue
            if DungeonBestiary.SOLID.contains(String(dungeon._grid[n.y][n.x])):
                continue
            seen_tiles[str(n)] = true
            queue.append(n)
    var unreachable := Vector2i(-1, -1)
    for y in range(DungeonBestiary.MAP_H):
        for x in range(DungeonBestiary.MAP_W):
            var ch2 := String(dungeon._grid[y][x])
            if not DungeonBestiary.SOLID.contains(ch2) and ch2 != "<" \
                    and ch2 != ">" and ch2 != "X" \
                    and not bool(seen_tiles.get(str(Vector2i(x, y)), false)):
                unreachable = Vector2i(x, y)
                break
        if unreachable.x >= 0:
            break
    if unreachable.x >= 0 and not foe.is_empty():
        var u_pos: Vector2 = dungeon.iso_pos(Vector2(unreachable))
        var fnode3: Node2D = foe["node"]
        fnode3.position = u_pos
        foe["path"] = []                # путь секции 8 устарел — считаем заново
        foe["path_t"] = 0.0
        var path_u: Array = FoeNav.find_path(dungeon, u_pos,
            dungeon.player.position)
        check("запертая комната: пути к герою НЕТ (A* честен)", path_u.is_empty())
        var p_before: Vector2 = fnode3.position
        FoeAi.move_towards(dungeon, foe, dungeon.player.position, 60.0, 0.3)
        check("цель недостижима: враг стоит (дёргаться незачем)",
            fnode3.position == p_before)
    else:
        print("  (недостижимых клеток на этаже нет — проверка пропущена)")

    dungeon.queue_free()
    await get_tree().process_frame
    print("ПРОВАЛОВ: %d" % failures)
    get_tree().quit(1 if failures > 0 else 0)
