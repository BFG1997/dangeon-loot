## Шаг 37 — ВСЕ ОБЪЕКТЫ данжа ИЗОМЕТРИЧЕСКИ (по геометрии 2:1)
## (обновлено под шаг 38: атласы и спрайты HD 2x, координаты те же):
##   1) атлас стен с ОКНАМИ: 256x3360 (42 ряда блоков 32x80, шаг 42), ряды 26..41 —
##      16 тем x 3 варианта (арка/решёт/роза); стекло светится;
##   2) окна появляются ТОЛЬКО на фасадах, смотрящих в помещение
##      (сосед (x+1,y) или (x,y+1) — не стена), детерминированно по хэшу;
##   3) у оконных тайлов та же коллизия-ромб и texture_origin (0,16);
##   4) объекты перерисованы по изогеометрии в HD 2x и посажены основанием
##      на ромб: бочка 32x40, ящик 32x36, мешки 32x28, фонарь 28x52,
##      трон 52x60, факел 28x44, жаровня 32x40, кристаллы 32x44,
##      сундук 32x32 (закрытый/открытый), дверь 32x48 (накладка на
##      фасады, оффсет (0,8)), лестницы 56x68, портал-кольцо 60x36;
##   5) дверь данжа — door_iso.png (старый door_dungeon.png 32x16 — хабу);
##   6) регрессия изометрии шагов 36/38: проекция, Y-sort, камера.
## Запуск: godot --headless --path . res://tests/step37_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func _ready() -> void:
    # ================= 1. атлас стен с окнами =================
    var wall_tex: Texture2D = load(
        "res://assets/tilesets/dungeon_tiles_iso_wall.png")
    # шаг 44: cutaway-ряды удвоили атлас (3360 → 6720)
    check("атлас стен HD: 256x6720 (42 ряда + 42 cutaway-ряда, шаг 42/44)",
        wall_tex.get_size() == Vector2(256, 6720))
    var wimg := Image.new()
    wimg.load(ProjectSettings.globalize_path(
        "res://assets/tilesets/dungeon_tiles_iso_wall.png"))
    # оконные ряды: стекло светится (яркие пиксели в фасадной зоне, 2x)
    var window_rows_ok := true
    for r in range(26, 42):
        var lit := 0
        for y in range(r * 80 + 16, r * 80 + 80):
            for x in range(0, 256):
                var p := wimg.get_pixel(x, y)
                if p.a > 0.9 and p.r8 + p.g8 + p.b8 > 380:
                    lit += 1
        if lit < 12:
            window_rows_ok = false
    check("все 16 тем получили светящиеся окна (ряды 26..41)", window_rows_ok)
    # старые ряды не тронуты: базовая стена (2,0) ещё здесь
    check("старая стена (2,0) на месте",
        wimg.get_pixel(2 * 32 + 16, 40).a > 0.9)
    # у оконного тайла: ромб-верх закрашен, углы над ромбом прозрачны
    check("окно (0,26): ромб-верх закрашен",
        wimg.get_pixel(16, 26 * 80 + 8).a > 0.9)
    check("окно (0,26): угол над ромбом прозрачен",
        wimg.get_pixel(0, 26 * 80).a < 0.1)

    # ================= 2. объектные спрайты (HD 2x) =================
    # шаг 39: данж берёт HD-копии (*_hd.png), хабу и меню возвращены
    # старые 2D-спрайты 1x (barrel 16x16, сундуки 16x16 и т.д.)
    var sizes := {
        "res://assets/sprites/props/barrel_hd.png": Vector2(32, 40),
        "res://assets/sprites/props/crate_hd.png": Vector2(32, 36),
        "res://assets/sprites/props/sacks_hd.png": Vector2(32, 28),
        "res://assets/sprites/props/lantern_hd.png": Vector2(28, 52),
        "res://assets/sprites/props/throne_hd.png": Vector2(52, 60),
        "res://assets/sprites/props/torch_0_hd.png": Vector2(28, 44),
        "res://assets/sprites/props/brazier_0_hd.png": Vector2(32, 40),
        "res://assets/sprites/props/crystal_0_hd.png": Vector2(32, 44),
        "res://assets/sprites/props/crystal_violet_0_hd.png": Vector2(32, 44),
        "res://assets/sprites/chest_closed_hd.png": Vector2(32, 32),
        "res://assets/sprites/chest_open_hd.png": Vector2(32, 32),
        "res://assets/sprites/props/door_iso.png": Vector2(32, 48),
        "res://assets/sprites/dungeon/stairs_up.png": Vector2(56, 68),
        "res://assets/sprites/dungeon/stairs_down.png": Vector2(56, 68),
        "res://assets/sprites/dungeon/portal.png": Vector2(60, 36),
    }
    var sizes_ok := true
    for path in sizes:
        var t: Texture2D = load(path)
        if t == null or t.get_size() != sizes[path]:
            sizes_ok = false
            print("  ! размер не совпал: ", path, " ", t.get_size())
    check("все 15 изо-спрайтов данжа — HD 2x (*_hd, размеры шага 38)",
        sizes_ok)
    # хаб и меню вернули СТАРЫЕ 2D-модели (шаг 39): пропы 1x и сундуки 16x16
    var hub_sizes := {
        "res://assets/sprites/props/barrel.png": Vector2(16, 16),
        "res://assets/sprites/props/crate.png": Vector2(16, 16),
        "res://assets/sprites/props/sacks.png": Vector2(16, 12),
        "res://assets/sprites/props/lantern.png": Vector2(16, 32),
        "res://assets/sprites/props/throne.png": Vector2(32, 32),
        "res://assets/sprites/props/brazier_0.png": Vector2(16, 22),
        "res://assets/sprites/props/torch_0.png": Vector2(16, 24),
        "res://assets/sprites/props/crystal_0.png": Vector2(16, 22),
        "res://assets/sprites/chest_closed.png": Vector2(16, 16),
        "res://assets/sprites/chest_open.png": Vector2(16, 16),
    }
    var hub_ok := true
    for path in hub_sizes:
        var t: Texture2D = load(path)
        if t == null or t.get_size() != hub_sizes[path]:
            hub_ok = false
            print("  ! размер хаба не совпал: ", path, " ",
                t.get_size() if t != null else Vector2.ZERO)
    check("хаб/меню: старые 2D-спрайты 1x восстановлены", hub_ok)
    # хаб остался со старой дверью 32x16
    var hub_door: Texture2D = load("res://assets/sprites/props/door_dungeon.png")
    check("дверь хаба door_dungeon.png прежняя (32x16)",
        hub_door.get_size() == Vector2(32, 16))
    # дверь-накладка: ромб-верх прозрачен, фасады с дверью закрашены (2x)
    var dimg := Image.new()
    dimg.load(ProjectSettings.globalize_path(
        "res://assets/sprites/props/door_iso.png"))
    check("дверь: ромб-верх прозрачен (накладка)",
        dimg.get_pixel(16, 0).a < 0.1 and dimg.get_pixel(16, 4).a < 0.1)
    # верхняя кромка дверей повторяет наклон кромки фасада (ступеньки),
    # поэтому проверяем полотно двери в средней зоне фасада
    check("дверь: полотно на обоих фасадах закрашено",
        dimg.get_pixel(4, 24).a > 0.9 and dimg.get_pixel(26, 24).a > 0.9
        and dimg.get_pixel(8, 36).a > 0.9 and dimg.get_pixel(22, 36).a > 0.9)

    # ================= 3. сцена: этаж 1 данжа 1 =================
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(3601)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().process_frame
    await get_tree().process_frame

    var ground: TileMapLayer = dungeon._ground
    check("данж построился", ground != null)
    # ---- окна реально используются на этаже
    var window_cells := 0
    var interior_walls := 0
    var window_tile_ok := true
    var atlas: TileSetAtlasSource = ground.tile_set.get_source(
        dungeon._wall_source_id) as TileSetAtlasSource
    for y in range(DungeonBestiary.MAP_H):
        for x in range(DungeonBestiary.MAP_W):
            var sym := String(dungeon._grid[y][x])
            if sym != "#":
                continue
            var interior := false
            for n in [Vector2i(x + 1, y), Vector2i(x, y + 1)]:
                if n.x >= 0 and n.y >= 0 and n.x < DungeonBestiary.MAP_W \
                        and n.y < DungeonBestiary.MAP_H \
                        and not DungeonBestiary.SOLID.contains(
                            String(dungeon._grid[n.y][n.x])):
                    interior = true
            if interior:
                interior_walls += 1
            var coords: Vector2i = dungeon._wall_body.get_cell_atlas_coords(Vector2i(x, y))
            if coords.y >= 26:
                window_cells += 1
                if not interior:
                    window_tile_ok = false   # окно смотрит в стену — ошибка
                var td := atlas.get_tile_data(coords, 0)
                if td == null or td.texture_origin != dungeon.ISO_WALL_ORIGIN:
                    window_tile_ok = false
    check("окна появились на этаже (>= 5)", window_cells >= 5)
    check("окна ТОЛЬКО на фасадах в помещение, origin и данные целы",
        window_tile_ok)
    var share := float(window_cells) / maxf(1.0, float(interior_walls))
    check("доля окон среди «комнатных» стен правдоподобна (5..30%)",
        share > 0.05 and share < 0.30)
    # ---- у оконного тайла коллизия-ромб из 4 точек
    var wdata := atlas.get_tile_data(Vector2i(0, 26), 0)
    var poly := wdata.get_collision_polygon_points(0, 0)
    check("оконный тайл: коллизия-ромб из 4 точек", poly.size() == 4)

    # ---- объекты стоят на своих ромбах (оффсеты шага 37, холсты 2x)
    var chest_off_ok := true
    for chest in dungeon._chests:
        var spr: Sprite2D = chest["sprite"]
        if spr.position != Vector2(0, dungeon._iso_obj_off(
                dungeon.CHEST_ISO_H, dungeon.CHEST_SCALE)):
            chest_off_ok = false
    check("сундуки посажены основанием на ромб (оффсет шага 37)",
        chest_off_ok or dungeon._chests.is_empty())
    var prop_off_ok := true
    for rec in dungeon._interactives:
        var kind := String(rec["kind"])
        if dungeon.ANIM_PROP_ISO_H.has(kind) or dungeon.PROP_ISO_H.has(kind):
            var node: Node2D = rec["sprite"]
            var h: int = dungeon.ANIM_PROP_ISO_H.get(kind,
                dungeon.PROP_ISO_H.get(kind, 44))
            var s: float = dungeon.ANIM_PROP_SCALE \
                if dungeon.ANIM_PROP_ISO_H.has(kind) else dungeon.PROP_SCALE
            if absf(node.position.y - dungeon._iso_obj_off(h, s)) > 0.01:
                prop_off_ok = false
    check("реквизит посажен по изо-оффсетам", prop_off_ok)
    var door_off_ok := true
    for rec in dungeon._doors:
        # ШАГ 51: двери — ИЗО-спрайты (параллелограмм в плоскости фасада):
        # текстура door_ew/door_ns, оффсет по ориентации, z_index=2
        var spr51: Sprite2D = rec["sprite"]
        if spr51 == null or not (spr51.texture.resource_path.findn("door_ew") >= 0
                or spr51.texture.resource_path.findn("door_ns") >= 0):
            door_off_ok = false
    check("двери данжа: ИЗО-текстуры шага 51 (door_ew/door_ns)",
        door_off_ok or dungeon._doors.is_empty())
    var stairs_ok := true
    for store in [dungeon._stairs_up, dungeon._stairs_down]:
        if (store as Dictionary).is_empty():
            continue
        # fix49/шаг 48: «вверх» — объёмная 3D-модель PropDoll (окно диорамы),
        # «вниз» — ДЫРА в полу (тайл ряда 26, ни спрайта, ни модели);
        # ШАГ 51: «вверх» — ИЗО-спрайт stairs_up_iso (56x96, z_index 2)
        if store == dungeon._stairs_down:
            continue   # дыра — только тайл (проверяется в fix_test 4а/4б)
        var marker: Node2D = null
        for ch in dungeon._level_root.get_children():
            # ШАГ 54: лестница вверх сортируется на cy + STAIRS_SORT_DY
            if ch is Node2D and (ch as Node2D).position.distance_to(
                    store["pos"]) < 6.0 \
                    and (ch as Node2D).get_child_count() > 2:
                marker = ch
        if marker == null:
            stairs_ok = false
            continue
        var found := false
        for ch in marker.get_children():
            if ch is Sprite2D and (ch as Sprite2D).texture != null:
                var ts := (ch as Sprite2D).texture.get_size()
                # ШАГ 53: цельная изо-лестница (холст 4x 288x248);
                # прежние 152x116 (шаг 52) / 56x96 (шаг 51) — фоллбеки
                if ts == Vector2(288, 248) or ts == Vector2(152, 116) \
                        or ts == Vector2(56, 96):
                    found = true
        if not found:
            stairs_ok = false
    check("лестница вверх: ИЗО-спрайт шага 52 (152x116) на маркере",
        stairs_ok)
    # факелы: у каждой стойки есть спрайт-пламя и свет (узлы Torch_*)
    var torch_ok := 0
    for ch in dungeon._entities.get_children():
        if String(ch.name).begins_with("Torch_"):
            torch_ok += 1
    check("факелы-стойки на этаже есть (Torch_* узлы)", torch_ok > 0)

    # ================= 4. регрессия изометрии (шаги 36/38) =================
    var ts: TileSet = ground.tile_set
    check("tile_shape == ISOMETRIC (не сломали)",
        ts.tile_shape == TileSet.TILE_SHAPE_ISOMETRIC)
    var roundtrip := true
    for t in [Vector2i(2, 2), Vector2i(31, 23), Vector2i(50, 40)]:
        var p: Vector2 = ground.map_to_local(t) * dungeon.ISO_TEX_SCALE
        if ground.local_to_map(p / dungeon.ISO_TEX_SCALE) != t:
            roundtrip = false
    check("проекция сетка<->мир работает", roundtrip)
    check("Y-sort включён (уровень/стены/сущности), пол отделён",
        dungeon._level_root.y_sort_enabled and dungeon._wall_body.y_sort_enabled
        and not ground.y_sort_enabled and dungeon._entities.y_sort_enabled)
    check("камера ближе к герою: zoom 2.0",
        dungeon._camera.zoom == Vector2(2, 2))
    var chest_free := true
    for chest in dungeon._chests:
        for ch in (chest["node"] as Node2D).get_children():
            if ch is StaticBody2D:
                chest_free = false
    check("сундуки по-прежнему ПРОХОДИМЫ", chest_free)

    print("ПРОВАЛОВ: %d" % failures)
    get_tree().quit(1 if failures > 0 else 0)
