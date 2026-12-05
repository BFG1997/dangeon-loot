## РАБОТА НАД ОШИБКАМИ — приёмочный тест всех 6 пунктов автора:
##  1. двери перпендикулярны стенам и ведут в комнаты (суженные устья);
##  2. в спрайтах противников НЕТ кусочков стен (пропы — отдельный ряд
##     слотов диорамы, окна врагов их не захватывают);
##  3. лестницы НЕ проходимы насквозь (твёрдые клетки);
##  4. лестница вниз — ДЫРА В ПОЛУ (тайл дыры, без 3D-модели);
##  5. лестница вверх — ИЗО-спрайт (ШАГ 51: ступени-плиты), НЕ проходима;
##  6. ходьбы на клик НЕТ; поворот за курсором и удар по клику остались.
## Запуск: godot --headless --path . res://tests/fix_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func load_dungeon(sd := 4911, hero := "warrior") -> Node2D:
    Game.new_run(1, hero)
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(sd)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
            as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().physics_frame
    await get_tree().physics_frame
    for f in dungeon._foes:
        f["stun_until"] = Time.get_ticks_msec() + 1000000
        f["aggro"] = false
        f["sees_now"] = false
    return dungeon

func frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

func _ready() -> void:
    print("=== FIX TEST (работа над ошибками, 6 пунктов) ===")

    var d: Node2D = await load_dungeon(4911)
    await frames(10)

    # ============ П.1: двери ТОЛЬКО в закрытые помещения ============
    # (полная проверка инвариантов на живом этаже; та же логика, что
    # tests/door_test.gd — прогон на 100 сидов)
    var doors_n: int = d._doors.size()
    var perpend := true
    var leads := true
    var room_of := {}
    var lvl0: Dictionary = d._level_info
    for rec in lvl0.get("plain_door_rooms", []):
        room_of[rec["door"]] = rec["rect"]
    for rec in lvl0.get("locked_rooms", []):
        room_of[rec["door"]] = rec["rect"]
    var reach_fix := _reach_open(lvl0["grid"], lvl0["spawn"])
    for rec in d._doors:
        var t: Vector2i = rec["tile"]
        var g: Array = d._grid
        var l := String(g[t.y][t.x - 1])
        var r := String(g[t.y][t.x + 1])
        var u := String(g[t.y - 1][t.x])
        var dn := String(g[t.y + 1][t.x])
        var kind := "D" if bool(rec["locked"]) else "d"
        var horiz := (l == "#" or l == kind) and (r == "#" or r == kind)
        var vert := (u == "#" or u == kind) and (dn == "#" or dn == kind)
        if not (horiz or vert):
            perpend = false   # дверь не в сплошной стене
            continue
        var room: Rect2i = room_of.get(t, Rect2i(-2, -2, 0, 0))
        if room.size.x <= 0:
            leads = false
            continue
        var n := DungeonBestiary._ring_normal(t, room)
        var inward: Vector2i = t + n
        var outward: Vector2i = t - n
        if not DungeonBestiary._open_floor(g, inward) \
                or not DungeonBestiary._open_floor(g, outward) \
                or not reach_fix.has(outward):
            leads = false   # наружу — «в никуда»
    check("1а. двери ПЕРПЕНДИКУЛЯРНЫ СТЕНАМ (%d дверей)" % doors_n,
            perpend and doors_n > 0)
    check("1б. двери ведут ТОЛЬКО в закрытые помещения", leads)
    # связность этажа не порвана: от спавна достижимы лестницы
    # (BFS: «d» открывается бесплатно; «<>» — цель-вплотную)
    var lvl: Dictionary = d._level_info
    var g2: Array = lvl["grid"]
    var start: Vector2i = lvl["spawn"]
    var seen := {start: true}
    var queue: Array = [start]
    while not queue.is_empty():
        var cur: Vector2i = queue.pop_front()
        for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1),
                Vector2i(0, -1)]:
            var nxt: Vector2i = cur + off
            if nxt.x <= 0 or nxt.y <= 0 or nxt.x >= DungeonBestiary.MAP_W - 1 \
                    or nxt.y >= DungeonBestiary.MAP_H - 1 or seen.has(nxt):
                continue
            var ch := String(g2[nxt.y][nxt.x])
            if ch == "d":
                seen[nxt] = true
                queue.append(nxt)
            elif ch == "<" or ch == ">":
                seen[nxt] = true
            elif not DungeonBestiary.SOLID.contains(ch):
                seen[nxt] = true
                queue.append(nxt)
    check("1в. герметизация не порвала карту (лестницы достижимы)",
            seen.has(lvl["up"]) and seen.has(lvl["down"]))

    # ============ П.2: кусочки стен в спрайтах противников ============
    var stage = d._doll_stage
    var prop_row_start: int = (DollStage.ROWS - 1) * DollStage.COLS
    var dolls_in_prop_row := 0
    var props_outside := 0
    var dolls_ok := true
    for i in range(stage._slots.size()):
        var s = stage._slots[i]
        var doll = s["doll"]
        if doll == null:
            continue
        if doll is CharDoll:
            if i >= prop_row_start:
                dolls_in_prop_row += 1
        else:
            if i < prop_row_start:
                props_outside += 1
    check("2а. все КУКЛЫ (враги/герой) — вне ряда пропов (%d за рядами)"
            % dolls_in_prop_row, dolls_in_prop_row == 0)
    check("2б. все ПРОПЫ (двери/лестницы) — в отдельном ряду (%d вне)"
            % props_outside, props_outside == 0)
    # окна соседних рядов больше не пересекаются с геометрией пропов:
    # НИЗ окна пропов (конец региона с полем тени) ВЫШЕ верха окон кукол
    var doll_top_min := 1e9
    var prop_bottom_max := -1.0
    for i in range(stage._slots.size()):
        var s2 = stage._slots[i]
        if s2["doll"] == null:
            continue
        var rr: Rect2 = s2["rect"]
        if i < prop_row_start:
            doll_top_min = minf(doll_top_min, rr.position.y)
        else:
            prop_bottom_max = maxf(prop_bottom_max, rr.end.y)
    check("2в. окна кукол НЕ пересекаются с окнами пропов (низ пропов %.0f"
            + " выше верха кукол %.0f)" % [prop_bottom_max, doll_top_min],
            prop_bottom_max < doll_top_min)

    # ============ П.3: лестницы не проходимы насквозь ================
    var up_pos: Vector2 = d._stairs_up.get("pos", Vector2.INF)
    var down_pos: Vector2 = d._stairs_down.get("pos", Vector2.INF)
    check("3а. лестница ВВЕРХ — твёрдая клетка",
            d._tile_is_solid(up_pos) and not FoeNav.walkable(d,
                    FoeNav.tile_of(d, up_pos)))
    check("3б. лестница ВНИЗ — твёрдая клетка",
            d._tile_is_solid(down_pos) and not FoeNav.walkable(d,
                    FoeNav.tile_of(d, down_pos)))
    # герой физикой не проходит сквозь лестницу вниз
    var start3: Vector2 = down_pos + Vector2(0, -30)
    d.player.position = start3
    var dir3: Vector2 = (down_pos - start3).normalized()
    for i in range(50):
        d.player.velocity = dir3 * 95.0
        d.player.move_and_slide()
        await get_tree().physics_frame
    d.player.velocity = Vector2.ZERO
    check("3в. герой физически НЕ проходит сквозь лестницу вниз",
            d.player.position.distance_to(start3) < 40.0)

    # ============ П.4: лестница вниз — ДЫРА В ПОЛУ =====================
    var down_prop := false
    var down_flat := false
    for node in d._level_root.get_children():
        if String(node.name) == "Лестница вниз":
            for c in node.get_children():
                if c is PropDoll:
                    down_prop = true
                if c is Sprite2D and c != null \
                        and String((c as Sprite2D).texture.resource_path) \
                            == "res://assets/sprites/dungeon/stairs_down.png":
                    down_flat = true
    check("4а. у «вниз» НЕТ 3D-модели и НЕТ плоского спрайта (голая дыра)",
            not down_prop and not down_flat)
    check("4б. тайл «>» — ДЫРА атласа (ряд 26)",
            d._hole_tile_ok and d._tile_coord(">", 0, 0) == Vector2i(0, 26))

    # ============ П.5: лестница вверх — изо-спрайт, но непроходима ====
    var up_iso: Sprite2D = null
    for node in d._level_root.get_children():
        if String(node.name) == "Лестница наверх":
            for c in node.get_children():
                if c is PropDoll:
                    pass   # ШАГ 51: 3D-модели лестницы больше нет
                if c is Sprite2D and String((c as Sprite2D).texture.resource_path) \
                        == "res://assets/sprites/props/stairs_up_iso.png":
                    up_iso = c
    check("5а. «вверх» — ИЗО-СПРАЙТ шага 51 (ступени-плиты)",
            up_iso != null)
    check("5б. «вверх» НЕ проходима (твёрдая)",
            d._tile_is_solid(up_pos) and not FoeNav.walkable(d,
                    FoeNav.tile_of(d, up_pos)))
    # спавн героя — НЕ на лестнице
    check("5в. спавн этажа — открытый пол (не на «<»)",
            String(g2[lvl["spawn"].y][lvl["spawn"].x]) != "<")

    # ============ П.6: ходьбы на клик нет; удар по клику есть ==========
    var pos6: Vector2 = d.player.position
    d._strike_cd = 0.0
    d._pending_strike = {}
    # клик в «чистую» точку пола
    var target6: Vector2 = d.player.position + Vector2(140, 90)
    var ev := InputEventMouseButton.new()
    ev.button_index = MOUSE_BUTTON_LEFT
    ev.pressed = true
    ev.position = d._walk_view.get_canvas_transform() \
            * (d._world.global_transform * target6)
    d._on_walk_click(ev)
    await frames(2)
    var struck: bool = not d._pending_strike.is_empty() or d._strike_cd > 0.0
    await frames(30)
    check("6а. ходьбы НА КЛИК нет (герой на месте)",
            d.player.position.distance_to(pos6) < 6.0)
    check("6б. клик бьёт в сторону клика (поворот+удар остались)", struck)

    # интерактив издалека — подсказка вместо похода (герой на своей чистой
    # позиции — не в стене, чтобы физика его не выталкивала)
    var pos6b: Vector2 = d.player.position
    if pos6b.distance_to(up_pos) < 160.0:
        check("6в. клик по лестнице ИЗДАЛЕКА не ведёт героя (подсказка)", false)
    else:
        var ev2 := InputEventMouseButton.new()
        ev2.button_index = MOUSE_BUTTON_LEFT
        ev2.pressed = true
        ev2.position = d._walk_view.get_canvas_transform() \
                * (d._world.global_transform * up_pos)
        d._on_walk_click(ev2)
        await frames(30)
        check("6в. клик по лестнице ИЗДАЛЕКА не ведёт героя (подсказка)",
                d.player.position.distance_to(pos6b) < 6.0)

    d.queue_free()
    print("FIX TEST: ПРОВАЛОВ: %d" % failures)
    get_tree().quit(0)

func _mesh_count(node: Node) -> int:
    var n := 0
    if node is MeshInstance3D:
        n += 1
    for c in node.get_children():
        n += _mesh_count(c)
    return n

## BFS по проходимым клеткам; «d» — открыты (бесплатная дверь), «D» — стена.
func _reach_open(grid: Array, start: Vector2i) -> Dictionary:
    var seen := {start: true}
    var queue: Array = [start]
    while not queue.is_empty():
        var cur: Vector2i = queue.pop_front()
        for off in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1),
                Vector2i(0, -1)]:
            var nxt: Vector2i = cur + off
            if nxt.x <= 0 or nxt.y <= 0 \
                    or nxt.x >= DungeonBestiary.MAP_W - 1 \
                    or nxt.y >= DungeonBestiary.MAP_H - 1 or seen.has(nxt):
                continue
            var ch := String(grid[nxt.y][nxt.x])
            if ch == "d":
                seen[nxt] = true
                queue.append(nxt)
                continue
            if DungeonBestiary.SOLID.contains(ch):
                continue
            seen[nxt] = true
            queue.append(nxt)
    return seen
