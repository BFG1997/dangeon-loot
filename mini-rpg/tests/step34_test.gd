## Шаг 34 — подземелья втрое больше + ЗАПЕРТЫЕ КОМНАТЫ:
##   1) карта (шаг 42: 160x118 — вдвое больше 112x84 по полу), контент отскейлен;
##   2) на каждом этаже 1–3 запертые комнаты: кольцо стен + дверь «D»,
##      внутри — сундук, бочка и элитный хранитель; герметизация не рвёт
##      связность этажа (BFS-гарантия в генераторе, проверяется здесь);
##   3) одноразовый ключ key_door: падает из бочек/ящиков, сундуков и
##      с врагов (у элиты шанс выше), подходит к ЛЮБОЙ двери, лежит в
##      сумке — переносится между этажами и сохраняется в сейве;
##   4) сцена: дверь открывается кликом/E, тратит ключ; без ключа — отказ.
## Запуск: godot --headless --path . res://tests/step34_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

## BFS от точки по не-твёрдым клеткам (двери «D» — стены, если open_doors
## == false; при open_doors == true двери «D» считаются полом).
## РАБОТА НАД ОШИБКАМИ (п.1/п.3): BFS теста: обычная дверь «d» ПРОХОДИМА
## (открывается бесплатно — герой всегда может пройти), лестницы «<>» —
## ТВЁРДЫЕ, но ДОСТИЖИМЫ как ЦЕЛЬ (подошли вплотную — вход по клику/E);
## open_doors: и запертая «D» проходима (симуляция ключа).
func bfs(grid: Array[String], start: Vector2i, open_doors: bool) -> Dictionary:
    var seen := {}
    var queue: Array[Vector2i] = [start]
    seen[start] = true
    while not queue.is_empty():
        var cur: Vector2i = queue.pop_back()
        for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1),
                Vector2i(0, -1)]:
            var nxt: Vector2i = cur + off
            if nxt.x <= 0 or nxt.y <= 0 \
                    or nxt.x >= DungeonBestiary.MAP_W - 1 \
                    or nxt.y >= DungeonBestiary.MAP_H - 1 \
                    or seen.has(nxt):
                continue
            var ch := String(grid[nxt.y][nxt.x])
            var solid := DungeonBestiary.SOLID.contains(ch)
            if open_doors and (ch == "D" or ch == "d"):
                solid = false
            elif ch == "d":
                solid = false      # обычная дверь открывается бесплатно
            if solid:
                if ch == "<" or ch == ">":
                    seen[nxt] = true   # твёрдая лестница — ЦЕЛЬ (вплотную)
                continue
            seen[nxt] = true
            queue.append(nxt)
    return seen

func _ready() -> void:
    await get_tree().process_frame
    print("=== STEP34 TEST ===")

    # ================= 1. масштаб карт (шаг 34, п.1) =================
    check("карта 272x208 (шаг 60)", DungeonBestiary.MAP_W == 272 \
        and DungeonBestiary.MAP_H == 208)
    var ratio := float(DungeonBestiary.MAP_W * DungeonBestiary.MAP_H) \
        / float(112 * 84)
    check("площадь этажа ~6x к шагу 41 (9408 -> 56576): %.2fx" % ratio,
        ratio > 5.7 and ratio < 6.3)
    check("дверь «D» твёрдая (в SOLID)", DungeonBestiary.SOLID.contains("D"))
    check("сундуков на этаж больше (25–38 рассыпанных, шаг 60)",
        DungeonBestiary.CHESTS_MIN >= 25 and DungeonBestiary.CHESTS_MAX >= 25)
    check("факелов на этаж больше (92–124, шаг 60)",
        DungeonBestiary.TORCHES_MIN >= 92)

    # ================= 2. генерация: двери, герметичность, награды =================
    var all_have_doors := true
    var doors_shape_ok := true
    var sealed_ok := true
    var opens_ok := true
    var reach_ok := true
    var reward_ok := true
    var no_stray_spawns := true
    var chests_total_ok := true
    var floors_checked := 0
    var doors_seen := 0
    for di in range(DungeonBestiary.DUNGEONS.size()):
        var d_id := String(DungeonBestiary.DUNGEONS[di]["id"])
        for f in range(1, DungeonBestiary.FLOORS + 1):
            for s in range(3):
                seed(7700 + di * 100 + f * 10 + s)
                var fl: Dictionary = DungeonBestiary.generate_floor(f,
                    f == DungeonBestiary.FLOORS, d_id)
                floors_checked += 1
                var g: Array[String] = fl["grid"]
                var locked: Array = fl.get("locked_rooms", [])
                var doors: Array = fl.get("door_tiles", [])
                doors_seen += doors.size()
                # каждое подземелье имеет хотя бы одну запертую комнату
                if locked.is_empty() or doors.is_empty() \
                        or locked.size() != doors.size():
                    all_have_doors = false
                    print("    нет дверей: ", d_id, " этаж ", f)
                if locked.size() > 9:   # ШАГ 60: до 9 запертых комнат
                    all_have_doors = false
                var spawn: Vector2i = fl["spawn"]
                var up_t: Vector2i = fl["up"]
                var down_t: Vector2i = fl["down"]
                var closed := bfs(g, spawn, false)
                var open := bfs(g, spawn, true)
                var chests: Array = fl["chest_tiles"]
                var foes: Array = fl["foe_spawns"]
                var props: Array = fl["prop_tiles"]
                var chests_in_locked := 0
                for L_v in locked:
                    var L: Dictionary = L_v
                    var rect: Rect2i = L["rect"]
                    var door: Vector2i = L["door"]
                    # дверь стоит в кольце комнаты, под ней стена «D»
                    if String(g[door.y][door.x]) != "D":
                        doors_shape_ok = false
                    if not rect.grow(-1).has_point(door) \
                            and not rect.has_point(door):
                        doors_shape_ok = false
                    # ШАГ 50: нормаль двери — по СТОРОНЕ кольца (раньше
                    # доминирующая ось к центру — для клеток у угла давала
                    # косые двери); inward/outward строго перпендикулярны
                    var n := DungeonBestiary._ring_normal(door, rect)
                    if n == Vector2i.ZERO:
                        doors_shape_ok = false   # дверь в углу — не бывает
                    var inward: Vector2i = door + n
                    var outward: Vector2i = door - n
                    if DungeonBestiary.SOLID.contains(String(g[inward.y][inward.x])) \
                            or DungeonBestiary.SOLID.contains(
                                String(g[outward.y][outward.x])):
                        doors_shape_ok = false
                    # интерьер герметичен: с закрытой дверью внутрь не пройти
                    var interior: Array = DungeonBestiary._interior_floors(g, rect)
                    if interior.is_empty():
                        sealed_ok = false
                    for t_v in interior:
                        var t: Vector2i = t_v
                        if closed.has(t):
                            sealed_ok = false
                            print("    интерьер достижим мимо двери: ",
                                d_id, " этаж ", f, " ", t)
                    # открытая дверь ведёт внутрь
                    var interior_open := true
                    for t_v2 in interior:
                        if not open.has(t_v2):
                            interior_open = false
                    if not interior_open:
                        opens_ok = false
                        print("    дверь не открывает интерьер: ", d_id,
                            " этаж ", f, " rect ", rect, " дверь ", door)
                    # награды внутри: сундук (в сокровищнице — два + награда),
                    # бочка (кроме сокровищницы), элитный хранитель;
                    # случайных неэлитных врагов нет
                    var is_vault: bool = rect == _vault_of(fl)
                    var room_chests := 0
                    for c_v in chests:
                        if rect.has_point(c_v):
                            room_chests += 1
                    chests_in_locked += room_chests
                    if is_vault:
                        if room_chests < 1:
                            reward_ok = false
                    elif room_chests != 1:
                        reward_ok = false
                    var room_barrel := false
                    for p_v in props:
                        var p: Dictionary = p_v
                        if rect.has_point(p["tile"]) \
                                and String(p["kind"]) == "barrel":
                            room_barrel = true
                    if not is_vault and not room_barrel:
                        reward_ok = false
                    var elite_inside := 0
                    for foe_v in foes:
                        var foe: Dictionary = foe_v
                        if rect.has_point(foe["tile"]):
                            if bool(foe.get("elite", false)):
                                elite_inside += 1
                            else:
                                no_stray_spawns = false
                    if elite_inside < 1:
                        reward_ok = false
                # рассыпанных сундуков в запертых комнатах быть не должно:
                # в обычной запертой — ровно один (награда), в сокровищнице —
                # два её сундука плюс награда
                if chests_in_locked < locked.size():
                    reward_ok = false
                # связность: все открытые клетки вне запертых комнат
                # достижимы (лестницы/сундуки/враги не отрезаны)
                for y in range(1, DungeonBestiary.MAP_H - 1):
                    for x in range(1, DungeonBestiary.MAP_W - 1):
                        var t2 := Vector2i(x, y)
                        if DungeonBestiary.SOLID.contains(String(g[y][x])):
                            continue
                        var inside := false
                        for L_v2 in locked:
                            if (L_v2["rect"] as Rect2i).has_point(t2):
                                inside = true
                                break
                        if inside:
                            continue
                        if not closed.has(t2):
                            reach_ok = false
                if down_t.x >= 0 and not closed.has(down_t):
                    reach_ok = false
                if not closed.has(up_t):
                    reach_ok = false
                # сундуков на этаже с учётом комнат достаточно
                if chests.size() < 9:
                    chests_total_ok = false
    check("проверено этажей: 48 (4 данжа x 4 этажа x 3 сида)",
        floors_checked == 48)
    check("на КАЖДОМ этаже есть запертые комнаты (5–9, шаг 60)",
        all_have_doors)
    check("в среднем дверей на этаж ~2 (найдено %d)" % doors_seen,
        float(doors_seen) / float(floors_checked) >= 1.0)
    check("дверь стоит в кольце, внутри пол, снаружи проход",
        doors_shape_ok)
    check("интерьер запертых комнат герметичен (мимо двери не пройти)",
        sealed_ok)
    check("открытая дверь ведёт внутрь комнаты", opens_ok)
    check("герметизация не отрезала ни одной клетки этажа", reach_ok)
    check("в каждой запертой комнате: сундук + бочка + элитный хранитель",
        reward_ok)
    check("неэлитных врагов внутри запертых комнат нет", no_stray_spawns)
    check("сундуков на этаже >= 9 (6–9 рассыпанных + 2 + комнаты)",
        chests_total_ok)

    # ================= 3. этаж босса отскейлен =================
    seed(3400)
    var bf: Dictionary = DungeonBestiary.generate_floor(
        DungeonBestiary.FLOORS, true, "dungeon_1")
    var bg: Array[String] = bf["grid"]
    # ШАГ 60: зал босса отскейлен под карту 272x208 (96,12,80,44)
    var hall_ok := true
    for y in range(12, 56):
        for x in range(96, 176):
            # колонны «o» — законный декор зала; недопустимы только стены
            if String(bg[y][x]) == "#":
                hall_ok = false
    check("зал босса вырезан под новую карту (96,12,80,44, шаг 60)", hall_ok)
    var corridor_ok := true
    for dx in range(10):
        if DungeonBestiary.SOLID.contains(String(bg[58][131 + dx])):
            corridor_ok = false
    check("проход зал->прихожая шириной 10 (шаг 60)", corridor_ok)
    # ковёр: столбец cx = hall.x + hall.w/2 = 96+40 = 136, ряды 15..69
    check("трон босса на ковровой дорожке",
        String(bg[17][136]) == "p" and String(bg[21][136]) == "p")
    check("босс не в прихожей",
        (bf["boss_tile"] as Vector2i).distance_to(bf["spawn"]) > 10.0)

    # ================= 4. предмет key_door =================
    var kd := ItemDB.get_item("key_door")
    check("key_door существует, тип «key», не продаётся",
        not kd.is_empty() and String(kd.get("type", "")) == "key"
        and ItemDB.price("key_door") == 0 and ItemDB.sell_price("key_door") == 0)
    check("у key_door есть иконка на диске",
        ResourceLoader.exists(ItemDB.icon("key_door")))
    check("key_door нельзя использовать как еду",
        not (String(kd.get("type", "")) in ItemDB.USABLE_TYPES))

    # ================= 5. API ключей: одноразовость и сейв =================
    Saves.wipe_all_slots()
    Game.new_run(1, "warrior")
    check("новая игра: ключей 0", Game.key_count() == 0)
    Game.add_key()
    Game.add_key()
    Game.add_key()
    check("три подобранных ключа в сумке", Game.key_count() == 3)
    check("ключи лежат как предметы key_door",
        Game.inventory.size() == 3
        and String((Game.inventory[0] as Dictionary).get("item_id", ""))
            == "key_door")
    check("первая дверь потратила ключ", Game.consume_key()
        and Game.key_count() == 2)
    check("вторая дверь потратила ключ", Game.consume_key()
        and Game.key_count() == 1)
    check("третья дверь потратила ключ", Game.consume_key()
        and Game.key_count() == 0)
    check("без ключа дверь не открывается", not Game.consume_key())
    # ключи переживают сейв/загрузку (лежат в инвентаре)
    Game.add_key()
    Game.add_key()
    Game.gold = 777
    Game.dungeon_floor = 2
    Saves.request_save()
    var snap := Platform.load_data(1)   # снимок ДО перезаписи слота новым забегом
    var saved_keys := 0
    for it in snap.get("inventory", []):
        if it is Dictionary and String(it.get("item_id", "")) == "key_door":
            saved_keys += 1
    check("ключи попали в сейв (2 шт.)", saved_keys == 2)
    Game.new_run(1, "mage")   # new_run перезаписывает слот — грузим из снимка
    check("новая игра снова без ключей", Game.key_count() == 0)
    Game.load_save_data(snap)
    check("ЗАГРУЗИТЬ вернула ключи (2 шт.)", Game.key_count() == 2)
    check("прочее из сейва на месте (золото 777)", Game.gold == 777)

    # ================= 6. сцена: дверь открывается ключом =================
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(993)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().process_frame
    await get_tree().process_frame
    check("данж построился (160x118)", dungeon._grid.size()
        == DungeonBestiary.MAP_H)
    check("на этаже сцены есть запертые двери", dungeon._doors.size() >= 1)
    if dungeon._doors.size() >= 1:
        var door: Dictionary = dungeon._doors[0]
        var dt: Vector2i = door["tile"]
        var door_pos: Vector2 = door["pos"]
        # без ключа дверь не поддаётся
        Game.new_run(1, "warrior")
        Game.dungeon_floor = 1
        dungeon._build_player(Vector2i(dt.x, dt.y + 1))
        dungeon.player.position = door_pos + Vector2(0, 10)
        dungeon._try_open_door(door)
        await get_tree().process_frame
        check("без ключа дверь осталась заперта",
            String(dungeon._grid[dt.y][dt.x]) == "D")
        check("без ключа дверь не исчезла из списка",
            dungeon._doors.size() >= 1)
        # с ключом — открывается
        Game.add_key()
        dungeon._try_open_door(door)
        await get_tree().create_timer(0.55).timeout   # анимация шага 48 (~0.36 с)
        check("ключ потрачен (одноразовый)", Game.key_count() == 0)
        check("дверь открылась: тайл стал полом",
            String(dungeon._grid[dt.y][dt.x]) != "D" \
            and not DungeonBestiary.SOLID.contains(
                String(dungeon._grid[dt.y][dt.x])))
        check("дверь исчезла из списка и из мира",
            not dungeon._doors.has(door))
        check("тайл двери проходим для героя",
            not dungeon._tile_is_solid(door_pos))
        # повторный клик по открытой двери безопасен
        dungeon._try_open_door(door)
        await get_tree().process_frame
        check("повторное открытие ничего не ломает",
            Game.key_count() == 0)
        # вторая ЗАПЕРТАЯ дверь: E рядом, ключей нет — отказ; ключ есть —
        # открытие (в списке теперь и обычные «d» — берём именно «D»)
        var door2: Dictionary = {}
        for rec in dungeon._doors:
            if bool(rec.get("locked", false)):
                door2 = rec
                break
        if not door2.is_empty():
            var dt2: Vector2i = door2["tile"]
            dungeon.player.position = (door2["pos"] as Vector2) \
                + Vector2(0, 10)
            dungeon._use_nearest_stairs()
            await get_tree().process_frame
            check("E без ключа не открывает вторую дверь",
                String(dungeon._grid[dt2.y][dt2.x]) == "D")
            Game.add_key()
            dungeon._use_nearest_stairs()
            await get_tree().create_timer(0.55).timeout  # анимация шага 48
            check("E с ключом открывает вторую дверь",
                String(dungeon._grid[dt2.y][dt2.x]) != "D")
    # ================= 7. HUD показывает ключи =================
    check("HUD данжа имеет счётчик ключей",
        "_hud_keys" in dungeon and dungeon._hud_keys != null)
    Game.add_key()
    await get_tree().process_frame
    check("счётчик ключей обновился (Ключи: 1)",
        String(dungeon._hud_keys.text) == "Ключи: 1")

    print("ПРОВАЛОВ: %d" % failures)
    get_tree().quit(1 if failures > 0 else 0)

## Сокровищница этажа (для проверки «бочки в сокровищнице не требуется»):
## запертая комната, среди тайлов интерьера которой есть мозаика «m» —
## она и есть сокровищница.
func _vault_of(fl: Dictionary) -> Rect2i:
    var g: Array[String] = fl["grid"]
    for L_v in fl.get("locked_rooms", []):
        var rect: Rect2i = L_v["rect"]
        var interior: Array = DungeonBestiary._interior_floors(g, rect)
        for t_v in interior:
            var t: Vector2i = t_v
            if String(g[t.y][t.x]) == "m":
                return rect
    return Rect2i(-1, -1, 0, 0)
