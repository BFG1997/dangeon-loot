## Шаг 35 — мир лучше и разнообразнее:
##   1) атлас перерисован и расширен: 128x416 (26 рядов по 16px); у 16 тем
##      есть ряд вариантов (10-25): кол. 0-2 — стены, кол. 3-7 — полы;
##   2) кладка разнообразна: на этаже реально встречаются >=2 варианта
##      стены и >=5 вариантов пола (пулы темы + хэш клетки);
##   3) камера в подземельях ближе к герою: zoom == 2.0;
##   4) объекты крупнее: сундуки 1.35, реквизит 1.4, жаровни/кристаллы
##      и факелы 1.3, запертые двери 1.3, лестницы/портал 1.5;
##   5) сундуки ПРОХОДИМЫ: у сундука нет StaticBody2D (Area2D остался,
##      физическая точка сундука пуста на слое стен);
##   6) лестницы и портал — отдельные спрайты (stairs_up/stairs_down/
##      portal.png), спец-тайлы атласа на прежних координатах.
## Запуск: godot --headless --path . res://tests/step35_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func _ready() -> void:
    # ================= 1. атлас и спрайты =================
    var atlas: Texture2D = load("res://assets/tilesets/dungeon_tiles.png")
    check("атлас расширен до 128x416 (26 рядов)",
        atlas.get_size() == Vector2(128, 416))
    for p in ["res://assets/sprites/dungeon/stairs_up.png",
            "res://assets/sprites/dungeon/stairs_down.png",
            "res://assets/sprites/dungeon/portal.png"]:
        check("спрайт на диске: %s" % p.get_file(), ResourceLoader.exists(p))

    # ================= 2. var_row у всех 16 тем =================
    var rows := {}
    for arr in [DungeonBestiary.THEMES, DungeonBestiary.THEMES_2,
            DungeonBestiary.THEMES_3, DungeonBestiary.THEMES_4]:
        for t in arr:
            var vr := int(t.get("var_row", -1))
            check("тема %s: var_row %d в диапазоне 10..25"
                % [String(t.get("id", "?")), vr], vr >= 10 and vr <= 25)
            rows[vr] = String(t.get("id", "?"))
    check("все 16 var_row уникальны (10..25)", rows.size() == 16)

    # ================= 3. сцена: этаж 1 данжа 1 =================
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(3501)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().process_frame
    await get_tree().process_frame

    check("данж построился (160x118, шаг 42)", dungeon._grid.size()
        == DungeonBestiary.MAP_H)
    check("пул стен темы: базовая x2 + 3 варианта (5)",
        dungeon._wall_pool.size() == 5)
    check("пул полов темы: базовые x2 + 5 вариантов (11)",
        dungeon._floor_pool.size() == 11)

    # ---- разнообразие кладки по фактической сетке этажа
    var walls := {}
    var floors := {}
    for y in range(DungeonBestiary.MAP_H):
        var row: String = dungeon._grid[y]
        for x in range(DungeonBestiary.MAP_W):
            var sym := String(row[x])
            var c: Vector2i = dungeon._tile_coord(sym, x, y)
            if sym == "#":
                walls[c] = true
            elif sym == ".":
                floors[c] = true
    check("на этаже >= 2 вариантов стены (из 4 возможных)",
        walls.size() >= 2)
    check("на этаже >= 5 вариантов пола (из 8 возможных)",
        floors.size() >= 5)

    # ---- камера ближе к герою
    var cam: Camera2D = dungeon._camera
    check("камера подземелья есть", cam != null)
    if cam != null:
        check("камера ближе: zoom == 2.0 (было 1.0)",
            absf(cam.zoom.x - 2.0) < 0.01 and absf(cam.zoom.y - 2.0) < 0.01)
        # шаг 36: изометрия — лимиты по ромбу карты (крайние клетки)
        check("лимиты камеры накрывают ромб карты",
            cam.limit_right > 400 and cam.limit_left < -300
            and cam.limit_bottom > 400 and cam.limit_top < -10)

    # ---- сундуки: крупнее и ПРОХОДИМЫ
    check("сундуков на этаже есть", dungeon._chests.size() >= 1)
    var chest_ok := true
    var chest_area_ok := true
    var chest_scale_ok := true
    for chest in dungeon._chests:
        var node: Node2D = chest["node"]
        var has_body := false
        var has_area := false
        var spr: Node2D = chest["sprite"]
        if absf(spr.scale.x - dungeon.CHEST_SCALE) > 0.01:
            chest_scale_ok = false
        for child in node.get_children():
            if child is StaticBody2D:
                has_body = true
            if child is Area2D:
                has_area = true
        if has_body:
            chest_ok = false
        if not has_area:
            chest_area_ok = false
    check("ни у одного сундука нет StaticBody2D (проходим)", chest_ok)
    check("у сундуков осталась зона клика (Area2D)", chest_area_ok)
    # шаг 38: холсты спрайтов 2x — масштабы поделены на 2 (мир прежний:
    # 0.675*32 == 1.35*16 и т.д.), проверяем по константам данжа
    check("спрайт сундука крупнее (HD 0.675 при холсте 2x)", chest_scale_ok)
    # физическая проверка: точка сундука пуста на слое стен (1)
    if dungeon._chests.size() > 0:
        await get_tree().physics_frame
        var chest_pos: Vector2 = dungeon._chests[0]["pos"]
        var q := PhysicsPointQueryParameters2D.new()
        q.position = chest_pos
        q.collision_mask = 1
        var hits: Array = dungeon.get_world_2d().direct_space_state \
            .intersect_point(q)
        check("физика: точка сундука свободна на слое стен", hits.is_empty())

    # ---- реквизит крупнее (HD: статичный 0.7, анимир. 0.65 при холстах 2x)
    check("интерактивного реквизита на этаже есть",
        dungeon._interactives.size() >= 1)
    var static_ok := false
    var anim_ok := false
    var anim_seen := false
    var anim_kinds := ["brazier", "crystal", "crystal_violet"]
    for rec in dungeon._interactives:
        var kind := String(rec["kind"])
        var spr: Node2D = rec["sprite"]
        if kind in ["barrel", "crate", "sacks", "lantern", "throne"]:
            static_ok = static_ok or absf(spr.scale.x - dungeon.PROP_SCALE) < 0.01
        elif kind in anim_kinds:
            anim_seen = true
            anim_ok = anim_ok or absf(spr.scale.x - dungeon.ANIM_PROP_SCALE) < 0.01
    check("статичный реквизит крупнее (HD 0.7 при холсте 2x)", static_ok)
    check("анимированный реквизит крупнее (HD 0.65)",
        anim_ok or not anim_seen)

    # ---- факелы крупнее (HD 0.65 при холсте 2x)
    var torch_ok := false
    for child in dungeon._entities.get_children():
        if String(child.name).begins_with("Torch_"):
            for sub in child.get_children():
                if sub is AnimatedSprite2D:
                    torch_ok = absf(sub.scale.x - dungeon.TORCH_SCALE) < 0.01
            break
    check("факел крупнее (HD 0.65 при холсте 2x)", torch_ok)

    # ---- запертые двери крупнее (HD 0.65 при холсте 2x)
    check("запертые двери на этаже есть", dungeon._doors.size() >= 1)
    # ШАГ 51/52: двери — ИЗО-СПРАЙТЫ (Sprite2D поверх фасада стены):
    # полотно-параллелограмм в плоскости фасада, DOOR_ISO_SCALE.
    for _i in range(12):
        await get_tree().physics_frame
    if dungeon._doors.size() >= 1:
        var rec0: Dictionary = dungeon._doors[0]
        var dspr: Node2D = rec0.get("sprite")
        if dspr == null and rec0.get("prop") != null:
            dspr = (rec0["prop"] as PropDoll).sprite_node()
        if dspr != null and dspr is Sprite2D:
            var dtex: Texture2D = (dspr as Sprite2D).texture
            check("спрайт двери создан (изо-полотно)",
                absf((dspr as Sprite2D).scale.x - dungeon.DOOR_ISO_SCALE) < 0.05
                and dtex != null
                and String(dtex.resource_path).contains("door_"))
        else:
            check("спрайт двери создан", false)

    # ---- лестницы (ШАГ 53): «вверх» — ИЗО-СПРАЙТ stairs_up_iso
    # (5 ступеней + площадка, холст 4x, скейл 0.25); «вниз» — КОЛОДЕЦ
    # stairs_down_iso (кромка/шахта/марш/свечение) поверх тайла дыры.
    check("лестница вверх зарегистрирована",
        dungeon._stairs_up.has("area") and dungeon._stairs_up["area"] != null)
    check("лестница вниз зарегистрирована",
        dungeon._stairs_down.has("area") and dungeon._stairs_down["area"] != null)
    var up_iso := false
    var marker_up: Node2D = null
    for ch in dungeon._level_root.get_children():
        # ШАГ 54: лестница вверх сортируется на cy + STAIRS_SORT_DY
        if ch is Node2D and (ch as Node2D).position.distance_to(
                dungeon._stairs_up["pos"]) < 6.0:
            marker_up = ch
    if marker_up != null:
        for c in marker_up.get_children():
            if c is Sprite2D:
                var t_up: Texture2D = (c as Sprite2D).texture
                if t_up != null \
                        and String(t_up.resource_path) \
                        == dungeon.STAIRS_UP_ISO_TEX:
                    up_iso = absf((c as Sprite2D).scale.x
                        - dungeon.STAIRS_UP_ISO_SCALE) < 0.05
    check("лестница ВВЕРХ — изо-спрайт stairs_up_iso (шаг 53)", up_iso)
    var down_iso := false
    var marker_down: Node2D = null
    for ch in dungeon._level_root.get_children():
        if ch is Node2D and (ch as Node2D).position.distance_to(
                dungeon._stairs_down["pos"]) < 6.0:
            marker_down = ch
    if marker_down != null:
        for c in marker_down.get_children():
            # ШАГ 48/57: спуск вниз — ОБЪЁМНЫЙ PropDoll (диорама:
            # ступени в тёмный проём); плоский колодец stairs_down_iso —
            # только фолбэк, когда диораме не хватило слотов
            if c is PropDoll:
                down_iso = true
            if c is Sprite2D:
                var t_dn: Texture2D = (c as Sprite2D).texture
                if t_dn != null \
                        and String(t_dn.resource_path) \
                        == dungeon.STAIRS_DOWN_ISO_TEX:
                    down_iso = absf((c as Sprite2D).scale.x
                        - dungeon.STAIRS_DOWN_ISO_SCALE) < 0.05
    check("лестница ВНИЗ — объёмный PropDoll или колодец stairs_down_iso (шаг 57)",
        down_iso)
    check("лестница ВНИЗ — тайл ДЫРЫ атласа (ряд 26)",
        dungeon._tile_coord(">", 0, 0) == dungeon.TILE_HOLE)

    # ---- спец-тайлы атласа на прежних координатах (кроме «>» — дыра)
    check("спец-тайлы на месте (лестница вверх/выход/колонна/декор)",
        dungeon._tile_coord("<", 0, 0) == Vector2i(0, 2)
        and dungeon._tile_coord("X", 0, 0) == Vector2i(2, 2)
        and dungeon._tile_coord("o", 0, 0) == Vector2i(1, 0)
        and dungeon._tile_coord("b", 0, 0) == Vector2i(3, 1)
        and dungeon._tile_coord("w", 0, 0) == Vector2i(3, 2)
        and dungeon._tile_coord("x", 0, 0) == Vector2i(4, 2)
        and dungeon._tile_coord("p", 0, 0) == Vector2i(1, 3)
        and dungeon._tile_coord("m", 0, 0) == Vector2i(2, 3))

    # ---- переход на этаж 2: тема сменилась, пулы пересобрались
    dungeon._goto_floor(2)
    await get_tree().process_frame
    await get_tree().process_frame
    var theme2: Dictionary = dungeon._theme
    var vr2 := int(theme2.get("var_row", -1))
    var pool_ok := true
    for c in dungeon._wall_pool:
        if int(c.y) != 0 and int(c.y) != vr2:
            pool_ok = false
    check("этаж 2: пулы стен пересобраны под тему этажа (var_row %d)" % vr2,
        pool_ok and dungeon._wall_pool.size() == 5)
    var walls2 := {}
    for y in range(DungeonBestiary.MAP_H):
        var row: String = dungeon._grid[y]
        for x in range(DungeonBestiary.MAP_W):
            if String(row[x]) == "#":
                walls2[dungeon._tile_coord("#", x, y)] = true
    check("этаж 2: кладка разнообразна и из НОВОЙ темы",
        walls2.size() >= 2 and vr2 != 10)

    dungeon.queue_free()
    await get_tree().process_frame

    print("ПРОВАЛОВ: %d" % failures)
    if failures == 0:
        print("STEP35: ВСЁ ОК")
    else:
        print("STEP35: ЕСТЬ ПРОБЛЕМЫ")
    get_tree().quit(1 if failures > 0 else 0)

func _stairs_sprite(store: Dictionary) -> Sprite2D:
    if not store.has("area") or store["area"] == null:
        return null
    var marker: Node2D = (store["area"] as Area2D).get_parent()
    for child in marker.get_children():
        if child is Sprite2D and (child as Sprite2D).texture != null:
            var tex: Texture2D = (child as Sprite2D).texture
            var path := tex.resource_path
            if path.ends_with("stairs_up.png") \
                    or path.ends_with("stairs_down.png"):
                return child
    return null

func _stairs_sprite_tex(store: Dictionary) -> String:
    var spr := _stairs_sprite(store)
    if spr == null:
        return ""
    return (spr.texture as Texture2D).resource_path
