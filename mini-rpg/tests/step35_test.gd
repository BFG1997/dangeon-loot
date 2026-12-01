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
    if dungeon._doors.size() >= 1:
        var dspr: Node2D = dungeon._doors[0]["sprite"]
        check("спрайт двери крупнее (HD 0.65)",
            absf(dspr.scale.x - dungeon.DOOR_SCALE) < 0.01)

    # ---- лестницы: отдельные спрайты, крупнее (HD 0.75 при холсте 2x)
    check("лестница вверх зарегистрирована",
        dungeon._stairs_up.has("area") and dungeon._stairs_up["area"] != null)
    check("лестница вниз зарегистрирована",
        dungeon._stairs_down.has("area") and dungeon._stairs_down["area"] != null)
    var up_tex := _stairs_sprite_tex(dungeon._stairs_up)
    var down_tex := _stairs_sprite_tex(dungeon._stairs_down)
    check("лестница вверх — спрайт stairs_up.png",
        up_tex.ends_with("stairs_up.png"))
    check("лестница вниз — спрайт stairs_down.png",
        down_tex.ends_with("stairs_down.png"))
    var up_spr := _stairs_sprite(dungeon._stairs_up)
    var down_spr := _stairs_sprite(dungeon._stairs_down)
    check("спрайты лестниц крупнее (HD 0.75)",
        up_spr != null and absf(up_spr.scale.x - dungeon.STAIRS_SCALE) < 0.01
        and down_spr != null and absf(down_spr.scale.x - dungeon.STAIRS_SCALE) < 0.01)

    # ---- спец-тайлы атласа на прежних координатах
    check("спец-тайлы на месте (лестницы/выход/колонна/кости/паутина/кровь)",
        dungeon._tile_coord("<", 0, 0) == Vector2i(0, 2)
        and dungeon._tile_coord(">", 0, 0) == Vector2i(1, 2)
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
