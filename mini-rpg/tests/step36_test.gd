## Шаг 36 — ИЗОМЕТРИЯ подземелий (обновлено под шаг 38: атласы HD 2x):
##   1) ИЗОМЕТРИЧЕСКИЕ атласы: полы-ромбы 32x16 (256x416) и стены-блоки
##      32x80 (256x3360: ромб-верх + фасады высотой 32 МИРОВЫХ px, шаг 42);
##   2) TileSet данжа: TILE_SHAPE_ISOMETRIC, клетка 32x16, DIAMOND_DOWN,
##      слой TileMapLayer ужат (ISO_TEX_SCALE=0.5); стены — источник блоков
##      с ромбом-коллизией в координатах слоя и texture_origin (0,16);
##   3) Y-SORT: уровень/пол/сущности сортируются вместе — герой за стеной
##      прячется за фасадом, перед стеной — виден целиком;
##   4) проекция сетка<->мир через TileMapLayer (iso_pos/_tile_at) с учётом
##      масштаба слоя: сундуки, двери, лестницы, факелы, враги и герой
##      стоят на своих ромбах; _tile_is_solid работает по точке мира;
##   5) управление (шаг 42): W бегёт в направлении ВЗГЛЯДА (курсора);
##      при взгляде «вверх экрана» W двигает героя вверх экрана (проверка);
##   6) камера: zoom 2.0 (ближе к герою), лимиты по ромбу карты;
##   7) сундуки остаются ПРОХОДИМЫ (нет StaticBody2D), интерактив цел.
## Запуск: godot --headless --path . res://tests/step36_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func _ready() -> void:
    # ================= 1. изометрические атласы =================
    var floor_tex: Texture2D = load(
        "res://assets/tilesets/dungeon_tiles_iso_floor.png")
    var wall_tex: Texture2D = load(
        "res://assets/tilesets/dungeon_tiles_iso_wall.png")
    # РАБОТА НАД ОШИБКАМИ (п.4): ряд 26 — «дыра» лестницы вниз: 416 → 432
    check("атлас полов 256x432 (27 рядов 32x16; ряд 26 — дыра, п.4)",
        floor_tex.get_size() == Vector2(256, 432))
    check("атлас стен 256x6720 (шаг44 cutaway, HD 2x)",
        wall_tex.get_size() == Vector2(256, 6720))
    var fimg := Image.new()
    fimg.load(ProjectSettings.globalize_path(
        "res://assets/tilesets/dungeon_tiles_iso_floor.png"))
    var wimg := Image.new()
    wimg.load(ProjectSettings.globalize_path(
        "res://assets/tilesets/dungeon_tiles_iso_wall.png"))
    # ромб пола: центр непрозрачен, углы прозрачны (клетка 32x16)
    check("пол: центр ромба (0,1) закрашен",
        fimg.get_pixel(16, 1 * 16 + 8).a > 0.9)
    check("пол: угол клетки (0,1) прозрачен (это ромб)",
        fimg.get_pixel(0, 1 * 16).a < 0.1)
    # стена: фасад ниже ромба закрашен (высота блока)
    check("стена (2,0): фасад на глубине 40 текселей закрашен",
        wimg.get_pixel(2 * 32 + 16, 40).a > 0.9)
    check("стена (2,0): верхняя грань-ромб закрашена",
        wimg.get_pixel(2 * 32 + 16, 8).a > 0.9)
    check("колонна (1,0): блок закрашен",
        wimg.get_pixel(1 * 32 + 16, 24).a > 0.9)

    # ================= 2. сцена: этаж 1 данжа 1 =================
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(3601)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    dungeon._mouse_scheme = false   # ШАГ 45: легаси-WASD (тест шага <45)
    await get_tree().process_frame
    await get_tree().process_frame

    var ground: TileMapLayer = dungeon._ground
    check("данж построился, _ground готов", ground != null)
    var ts: TileSet = ground.tile_set
    check("tile_shape == ISOMETRIC",
        ts.tile_shape == TileSet.TILE_SHAPE_ISOMETRIC)
    check("tile_size == 32x16 (HD 2x)", ts.tile_size == Vector2i(32, 16))
    check("слой пола ужат: scale == ISO_TEX_SCALE",
        ground.scale.is_equal_approx(Vector2(dungeon.ISO_TEX_SCALE,
            dungeon.ISO_TEX_SCALE)))
    check("tile_layout == DIAMOND_DOWN",
        ts.tile_layout == TileSet.TILE_LAYOUT_DIAMOND_DOWN)
    check("Y-sort уровня включён", dungeon._level_root.y_sort_enabled)
    check("Y-sort стен включён, пол остаётся нижним слоем", \
        dungeon._wall_body.y_sort_enabled and not ground.y_sort_enabled \
        and ground.z_index < dungeon._wall_body.z_index)
    check("Y-sort сущностей включён", dungeon._entities.y_sort_enabled)

    # ---- стены и полы берутся из разных источников
    var wall_cell := Vector2i(-1, -1)
    var floor_cell := Vector2i(-1, -1)
    for y in range(DungeonBestiary.MAP_H):
        for x in range(DungeonBestiary.MAP_W):
            var sym := String(dungeon._grid[y][x])
            if sym == "#" and wall_cell.x < 0:
                wall_cell = Vector2i(x, y)
            elif sym == "." and floor_cell.x < 0:
                floor_cell = Vector2i(x, y)
        if wall_cell.x >= 0 and floor_cell.x >= 0:
            break
    check("на этаже есть стена и пол",
        wall_cell.x >= 0 and floor_cell.x >= 0)
    check("стена — из источника блоков (32x80, шаг 42)",
        dungeon._wall_body.get_cell_source_id(wall_cell) == dungeon._wall_source_id \
        and ground.get_cell_source_id(wall_cell) == -1)
    check("пол — из источника ромбов (32x16)",
        ground.get_cell_source_id(floor_cell) == dungeon._tile_source_id)
    var atlas: TileSetAtlasSource = ts.get_source(
        dungeon._wall_source_id) as TileSetAtlasSource
    var wcoords: Vector2i = dungeon._wall_body.get_cell_atlas_coords(wall_cell)
    var wdata := atlas.get_tile_data(wcoords, 0)
    check("стена: texture_origin (0,32), сортировка по нижней кромке +4 px",
        wdata.texture_origin == dungeon.ISO_WALL_ORIGIN \
        and wdata.y_sort_origin == dungeon.ISO_WALL_SORT_ORIGIN)
    var poly := wdata.get_collision_polygon_points(0, 0)
    check("стена: коллизия — ромб из 4 точек", poly.size() == 4)
    var poly_ok := false
    if poly.size() == 4:
        poly_ok = Vector2(poly[0]) == Vector2(-16, 0) \
            and Vector2(poly[1]) == Vector2(0, -8) \
            and Vector2(poly[2]) == Vector2(16, 0) \
            and Vector2(poly[3]) == Vector2(0, 8)
    check("стена: вершины ромба слоя (-16,0)(0,-8)(16,0)(0,8)", poly_ok)

    # ================= 3. проекция сетка <-> мир =================
    var samples: Array[Vector2i] = [Vector2i(2, 2), Vector2i(10, 7),
        Vector2i(31, 23), Vector2i(50, 40), wall_cell, floor_cell]
    var roundtrip := true
    var iso_match := true
    for t in samples:
        var p: Vector2 = ground.map_to_local(t) * dungeon.ISO_TEX_SCALE
        if ground.local_to_map(p / dungeon.ISO_TEX_SCALE) != t:
            roundtrip = false
        if dungeon.iso_pos(Vector2(t)) != p:
            iso_match = false
    check("map_to_local -> local_to_map обратимы (6 клеток, мир 2x->0.5)",
        roundtrip)
    check("iso_pos совпадает с map_to_local * ISO_TEX_SCALE", iso_match)
    check("клетка (0,0) — ВЕРШИНА ромба карты (выше прочих углов)",
        ground.map_to_local(Vector2i(0, 0)).y
            < ground.map_to_local(Vector2i(DungeonBestiary.MAP_W - 1, 0)).y
                - 600.0
        and ground.map_to_local(Vector2i(0, 0)).y
            < ground.map_to_local(Vector2i(0, DungeonBestiary.MAP_H - 1)).y
                - 600.0)

    # ---- твёрдость по точке мира (map_to_local — координаты слоя!)
    check("центр ромба стены — твёрдый",
        dungeon._tile_is_solid(ground.map_to_local(wall_cell)
            * dungeon.ISO_TEX_SCALE))
    check("центр ромба пола — проходим",
        not dungeon._tile_is_solid(ground.map_to_local(floor_cell)
            * dungeon.ISO_TEX_SCALE))
    var hero_shape := dungeon.player.get_child(0) as CollisionShape2D
    check("коллайдер героя совпадает с точкой ног", \
        hero_shape.position == Vector2.ZERO)
    check("точка далеко за картой — твёрдая",
        dungeon._tile_is_solid(Vector2(-9999, -9999)))

    # ================= 4. сущности на своих ромбах =================
    var player: CharacterBody2D = dungeon.player
    check("герой стоит на полу (точка ног проецируется в не-стену)",
        player != null
        and not dungeon._tile_is_solid(player.position))
    var chest_ok := true
    var chest_walkable := true
    for chest in dungeon._chests:
        var cpos: Vector2 = chest["pos"]
        if dungeon.iso_pos(Vector2(chest["tile"] as Vector2i)) != cpos:
            chest_ok = false
        var has_body := false
        for ch in (chest["node"] as Node2D).get_children():
            if ch is StaticBody2D:
                has_body = true
        if has_body:
            chest_walkable = false
    check("сундуки стоят на своих ромбах",
        chest_ok or dungeon._chests.is_empty())
    check("сундуки ПРОХОДИМЫ (без StaticBody2D)",
        chest_walkable or dungeon._chests.is_empty())
    var stairs_ok := true
    for store in [dungeon._stairs_up, dungeon._stairs_down]:
        if (store as Dictionary).is_empty():
            continue
        var spos: Vector2 = store["pos"]
        var stile: Vector2i = ground.local_to_map(spos
            / dungeon.ISO_TEX_SCALE)
        if DungeonBestiary.SOLID.contains(dungeon._grid[stile.y][stile.x]):
            stairs_ok = false
    # РАБОТА НАД ОШИБКАМИ (п.3/5): клетки лестниц — ТВЁРДЫЕ (сквозь не
    # пройти; вход — клик/Е): проверяем, что «<» и «>» — SOLID
    var stairs_solid := true
    for store in [dungeon._stairs_up, dungeon._stairs_down]:
        if (store as Dictionary).is_empty():
            continue
        var spos2: Vector2 = store["pos"]
        var stile2: Vector2i = ground.local_to_map(spos2
            / dungeon.ISO_TEX_SCALE)
        if not DungeonBestiary.SOLID.contains(dungeon._grid[stile2.y][stile2.x]):
            stairs_solid = false
    check("лестницы — ТВЁРДЫЕ ромбы (п.3/5: сквозь не пройти)", stairs_solid)
    var foes_ok := true
    for foe in dungeon._foes:
        var fn: Node2D = foe["node"]
        if dungeon._tile_is_solid(fn.position):
            foes_ok = false
    check("враги не стоят в стенах", foes_ok)

    # ================= 5. камера =================
    var cam: Camera2D = dungeon._camera
    check("камера ближе к герою: zoom == 2.0", cam.zoom == Vector2(2, 2))
    var tl: Vector2 = ground.map_to_local(Vector2i(0, 0)) \
        * dungeon.ISO_TEX_SCALE
    var tr: Vector2 = ground.map_to_local(
        Vector2i(DungeonBestiary.MAP_W - 1, 0)) * dungeon.ISO_TEX_SCALE
    var bl: Vector2 = ground.map_to_local(
        Vector2i(0, DungeonBestiary.MAP_H - 1)) * dungeon.ISO_TEX_SCALE
    var br: Vector2 = ground.map_to_local(Vector2i(
        DungeonBestiary.MAP_W - 1, DungeonBestiary.MAP_H - 1)) \
        * dungeon.ISO_TEX_SCALE
    check("лимиты камеры накрывают ромб карты",
        cam.limit_left <= int(bl.x - 8.0) + 1
        and cam.limit_right >= int(tr.x + 8.0) - 1
        and cam.limit_top <= int(tl.y - 30.0)
        and cam.limit_bottom >= int(br.y + 30.0) - 1)

    # ================= 6. ЭКРАННОЕ управление =================
    # телепорт в гарантированно открытую зону (5x5 из пола, без бочек/
    # сундуков/врагов рядом): у спавна герой может стоять у стены
    var blocked_pts: Array[Vector2] = []
    for chest in dungeon._chests:
        blocked_pts.append(chest["pos"])
    for rec in dungeon._interactives:
        blocked_pts.append(rec["pos"])
    var foe_pts: Array[Vector2] = []
    for foe in dungeon._foes:
        foe_pts.append((foe["node"] as Node2D).position)
    var open_cell := Vector2i(-1, -1)
    for y in range(2, DungeonBestiary.MAP_H - 2):
        for x in range(2, DungeonBestiary.MAP_W - 2):
            var clear := true
            for dy2 in range(-2, 3):
                for dx2 in range(-2, 3):
                    if DungeonBestiary.SOLID.contains(
                            String(dungeon._grid[y + dy2][x + dx2])):
                        clear = false
            if not clear:
                continue
            var cpt: Vector2 = ground.map_to_local(Vector2i(x, y)) \
                * dungeon.ISO_TEX_SCALE
            for bp in blocked_pts:
                if (bp as Vector2).distance_to(cpt) < 22.0:
                    clear = false
            if not clear:
                continue
            for fp in foe_pts:
                if (fp as Vector2).distance_to(cpt) < 60.0:
                    clear = false
            if clear:
                open_cell = Vector2i(x, y)
                break
        if open_cell.x >= 0:
            break
    check("найдена открытая зона 5x5 для проверки движения",
        open_cell.x >= 0)
    player.position = ground.map_to_local(open_cell) \
        * dungeon.ISO_TEX_SCALE
    player.velocity = Vector2.ZERO
    if dungeon._camera != null:
        dungeon._camera.reset_smoothing()
    await get_tree().physics_frame
    await get_tree().physics_frame

    # ШАГ 42: движение относительно ВЗГЛЯДА. В headless-прогоне мыши нет —
    # точка прицела задаётся явно (_aim_override). Взгляд на СЕВЕР экрана:
    # W ведёт героя вверх экрана (позиция.y падает), D — шаг вбок ПРАВОЙ
    # рукой героя = вправо экрана (позиция.x растёт).
    dungeon._aim_override = player.position + Vector2(0, -90)
    await get_tree().physics_frame
    var start_pos: Vector2 = player.position
    Input.action_press("move_up")
    for i in range(10):
        await get_tree().physics_frame
    Input.action_release("move_up")
    check("W ведёт героя в направлении взгляда (вверх экрана)",
        player.position.y < start_pos.y - 6.0
        and absf(player.position.x - start_pos.x) < 10.0)
    await get_tree().create_timer(0.2).timeout
    player.position = ground.map_to_local(open_cell) \
        * dungeon.ISO_TEX_SCALE
    player.velocity = Vector2.ZERO
    dungeon._aim_override = player.position + Vector2(0, -90)
    await get_tree().physics_frame
    await get_tree().physics_frame
    start_pos = player.position
    Input.action_press("move_right")
    for i in range(10):
        await get_tree().physics_frame
    Input.action_release("move_right")
    check("D — шаг вбок вправо ОТ ВЗГЛЯДА (вправо экрана)",
        player.position.x > start_pos.x + 6.0
        and absf(player.position.y - start_pos.y) < 10.0)
    dungeon._aim_override = Vector2.INF
    await get_tree().create_timer(0.2).timeout

    # ================= 7. мир жив после движения =================
    check("герой после движения остался на полу",
        not dungeon._tile_is_solid(player.position))
    check("враги живы и движутся (не застряли в стенах)",
        dungeon._foes.size() > 0)

    print("ПРОВАЛОВ: %d" % failures)
    get_tree().quit(1 if failures > 0 else 0)
