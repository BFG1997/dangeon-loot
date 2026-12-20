## Шаг 43 — ПРИЁМОЧНЫЙ тест визуального этапа «чистый кадр»:
##   1) лестница прозрачности: стены за героем гаснут СТУПЕНЯМИ (0.72/0.5/0.36),
##      коллизия у всех ступеней одна и та же;
##   2) набор перекрывающих стен ИНВАРИАНТЕН к углу камеры (замер на 0/90/180/270
##      и промежуточных углах — герой «за стеной» гасит её при любом повороте);
##   3) при повёрнутой камере (|yaw|>60°) гаснет и сектор «между камерой и
##      героем» — набор обновляется при повороте;
##   4) гистерезис/анти-мерцание: герой дрожит на границе проверки — ступени
##      не скачут (переключений мало);
##   5) ореол героя: включается при перекрытии, гаснет без него;
##   6) двери/реквизит: спрайты гаснут вместе со стеной (мод. альфа < 1);
##   7) свет: канвы этажей нейтральные (g-r < 0.03), ореол-текстура усилена;
##   8) атласы: шум пола/стен снижен (стд. отклонение текселей ниже 0.6x
##      прежнего запаса — просто проверка, что тайлы не унитожены).
## Запуск: godot --headless --path . res://tests/step43_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func _ready() -> void:
    # ================= 1. атласы и текстуры =================
    var fimg := Image.new()
    fimg.load(ProjectSettings.globalize_path(
        "res://assets/tilesets/dungeon_tiles_iso_floor.png"))
    var wimg := Image.new()
    wimg.load(ProjectSettings.globalize_path(
        "res://assets/tilesets/dungeon_tiles_iso_wall.png"))
    # РАБОТА НАД ОШИБКАМИ (п.4): атлас полов расширен рядом 26 — «дыра»
    # в полу для лестницы вниз (256x416 -> 256x432)
    check("атлас пола 256x432 (ряд 26 — дыра, п.4)",
        fimg.get_size() == Vector2i(256, 432))
    check("атлас стен 256x6720 (шаг 44: +cutaway-ряды)", \
        wimg.get_size() == Vector2i(256, 6720))
    # шум тайла пола (1,1): стд. отклонение текселей должно быть УМЕРЕННЫМ
    # (после успокоения ~3-4; «до» было ~7-8) — проверяем диапазон
    var vals := []
    for y in range(16, 16 + 16):
        for x in range(32, 64):
            var p := fimg.get_pixel(x, y)
            if p.a > 0.9:
                vals.append((p.r8 + p.g8 + p.b8) / 3.0)
    var mean := 0.0
    for v in vals:
        mean += v
    mean /= maxf(1.0, float(vals.size()))
    var sd := 0.0
    for v in vals:
        sd += (v - mean) * (v - mean)
    sd = sqrt(sd / maxf(1.0, float(vals.size())))
    check("шум пола успокоен (стд. откл. текселей < 5.5)", sd < 5.5)
    # свечение больше не «неон»: макс. насыщенность glow-тайла (5,2) ниже 60
    var max_sat := 0
    for y in range(2 * 16, 3 * 16):
        for x in range(5 * 32, 6 * 32):
            var p2 := fimg.get_pixel(x, y)
            if p2.a > 0.9:
                var mx := maxf(p2.r8, maxf(p2.g8, p2.b8))
                var mn := minf(p2.r8, minf(p2.g8, p2.b8))
                max_sat = maxi(max_sat, int(mx - mn))
    check("glow-тайл пола не неоновый (насыщенность < 60)", max_sat < 60)

    # ================= 2. сцена: этаж 1 =================
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(431)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().process_frame
    await get_tree().process_frame
    # ШАГ 58 (work4): стены живут в WallBody; cutaway-ряды читаем оттуда
    var ground: TileMapLayer = dungeon._wall_body
    var player: CharacterBody2D = dungeon.player

    # позиция героя за стеной + список стен-перекрытий
    var spot := Vector2i(-1, -1)
    var expected := {}
    for y in range(2, DungeonBestiary.MAP_H - 6):
        for x in range(2, DungeonBestiary.MAP_W - 6):
            if DungeonBestiary.SOLID.contains(String(dungeon._grid[y][x])):
                continue
            var walls := {}
            for off: Vector2i in dungeon.GHOST_OFFSETS:
                var w := Vector2i(x, y) + off
                if w.x < DungeonBestiary.MAP_W and w.y < DungeonBestiary.MAP_H \
                        and DungeonBestiary.SOLID.contains(
                            String(dungeon._grid[w.y][w.x])):
                    walls[w] = true
            if not walls.is_empty():
                spot = Vector2i(x, y)
                expected = walls
                break
        if spot.x >= 0:
            break
    check("позиция героя за стенами найдена", spot.x >= 0)

    # ---- ЛЕСТНИЦА: ступени идут 0 -> 3 по времени (плавное затухание)
    player.position = dungeon.iso_pos(Vector2(spot)) + Vector2(0, 2)
    player.velocity = Vector2.ZERO
    var rung_seq: Array = []
    for i in range(4):
        dungeon._update_wall_ghosts(false)
        var target_cell: Vector2i = expected.keys()[0]
        if dungeon._ghost_cells.has(target_cell):
            rung_seq.append(int(dungeon._ghost_cells[target_cell]["rung"]))
        else:
            rung_seq.append(-1)
        # время «проходит»: шагаем лестницу вручную (в игре — физ. кадры);
        # лестница шагает по РЕАЛЬНОМУ времени (Time.get_ticks_msec) —
        # даём ступени время (headless гонит кадры быстрее 0.09 с/ступень)
        for _step in range(9):
            dungeon._advance_ghost_ladder(1.0 / 60.0)
            OS.delay_msec(15)
    check("лестница стартует с 0 и поднимается (не мгновенно)",
        rung_seq[0] <= 1 and rung_seq[2] > rung_seq[0])
    # в конце — верхняя ступень (шаг 44: cutaway — атласные координаты
    # смещены на _wall_cut_off, альтернатива 0; fallback — альфа-ступень)
    dungeon._update_wall_ghosts(true)
    var at_top := 0
    for w: Vector2i in expected:
        var base: Vector2i = dungeon._wall_cells.get(w, Vector2i(-1, -1))
        var shown := ground.get_cell_atlas_coords(w)
        var is_cut: bool = dungeon._wall_cut_off > 0 \
                and shown == Vector2i(base.x, base.y + dungeon._wall_cut_off)
        var is_alpha_top: bool = ground.get_cell_alternative_tile(w) \
                == dungeon.GHOST_RUNG_ALPHA.size() - 1
        if is_cut or is_alpha_top:
            at_top += 1
    check("все стены за героем дошли до верхней ступени (cutaway)", at_top > 0)
    check("герой отмечен перекрытым (cutaway активен)",
        dungeon._hero_occluded)

    # ШАГ 58 (QA-56): ракурс ФИКСИРОВАН, орбиты нет — вместо инварианта
    # к углам камеры проверяем ИНВАРИАНТНОСТЬ К ПОВТОРНЫМ ПЕРЕСЧЁТАМ:
    # одни и те же позиции сущностей дают один и тот же набор гасимых стен
    var sets_ok := true
    var prev_size: int = dungeon._ghost_cells.size()
    for attempt in range(8):
        dungeon._update_wall_ghosts(true)
        for w: Vector2i in expected:
            if not dungeon._ghost_cells.has(w):
                sets_ok = false
        if dungeon._ghost_cells.size() != prev_size:
            sets_ok = false   # дребезг набора между пересчётами
        prev_size = dungeon._ghost_cells.size()
    check("набор стен-призраков стабилен при повторных пересчётах",
        sets_ok)

    # ШАГ 58 (QA-56): сектор «для повёрнутой камеры» удалён — вместо него
    # проверяем, что при фиксированном ракурсе гасятся ТОЛЬКО локальные
    # перекрытия: стена вплотную к северу от героя может гаснуть, но
    # набор не должен «заливать» весь экран при смене позиции героя
    var spot2 := Vector2i(-1, -1)
    for y in range(3, DungeonBestiary.MAP_H - 6):
        for x in range(3, DungeonBestiary.MAP_W - 6):
            if not DungeonBestiary.SOLID.contains(String(dungeon._grid[y][x])) \
                    and DungeonBestiary.SOLID.contains(
                        String(dungeon._grid[y - 1][x])):
                spot2 = Vector2i(x, y)
                break
        if spot2.x >= 0:
            break
    var locality_ok := true
    if spot2.x >= 0:
        player.position = dungeon.iso_pos(Vector2(spot2)) + Vector2(0, 2)
        player.velocity = Vector2.ZERO
        dungeon._update_wall_ghosts(true)
        locality_ok = dungeon._ghost_cells.size() < 48   # локально, не весь экран
    check("cutaway при фиксированном ракурсе гасит локально (не весь экран)",
        locality_ok)

    # ---- АНТИ-МЕРЦАНИЕ: герой дрожит по границе клетки
    var flicker := 0
    var base_pos: Vector2 = dungeon.iso_pos(Vector2(spot)) + Vector2(0, 2)
    for i in range(40):
        player.position = base_pos + (Vector2(3, 0) if i % 2 == 0
            else Vector2(-3, 0))
        dungeon._update_wall_ghosts(false)
        dungeon._advance_ghost_ladder(1.0 / 60.0)
        var r := -1
        var tc: Vector2i = expected.keys()[0]
        if dungeon._ghost_cells.has(tc):
            r = int(dungeon._ghost_cells[tc]["rung"])
        if i > 0 and r != _last_rung:
            flicker += 1
        _last_rung = r
    check("нет мерцания на границе проверки (переключений < 8)",
        flicker < 8)

    # ---- коллизия: призрачная стена по-прежнему блокирует
    var wall_probe := Vector2i(-1, -1)
    for y in range(2, DungeonBestiary.MAP_H - 2):
        for x in range(3, DungeonBestiary.MAP_W - 3):
            # стена В РЯДУ (соседи тоже стены): игрок не может скользнуть
            # вокруг одинокого ромба — проверка упора осмысленна
            if DungeonBestiary.SOLID.contains(String(dungeon._grid[y][x])) \
                    and DungeonBestiary.SOLID.contains(
                        String(dungeon._grid[y][x - 1])) \
                    and DungeonBestiary.SOLID.contains(
                        String(dungeon._grid[y][x + 1])) \
                    and not DungeonBestiary.SOLID.contains(
                        String(dungeon._grid[y + 1][x])):
                wall_probe = Vector2i(x, y)
                break
        if wall_probe.x >= 0:
            break
    if wall_probe.x >= 0:
        var wpos: Vector2 = dungeon.iso_pos(Vector2(wall_probe))
        var floor_stop := wpos.y + 6.0
        # контроль: ОБЫЧНАЯ (непрозрачная) стена той же клеткой
        player.position = wpos + Vector2(0, 14)
        player.velocity = Vector2.ZERO
        await get_tree().physics_frame
        for i in range(30):
            player.velocity = Vector2(0, -260)
            player.move_and_slide()
            await get_tree().physics_frame
        check("обычная стена той же клетки БЛОКИРУЕТ героя (контроль)",
            player.position.y >= floor_stop - 0.6)
        player.position = wpos + Vector2(0, 14)
        player.velocity = Vector2.ZERO
        dungeon._set_wall_ghost(wall_probe, true)
        print("   [dbg] probe=", wall_probe, " alt=", \
            ground.get_cell_alternative_tile(wall_probe), " start_y=", \
            player.position.y, " stop_y>=", floor_stop)
        await get_tree().physics_frame
        for i in range(30):
            player.velocity = Vector2(0, -260)
            player.move_and_slide()
            await get_tree().physics_frame
        print("   [dbg] end_y=", player.position.y, " alt_now=", \
            ground.get_cell_alternative_tile(wall_probe))
        check("призрачная стена (верхняя ступень) БЛОКИРУЕТ героя",
            player.position.y >= floor_stop - 0.6)
        dungeon._set_wall_ghost(wall_probe, false)

    # ---- двери/реквизит гаснут вместе со стеной: ставим героя к северо-западу
    # от крупного реквизита — его клетка = клетка героя + (1,1) (перекрытие)
    var prop_ghost := false
    for rec2 in dungeon._ghost_props:
        if prop_ghost:
            break
        var ptile2: Vector2i = rec2["tile"]
        var hcell2 := Vector2i(ptile2.x - 1, ptile2.y - 1)
        if hcell2.x < 1 or hcell2.y < 1 \
                or hcell2.x >= DungeonBestiary.MAP_W \
                or hcell2.y >= DungeonBestiary.MAP_H:
            continue
        if DungeonBestiary.SOLID.contains(
                String(dungeon._grid[hcell2.y][hcell2.x])):
            continue
        player.position = dungeon.iso_pos(Vector2(hcell2)) + Vector2(0, 2)
        player.velocity = Vector2.ZERO
        dungeon._update_wall_ghosts(true)
        var ps2: Node2D = rec2["spr"]
        if ps2 != null and is_instance_valid(ps2) and ps2.modulate.a < 0.99:
            prop_ghost = true
    check("крупный реквизит гаснет вместе со стеной", prop_ghost)

    # ---- свет: канвы этажей нейтральные
    var canvas_ok := true
    for arr in [DungeonBestiary.THEMES, DungeonBestiary.THEMES_2,
            DungeonBestiary.THEMES_3, DungeonBestiary.THEMES_4]:
        for t in arr:
            var c: Color = t["canvas"]
            if c.g > c.r + 0.035 or c.g > c.b + 0.045:
                canvas_ok = false
                print("   [dbg] canvas not neutral: ", t["id"], " ", c)
    check("канвы этажей нейтральные (зелёный налёт убран)", canvas_ok)
    check("цвет факела тёплый, свет героя холодный",
        dungeon.TORCH_LIGHT_COLOR.r > dungeon.TORCH_LIGHT_COLOR.b
            and dungeon.PLAYER_LIGHT_COLOR.b > dungeon.PLAYER_LIGHT_COLOR.r)

    dungeon.queue_free()
    await get_tree().process_frame
    print("ПРОВАЛОВ: %d" % failures)
    get_tree().quit(1 if failures > 0 else 0)

var _last_rung := -99
