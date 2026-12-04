## Шаг 38 — HD-ТЕКСТУРЫ и ПОЛУПРОЗРАЧНЫЕ БЛИЖНИЕ СТЕНЫ:
##   1) все атласы/спрайты объектов данжа перерисованы в 2x (HD):
##      пол 256x416 (клетки 32x16), стены 256x3360 (блоки 32x80, шаг 42), 15 спрайтов
##      объектов x2; TileSet 32x16 + слой scale 0.5 — мировая сетка прежняя;
##   2) СТЕНА МЕЖДУ КАМЕРОЙ И СУЩНОСТЬЮ ПОЛУПРОЗРАЧНА: у каждой стены есть
##      альтернативные тайлы-«ступени» (GHOST_RUNG_ALPHA шага 43, та же
##      коллизия-ромб); когда за фасадом стены стоит герой/враг/союзник,
##      клетка переключается на «призрачную» альтернативу
##      (_update_wall_ghosts(instant));
##   3) ЗАПЕРТЫЕ ДВЕРИ гаснут вместе со стеной своей клетки (спрайт);
##   4) коллизия НЕ страдает: герой упирается в стену и в призрачную стену;
##      сундуки проходимы; дверь тратит ключ и гаснет-состояние сбрасывается.
## Запуск: godot --headless --path . res://tests/step38_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func _ready() -> void:
    # ================= 1. HD-атласы и спрайты (2x) =================
    var floor_tex: Texture2D = load(
        "res://assets/tilesets/dungeon_tiles_iso_floor.png")
    var wall_tex: Texture2D = load(
        "res://assets/tilesets/dungeon_tiles_iso_wall.png")
    # РАБОТА НАД ОШИБКАМИ (п.4): атлас полов расширен рядом 26 (дыра)
    check("атлас полов HD 256x432 (клетки 32x16 + ряд дыры)",
        floor_tex.get_size() == Vector2(256, 432))
    # шаг 44: cutaway-ряды удвоили атлас стен (3360 → 6720)
    check("атлас стен HD 256x6720 (блоки 32x80, шаг 42/44)",
        wall_tex.get_size() == Vector2(256, 6720))
    var fimg := Image.new()
    fimg.load(ProjectSettings.globalize_path(
        "res://assets/tilesets/dungeon_tiles_iso_floor.png"))
    var wimg := Image.new()
    wimg.load(ProjectSettings.globalize_path(
        "res://assets/tilesets/dungeon_tiles_iso_wall.png"))
    # HD-детальность: в кладке фасада есть МИНИМУМ 4 уровня яркости
    # (шов/блик/тело/тень) — вертикальный срез фасада стены (2,0), зона 2x
    var shades := {}
    for y in range(8, 48):
        var p := wimg.get_pixel(2 * 32 + 6, y)
        if p.a > 0.9:
            shades[int((p.r8 + p.g8 + p.b8) / 24)] = true
    check("HD-кладка: фасад многотоновый (>= 4 уровней яркости)",
        shades.size() >= 4)
    var sizes := {
        "res://assets/sprites/props/barrel_hd.png": Vector2(32, 40),
        "res://assets/sprites/props/crate_hd.png": Vector2(32, 36),
        "res://assets/sprites/props/sacks_hd.png": Vector2(32, 28),
        "res://assets/sprites/props/lantern_hd.png": Vector2(28, 52),
        "res://assets/sprites/props/throne_hd.png": Vector2(52, 60),
        "res://assets/sprites/props/torch_1_hd.png": Vector2(28, 44),
        "res://assets/sprites/props/brazier_1_hd.png": Vector2(32, 40),
        "res://assets/sprites/props/crystal_1_hd.png": Vector2(32, 44),
        "res://assets/sprites/props/crystal_violet_1_hd.png": Vector2(32, 44),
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
    check("все 15 спрайтов данжа — HD 2x (*_hd шага 39)", sizes_ok)

    # ================= 2. сцена: этаж 1 данжа 1 =================
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(3801)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().process_frame
    await get_tree().process_frame

    var ground: TileMapLayer = dungeon._ground
    check("данж построился", ground != null)
    # посадка «основание на ромбе» не изменилась (h*s шага 37 сохранён)
    check("посадка объектов прежняя: оффсеты h*s шага 37",
        is_equal_approx(dungeon._iso_obj_off(dungeon.PROP_ISO_H["barrel"],
                dungeon.PROP_SCALE), -11.0)
        and is_equal_approx(dungeon._iso_obj_off(dungeon.CHEST_ISO_H,
                dungeon.CHEST_SCALE), -7.8)
        and is_equal_approx(dungeon._iso_obj_off(
                dungeon.ANIM_PROP_ISO_H["torch"], dungeon.TORCH_SCALE),
            -11.3))
    check("TileSet 32x16, слой ужат ISO_TEX_SCALE",
        ground.tile_set.tile_size == Vector2i(32, 16)
        and ground.scale.is_equal_approx(Vector2(dungeon.ISO_TEX_SCALE,
            dungeon.ISO_TEX_SCALE)))
    # реестр стен заполнен, у каждой координаты есть призрачная альтернатива
    check("реестр стен _wall_cells заполнен (>= 300 клеток)",
        dungeon._wall_cells.size() >= 300)
    var atlas: TileSetAtlasSource = ground.tile_set.get_source(
        dungeon._wall_source_id) as TileSetAtlasSource
    var ghost_ok := true
    var ghost_seen := {}
    for cell: Vector2i in dungeon._wall_cells:
        var coords: Vector2i = dungeon._wall_cells[cell]
        if ghost_seen.has(coords):
            continue
        ghost_seen[coords] = true
        for rung in range(1, dungeon.GHOST_RUNG_ALPHA.size()):
            if not atlas.has_alternative_tile(coords, rung):
                ghost_ok = false
                continue
            var gd: TileData = atlas.get_tile_data(coords, rung)
            if gd.texture_origin != dungeon.ISO_WALL_ORIGIN \
                    or gd.get_collision_polygon_points(0, 0).size() != 4 \
                    or absf(gd.modulate.a \
                        - dungeon.GHOST_RUNG_ALPHA[rung]) > 0.01:
                ghost_ok = false
    check("у всех стен есть все ступени призрака (origin+коллизия+альфа)",
        ghost_ok)

    # ================= 3. полупрозрачность ближних стен =================
    # ищем клетку пола, ЗА которой (южнее: смещения GHOST_OFFSETS) есть стена
    var player: CharacterBody2D = dungeon.player
    var spot := Vector2i(-1, -1)
    var far := Vector2i(-1, -1)
    var expected := {}
    for y in range(2, DungeonBestiary.MAP_H - 6):
        for x in range(2, DungeonBestiary.MAP_W - 6):
            if DungeonBestiary.SOLID.contains(
                    String(dungeon._grid[y][x])):
                continue
            var walls := {}
            for off: Vector2i in dungeon.GHOST_OFFSETS:
                var w := Vector2i(x, y) + off
                if w.x < DungeonBestiary.MAP_W \
                        and w.y < DungeonBestiary.MAP_H:
                    # РАБОТА НАД ОШИБКАМИ (п.3/5): лестницы «<>» — ТВЁРДЫЕ,
                    # но НЕ стены-блоки (призраком не гаснут) — не считаем
                    var wch := String(dungeon._grid[w.y][w.x])
                    if DungeonBestiary.SOLID.contains(wch) \
                            and wch != "<" and wch != ">":
                        walls[w] = true
            if not walls.is_empty():
                spot = Vector2i(x, y)
                expected = walls
                break
        if spot.x >= 0:
            break
    check("найдена позиция героя за стенами-перекрытиями", spot.x >= 0)
    if spot.x >= 0:
        player.position = dungeon.iso_pos(Vector2(spot)) + Vector2(0, 2)
        player.velocity = Vector2.ZERO
        dungeon._update_wall_ghosts(true)
        var ghosted := 0
        for w: Vector2i in expected:
            if dungeon._ghost_cells.has(w):
                var alt: int = ground.get_cell_alternative_tile(w)
                var coords_now: Vector2i = ground.get_cell_atlas_coords(w)
                var coords0: Vector2i = dungeon._wall_cells.get(w,
                        Vector2i(-1, -1))
                # ШАГ 44: верхняя ступень — CUTAWAY (cut-копия координат,
                # альтернатива 0); остальные — альфа-альтернатива >= 1
                if alt >= 1 or (dungeon._wall_cut_off > 0 \
                        and coords0.y >= 0 \
                        and coords_now.y == coords0.y + dungeon._wall_cut_off):
                    ghosted += 1
        check("стены за героем гаснут (cutaway-срез или альфа-ступень)",
            ghosted == expected.size())
        check("призрачные стены — своя координата или её cut-копия",
            ghost_coords_kept(dungeon, ground, expected))
        # уходим далеко — стены возвращаются в непрозрачное состояние
        for y2 in range(2, DungeonBestiary.MAP_H - 2):
            for x2 in range(2, DungeonBestiary.MAP_W - 2):
                var clear := true
                for off2: Vector2i in dungeon.GHOST_OFFSETS:
                    var w2 := Vector2i(x2, y2) + off2
                    if w2.x < DungeonBestiary.MAP_W \
                            and w2.y < DungeonBestiary.MAP_H:
                        # лестницы «<>» — твёрдые, но НЕ блоки-стены
                        var wch2 := String(dungeon._grid[w2.y][w2.x])
                        if DungeonBestiary.SOLID.contains(wch2) \
                                and wch2 != "<" and wch2 != ">":
                            clear = false
                            break
                if clear and not DungeonBestiary.SOLID.contains(
                        String(dungeon._grid[y2][x2])):
                    far = Vector2i(x2, y2)
                    break
            if far.x >= 0:
                break
        check("найдена дальняя открытая позиция без стен-перекрытий",
            far.x >= 0)
        if far.x >= 0:
            player.position = dungeon.iso_pos(Vector2(far)) + Vector2(0, 2)
            dungeon._update_wall_ghosts(true)
            var still := 0
            for w: Vector2i in expected:
                if dungeon._ghost_cells.has(w):
                    still += 1
            check("дальше от стен призрачность СБРАСЫВАЕТСЯ", still == 0)

    # ---- враги тоже гасят стены: ставим врага за стеной вручную
    var foe_ghost_ok := false
    if spot.x >= 0 and dungeon._foes.size() > 0:
        var foe: Dictionary = dungeon._foes[0]
        var fnode: Node2D = foe["node"]
        fnode.position = dungeon.iso_pos(Vector2(spot)) + Vector2(0, 2)
        if far.x >= 0:
            player.position = dungeon.iso_pos(Vector2(far)) + Vector2(0, 2)
        dungeon._update_wall_ghosts(true)
        foe_ghost_ok = dungeon._ghost_cells.size() > 0
    check("враг за стеной ТОЖЕ гасит её (не только герой)", foe_ghost_ok)

    # ---- дверь: призрачная запись + гашение спрайта (механика)
    var door_ok := true
    if dungeon._doors.is_empty():
        var spr := Sprite2D.new()
        spr.texture = load("res://assets/sprites/props/door_iso.png")
        var rec := {"tile": Vector2i(-1, -1), "pos": Vector2.ZERO,
            "node": Node2D.new(), "sprite": spr, "opened": false}
        dungeon._doors.append(rec)
        door_ok = false   # на этаже нет дверей — проверяем только стенд
    else:
        var rec0: Dictionary = dungeon._doors[0]
        # ШАГ 48: спрайт-окно 3D-двери появляется после калибровки слотов
        # диорамы (rects_ready) — дожидаемся его перед замером альфы
        var spr0: Sprite2D = rec0["sprite"]
        for k in range(60):
            if spr0 != null and is_instance_valid(spr0):
                break
            await get_tree().physics_frame
            spr0 = rec0["sprite"]
        # РАБОТА НАД ОШИБКАМИ (п.1): устья сужены — герой становится на
        # СВОБОДНОГО соседа двери (дверь-клетка входит в GHOST_OFFSETS
        # от любой соседней клетки): ищем открытого соседа
        var dtile: Vector2i = rec0["tile"]
        var behind := Vector2i(-1, -1)
        for cand in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 1),
                Vector2i(1, 0), Vector2i(-1, -1), Vector2i(1, -1),
                Vector2i(-1, 1), Vector2i(1, 1)]:
            var c: Vector2i = dtile + cand
            if c.x < 1 or c.y < 1 or c.x >= DungeonBestiary.MAP_W - 1 \
                    or c.y >= DungeonBestiary.MAP_H - 1:
                continue
            if not DungeonBestiary.SOLID.contains(
                    String(dungeon._grid[c.y][c.x])):
                behind = c
                break
        if spr0 != null and is_instance_valid(spr0) and behind.x >= 1:
            player.position = dungeon.iso_pos(Vector2(behind)) \
                    + Vector2(0, 2)
            player.velocity = Vector2.ZERO
            dungeon._update_wall_ghosts(true)
            var was := spr0.modulate.a < 0.9
            if far.x >= 0:
                player.position = dungeon.iso_pos(Vector2(far)) + Vector2(0, 2)
            dungeon._update_wall_ghosts(true)
            door_ok = was and spr0.modulate.a > 0.9
        else:
            door_ok = false
    check("дверь гаснет за героем и возвращает альфу", door_ok)

    # ================= 4. коллизия не страдает =================
    # герой упирается в обычную стену и в призрачную (альтернатива 1)
    var wall_probe := Vector2i(-1, -1)
    for y in range(2, DungeonBestiary.MAP_H - 2):
        for x in range(2, DungeonBestiary.MAP_W - 2):
            if DungeonBestiary.SOLID.contains(String(dungeon._grid[y][x])) \
                    and not DungeonBestiary.SOLID.contains(
                        String(dungeon._grid[y + 1][x])):
                wall_probe = Vector2i(x, y)
                break
        if wall_probe.x >= 0:
            break
    check("найдена стена с полом южнее", wall_probe.x >= 0)
    if wall_probe.x >= 0:
        var wpos: Vector2 = dungeon.iso_pos(Vector2(wall_probe))
        # игрок: круг r=5 со смещением (0,3); нижняя вершина ромба стены —
        # (wpos.x, wpos.y+4): упор при position.y >= wpos.y + 4 + 5 - 3
        var floor_stop := wpos.y + 6.0
        player.position = wpos + Vector2(0, 14)
        player.velocity = Vector2.ZERO
        await get_tree().physics_frame
        for i in range(30):
            player.velocity = Vector2(0, -260)
            player.move_and_slide()
            await get_tree().physics_frame
        check("обычная стена БЛОКИРУЕТ героя",
            player.position.y >= floor_stop - 0.6)
        # призрачная стена: та же клетка с альтернативой 1
        dungeon._set_wall_ghost(wall_probe, true)
        player.position = wpos + Vector2(0, 14)
        await get_tree().physics_frame
        for i in range(30):
            player.velocity = Vector2(0, -260)
            player.move_and_slide()
            await get_tree().physics_frame
        check("ПРИЗРАЧНАЯ стена тоже блокирует (коллизия альтернативы)",
            player.position.y >= floor_stop - 0.6)
        dungeon._set_wall_ghost(wall_probe, false)
    var chest_free := true
    for chest in dungeon._chests:
        for ch in (chest["node"] as Node2D).get_children():
            if ch is StaticBody2D:
                chest_free = false
    check("сундуки по-прежнему проходимы", chest_free)
    check("герой жив и стоит на полу после всех телепортов",
        player != null and not dungeon._tile_is_solid(player.position))

    print("ПРОВАЛОВ: %d" % failures)
    get_tree().quit(1 if failures > 0 else 0)

func ghost_coords_kept(dungeon: Node2D, ground: TileMapLayer,
        walls: Dictionary) -> bool:
    # ШАГ 44 (cutaway): гаснущая стена — ЛИБО исходная координата
    # (альфа-ступени), ЛИБО её cut-копия из второй половины атласа
    for w: Vector2i in walls:
        var coords: Vector2i = dungeon._wall_cells.get(w, Vector2i(-1, -1))
        var now: Vector2i = ground.get_cell_atlas_coords(w)
        if now != coords \
                and now != Vector2i(coords.x, coords.y + dungeon._wall_cut_off):
            return false
    return true
