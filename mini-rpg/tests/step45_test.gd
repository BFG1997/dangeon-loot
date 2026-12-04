## РАБОТА НАД ОШИБКАМИ — приёмочный тест мыши (п.6): ХОДЬБА НА КЛИК
## УБРАНА; ЛКМ осталась боевой: клик — ПОВОРОТ за курсором + УДАР в сторону
## клика, удержание — серии ударов; клик по интерактиву РЯДОМ — использовать,
## издалека — подсказка; клик по HUD не бьёт; WASD — как в шаге 42.
## Запуск: godot --headless --path . res://tests/step45_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func load_dungeon(floor_num: int = 1, hero := "warrior", sd := 4123) -> Node2D:
    Game.new_run(1, hero)
    Game.dungeon_floor = floor_num
    Game.current_dungeon = "dungeon_1"
    seed(sd)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
            as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().physics_frame
    await get_tree().physics_frame
    for pr in dungeon._interactives:
        var body: StaticBody2D = pr.get("body")
        if body != null and is_instance_valid(body):
            for sh in body.get_children():
                if sh is CollisionShape2D:
                    sh.set_deferred("disabled", true)
    return dungeon

func calm_foes(d) -> void:
    for f in d._foes:
        f["stun_until"] = Time.get_ticks_msec() + 1000000
        f["aggro"] = false
        f["sees_now"] = false

func any_foe(d) -> Dictionary:
    # ШАГ 50: генерация изменилась — берём врага, рядом с которым НЕТ
    # интерактива (дверь/сундук/лестница): клик по врагу «вплотную» к
    # интерактиву уходит в _use_near_or_hint, и проверка удара ложно
    # падает, хотя удар по «чистому» месту работает
    for f in d._foes:
        if bool(f.get("dead", false)) or bool(f.get("boss", false)):
            continue
        var n: Node2D = f["node"]
        if not is_instance_valid(n):
            continue
        if not d._point_on_interactive(n.position):
            return f
    for f in d._foes:
        if not bool(f.get("dead", false)) and not bool(f.get("boss", false)):
            return f
    return {}

## ШАГ 50: свободная точка РЯДОМ с целью С ЧИСТОЙ ЛИНИЕЙ удара
## (дистанция в хитбоксе, физика не выталкивает, стена не между).
## INF — рядом с целью такой точки нет (враг за стеной/дверью).
func near_free_strict(d, center: Vector2) -> Vector2:
    var offs := [Vector2(0, 26), Vector2(0, -26), Vector2(26, 0),
        Vector2(-26, 0), Vector2(18, 18), Vector2(-18, 18),
        Vector2(18, -18), Vector2(-18, -18)]
    for off in offs:
        var p: Vector2 = center + off
        if not d._tile_is_solid(p) and FoeNav.clear_at(d, p, 12.0) \
                and Combat.line_clear(d, p, center):
            return p
    return Vector2.INF

## «Чистая» точка пола: не стена, не враг, не интерактив.
func clear_floor_point(d, from: Vector2, min_d: float) -> Vector2:
    for attempt in range(600):
        var x := randf_range(40.0, float(DungeonBestiary.MAP_W) * 16.0)
        var y := randf_range(40.0, float(DungeonBestiary.MAP_H) * 16.0)
        var p := Vector2(x, y)
        if not d._tile_is_solid(p) and FoeNav.clear_at(d, p, 5.0) \
                        and p.distance_to(from) > min_d \
                        and d._foe_click_at(p).is_empty() \
                        and d._interactive_click_at(p).is_empty():
            return p
    return from + Vector2(60, 20)

## Полный путь реального клика (view = canvas * world_node * local).
func sim_lmb(d, world_pos: Vector2) -> void:
    var ev := InputEventMouseButton.new()
    ev.button_index = MOUSE_BUTTON_LEFT
    ev.pressed = true
    ev.position = d._walk_view.get_canvas_transform() \
            * (d._world.global_transform * world_pos)
    d._on_walk_click(ev)

func sim_lmb_release(d) -> void:
    var ev := InputEventMouseButton.new()
    ev.button_index = MOUSE_BUTTON_LEFT
    ev.pressed = false
    d._on_walk_click(ev)

func sim_lmb_at_root(d, root_pos: Vector2) -> void:
    var ev := InputEventMouseButton.new()
    ev.button_index = MOUSE_BUTTON_LEFT
    ev.pressed = true
    ev.position = root_pos
    d._unhandled_input(ev)

func frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

func _ready() -> void:
    print("=== STEP45 TEST (клик = поворот + удар, без ходьбы) ===")

    # ============ 1. клик по полу: ПОВОРОТ + УДАР, без движения ==========
    var d: Node2D = await load_dungeon(1, "warrior", 4123)
    calm_foes(d)
    d._cmd_mode = ""
    d.player.position = d.player.position
    var pos_before: Vector2 = d.player.position
    var target1: Vector2 = clear_floor_point(d, d.player.position, 120.0)
    # прицел теста: «куда смотрит курсор»
    d._aim_override = target1
    d._strike_cd = 0.0
    d._pending_strike = {}
    sim_lmb(d, target1)
    await frames(2)
    check("1а. клик по полу нанёс УДАР (замах пошёл)",
            not d._pending_strike.is_empty() or d._strike_cd > 0.0)
    var strike_dir: Vector2 = d._pending_strike.get("dir", Vector2.INF) \
            if not d._pending_strike.is_empty() else Vector2.INF
    if strike_dir.is_finite() and (target1 - d.player.position).length() > 1.0:
        var err := strike_dir.angle_to((target1 - d.player.position).normalized())
        check("1б. удар направлен в сторону клика (поворот за кликом)",
                absf(err) < 0.12)
    else:
        check("1б. удар направлен в сторону клика (поворот за кликом)", false)
    # герой НЕ двигается: ходьбы на клик нет
    var moved := false
    for i in range(60):
        await get_tree().physics_frame
        if d.player.position.distance_to(pos_before) > 6.0:
            moved = true
            break
    check("1в. ходьбы на клик НЕТ (герой остался на месте)", not moved)

    # ============ 2. удержание ЛКМ — серии ударов ======================
    d._strike_cd = 0.0
    var strikes_count := 0
    var held_cd_sum := 0
    sim_lmb(d, target1)
    for i in range(120):
        await get_tree().physics_frame
        if d._strike_cd > 0.0:
            strikes_count += 1
    sim_lmb_release(d)
    held_cd_sum = strikes_count
    check("2. удержание ЛКМ — СЕРИИ ударов (замахов: %d)" % held_cd_sum,
            held_cd_sum >= 2)

    # ============ 3. клик по врагу: удар в его сторону ==================
    # ШАГ 50: генерация этажей изменилась (двери) — берём врага, рядом с
    # которым есть СВОБОДНАЯ точка героя с чистой линией удара (враг может
    # стоять за стеной/дверью — клик бьёт «в стену», это честная механика)
    var foe := {}
    var spot := Vector2.INF
    for f in d._foes:
        if bool(f.get("dead", false)) or bool(f.get("boss", false)) \
                or bool(f.get("thrown", false)):
            continue
        var fn: Node2D = f["node"]
        if not is_instance_valid(fn):
            continue
        if d._point_on_interactive(fn.position):
            continue
        var cand := near_free_strict(d, fn.position)
        if cand.is_finite():
            foe = f
            spot = cand
            break
    if not foe.is_empty():
        var fnode: Node2D = foe["node"]
        var hp_before := int(foe["hp"])
        d.player.position = spot
        d._aim_override = fnode.position
        d._strike_cd = 0.0
        d._pending_strike = {}
        sim_lmb(d, fnode.position)
        await frames(20)   # активная фаза замаха (~0.15 с) + кадры
        check("3. клик по врагу бьёт его (хп упало: %d→%d)"
                % [hp_before, int(foe["hp"])], int(foe["hp"]) < hp_before)
        d._aim_override = Vector2.INF
    else:
        check("3. клик по врагу бьёт его", false)

    # ============ 4. клик по интерактиву РЯДОМ — использует ============
    # сундук: ставим рядом и кликаем
    var chest_rec: Dictionary = {}
    for c in d._chests:
        if not bool(c.get("opened", false)):
            chest_rec = c
            break
    if not chest_rec.is_empty():
        var cpos: Vector2 = chest_rec["pos"]
        d.player.position = cpos + Vector2(0, 18)
        sim_lmb(d, cpos)
        await frames(2)
        check("4а. клик по сундуку РЯДОМ открыл его",
                bool(chest_rec.get("opened", false)))
        # издалека — НЕ открылся (и НЕ подошёл: ходьбы на клик нет)
        var chest_far: Dictionary = {}
        for c in d._chests:
            if not bool(c.get("opened", false)):
                chest_far = c
                break
        if not chest_far.is_empty():
            var fpos: Vector2 = chest_far["pos"]
            d.player.position = fpos + Vector2(0, 220)
            var pos4: Vector2 = d.player.position
            sim_lmb(d, fpos)
            await frames(30)
            check("4б. клик по сундуку ИЗДАЛЕКА не открыл и не подвёл героя",
                    not bool(chest_far.get("opened", false))
                    and d.player.position.distance_to(pos4) < 6.0)
        else:
            check("4б. клик по сундуку ИЗДАЛЕКА не открыл и не подвёл героя", true)
    else:
        check("4а. клик по сундуку РЯДОМ открыл его", false)

    # ============ 5. лестница: клетка ТВЁРДАЯ, спавн рядом ==============
    var up_pos: Vector2 = d._stairs_up.get("pos", Vector2.INF)
    check("5а. клетка лестницы наверх ТВЁРДАЯ (сквозь не пройти)",
            d._tile_is_solid(up_pos) and not FoeNav.walkable(d,
                    FoeNav.tile_of(d, up_pos)))
    var down_pos: Vector2 = d._stairs_down.get("pos", Vector2.INF)
    check("5б. клетка лестницы вниз ТВЁРДАЯ (сквозь не пройти)",
            d._tile_is_solid(down_pos) and not FoeNav.walkable(d,
                    FoeNav.tile_of(d, down_pos)))
    # герой НЕ проходит сквозь лестницу физикой
    var start5: Vector2 = up_pos + Vector2(0, -26)
    d.player.position = start5
    var dir5: Vector2 = (up_pos - start5).normalized()
    for i in range(60):
        d.player.velocity = dir5 * 95.0
        d.player.move_and_slide()
        await get_tree().physics_frame
    d.player.velocity = Vector2.ZERO
    check("5в. герой ФИЗИЧЕСКИ не проходит сквозь лестницу наверх",
            d.player.position.distance_to(start5) < 34.0)
    # спавн героя — открытая клетка (не на лестнице)
    var spawn_t: Vector2i = FoeNav.tile_of(d, d.player.position)
    var lvl: Dictionary = d._level_info
    var spawn_cell: String = String(lvl["grid"][spawn_t.y][spawn_t.x]) \
            if lvl.has("grid") else "?"
    check("5г. спавн этажа — открытый пол (не на «<»)",
            lvl.has("spawn") and String(lvl["grid"][lvl["spawn"].y][lvl["spawn"].x]) != "<")

    # ============ 6. клик по лестнице РЯДОМ — переход ===================
    d.player.position = down_pos + Vector2(0, 18)
    var floor_before: int = d._floor_num
    sim_lmb(d, down_pos)
    await frames(8)
    check("6. клик по лестнице вниз РЯДОМ спускает на этаж (%d→%d)"
            % [floor_before, d._floor_num], d._floor_num == floor_before + 1)

    # ============ 7. E рядом с лестницей тоже работает ==================
    d.player.position = d._stairs_up.get("pos", d.player.position) + Vector2(0, 18)
    var floor_b7: int = d._floor_num
    d._use_nearest_stairs()
    await frames(8)
    check("7. E у лестницы поднимает на этаж (%d→%d)"
            % [floor_b7, d._floor_num], d._floor_num == floor_b7 - 1)

    # ============ 8. клик по HUD (вне экрана ходьбы) не бьёт ============
    d._strike_cd = 0.0
    d._pending_strike = {}
    var win_size := DisplayServer.window_get_size()
    sim_lmb_at_root(d, Vector2(50.0, float(win_size.y - 30.0)))
    await frames(2)
    check("8. клик по HUD (вне экрана ходьбы) не бьёт",
            d._pending_strike.is_empty() and d._strike_cd <= 0.0)

    # ============ 9. WASD работает (клик не рулит движением) ===========
    d.queue_free()
    await frames(2)
    var d9: Node2D = await load_dungeon(1, "warrior", 4125)
    calm_foes(d9)
    var pos9: Vector2 = d9.player.position
    Input.action_press("move_up")
    await frames(20)
    Input.action_release("move_up")
    await frames(4)
    var moved9: bool = d9.player.position.distance_to(pos9) > 10.0
    check("9. WASD двигает героя (клик-движения нет, клавиши живы)", moved9)
    d9.queue_free()

    print("STEP45 TEST: ПРОВАЛОВ: %d" % failures)
    get_tree().quit(0)

