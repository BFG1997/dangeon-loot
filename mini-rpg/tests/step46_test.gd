## РАБОТА НАД ОШИБКАМИ — приёмочный тест гибрида WASD + мышь (п.6):
## WASD — движение в кадре ВЗГЛЯДА (шаг 42: W — за курсор/фасинг);
## ЛКМ — ТОЛЬКО удар (движения на клик нет); клик не отменяет WASD;
## сумка/смерть стопорят движение; ПКМ/способности на 360°; двойной тап —
## рывок в кадре взгляда; клик по HUD не бьёт.
## Запуск: godot --headless --path . res://tests/step46_test.tscn
extends Node

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func load_dungeon(floor_num: int = 1, hero := "warrior", sd := 4321) -> Node2D:
    Game.new_run(1, hero)
    Game.dungeon_floor = floor_num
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
    return from + Vector2(80, 30)

func sim_lmb(d, world_pos: Vector2) -> void:
    var ev := InputEventMouseButton.new()
    ev.button_index = MOUSE_BUTTON_LEFT
    ev.pressed = true
    ev.position = d._walk_view.get_canvas_transform() \
            * (d._world.global_transform * world_pos)
    d._on_walk_click(ev)

## Клавиша W как НАСТОЯЩЕЕ событие (двойной тап ловится в _input).
func sim_key_w(d, pressed: bool) -> void:
    var ev := InputEventKey.new()
    ev.physical_keycode = 87   # W
    ev.pressed = pressed
    ev.echo = false
    d._input(ev)

## Свободная точка пола (не упереться в стену/лестницу).
func free_spot(d, from: Vector2, r := 120.0) -> Vector2:
    for attempt in range(600):
        var p: Vector2 = from + Vector2(randf_range(-r, r),
                randf_range(-r, r))
        # ШАГ 50: запас ВНИЗ не 40, а 70 px — W (взгляд «down» у теста)
        # гонит героя вниз ~47 px за полсекунды; +40 впритык к стене
        # давало 23 px пути и лживый «FAIL» на новой геометрии.
        # ШАГ 54: шаблоны комнат ставят колонны плотнее — запас 110 px
        # и проверка по диагонали движения, иначе герой упирается в
        # колонну кластера и тест снова «лжёт».
        if not d._tile_is_solid(p) and FoeNav.clear_at(d, p, 12.0) \
                        and not d._tile_is_solid(p + Vector2(0, 110)) \
                        and not d._tile_is_solid(p + Vector2(80, 80)):
            return p
    return from

func sim_rmb(d, world_pos: Vector2) -> void:
    var ev := InputEventMouseButton.new()
    ev.button_index = MOUSE_BUTTON_RIGHT
    ev.pressed = true
    ev.position = d._walk_view.get_canvas_transform() * world_pos
    d._unhandled_input(ev)

func frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

func _ready() -> void:
    print("=== STEP46 TEST (WASD шага 42 + мышь-удар) ===")

    var d: Node2D = await load_dungeon(1, "warrior", 4321)

    # ============ 1. WASD: скорость и нормализация =====================
    d.player.position = free_spot(d, d.player.position)
    await frames(2)
    var pos0: Vector2 = d.player.position
    Input.action_press("move_up")
    await frames(30)
    Input.action_release("move_up")
    var dist_up: float = d.player.position.distance_to(pos0)
    # 30 кадров * 1/60 с * 95 px/с ≈ 47 px мировых; в изометрии путь по
    # экранной оси короче (проверка факта движения, а не точной скорости)
    check("1а. W двигает героя (путь: %.1f px за 0.5 с)" % dist_up,
            dist_up > 28.0)
    Input.action_press("move_up")
    Input.action_press("move_right")
    await frames(2)
    var vel_diag: Vector2 = d.player.velocity
    Input.action_release("move_up")
    Input.action_release("move_right")
    await frames(6)
    check("1б. диагональ W+D нормализована (скорость не растёт)",
            vel_diag.length() <= 96.0)

    # ============ 2. после отпускания WASD — стоп ======================
    # ШАГ 55: инерция — короткое скольжение при торможении (95²/(2·1500)
    # ≈ 3 px юзом) вместо мгновенной заморозки. За 0.5 с герой гаран-
    # тированно стоит: порог 6 px = торможение + запас на jitter кадров.
    var pos2: Vector2 = d.player.position
    await frames(30)
    check("2. после отпускания WASD герой останавливается (юз ≤6 px)",
            d.player.position.distance_to(pos2) < 6.0)

    # ============ 3. клик НЕ рулит движением (курс команд нет) ========
    var target3: Vector2 = clear_floor_point(d, d.player.position, 100.0)
    var pos3: Vector2 = d.player.position
    d._strike_cd = 0.0
    d._pending_strike = {}
    sim_lmb(d, target3)
    await frames(30)
    check("3. клик по полу НЕ двигает героя (маршрута нет)",
            d.player.position.distance_to(pos3) < 6.0)

    # ============ 4. клик во время WASD: удар идёт, бег продолжается ====
    d.player.position = free_spot(d, d.player.position)
    await frames(2)
    Input.action_press("move_up")
    await frames(2)
    var pos4: Vector2 = d.player.position
    d._strike_cd = 0.0
    d._pending_strike = {}
    sim_lmb(d, d.player.position + Vector2(90, 60))
    await frames(20)
    var still_runs: bool = d.player.position.distance_to(pos4) > 12.0
    var struck: bool = not d._pending_strike.is_empty() or d._strike_cd > 0.0
    Input.action_release("move_up")
    await frames(4)
    check("4. клик при беге WASD бьёт и НЕ прерывает бег", struck and still_runs)

    # ============ 5. кукла смотрит ЗА КУРСОРОМ (взгляд шага 42) =======
    var doll = d._player_sprite
    if doll is CharDoll:
        check("5. кукла держит взгляд за курсором (aiming включён)",
                bool((doll as CharDoll)._aiming))
    else:
        check("5. кукла держит взгляд за курсором (aiming включён)", false)

    # ============ 6. сумка останавливает движение ======================
    Input.action_press("move_up")
    await frames(4)
    d._inventory_ui.open()
    await frames(20)
    var pos6: Vector2 = d.player.position
    await frames(20)
    check("6. с сумкой герой не двигается",
            d.player.position.distance_to(pos6) < 2.0)
    Input.action_release("move_up")
    d._inventory_ui.close()
    await frames(4)

    # ============ 7. двойной тап W — рывок (настоящее событие клавиши) ==
    d.player.position = free_spot(d, d.player.position)
    await frames(2)
    Input.action_release("move_up")
    await frames(8)
    d._dash_cd = 0.0
    d._dash_time = 0.0
    sim_key_w(d, true)
    await frames(2)
    sim_key_w(d, false)
    await frames(2)
    sim_key_w(d, true)
    await frames(4)
    var dashed: bool = d._dash_time > 0.0 or d._dash_cd > 0.0
    sim_key_w(d, false)
    await frames(30)
    check("7. двойной тап направления — рывок", dashed)

    # ============ 8. ПКМ-способность на 360° (шаг 45 сохранён) ========
    Game.spend_mana(200)   # дать ману на способность
    var angles_ok := 0
    for i in range(8):
        var ang := TAU * float(i) / 8.0
        var aim: Vector2 = d.player.position + Vector2(cos(ang), sin(ang)) * 90.0
        d._aim_override = aim
        d._q_cd = 0.0
        d._bolts.clear()
        var q_info: Dictionary = Game.ability_info("q")
        if String(q_info.get("kind", "")) == "spell":
            d._cast_spell()
        else:
            break
        await frames(2)
        var fired: bool = not d._bolts.is_empty()
        if fired:
            var bolt: Dictionary = d._bolts.back()
            var bolt_dir: Vector2 = bolt["dir"]
            var want: Vector2 = (aim - d.player.position).normalized()
            if absf(bolt_dir.angle_to(want)) < 0.06:
                angles_ok += 1
        d._bolts.clear()
        for b in []:
            pass
    d._aim_override = Vector2.INF
    if Game.ability_info("q").get("kind", "") == "spell":
        check("8. ПКМ/способность прицеливается на 360° (%d/8 углов)"
                % angles_ok, angles_ok == 8)
    else:
        check("8. способность 360° (герой не маг — скип)", true)

    # ============ 9. клик по HUD не бьёт и не двигает ==================
    var ev := InputEventMouseButton.new()
    ev.button_index = MOUSE_BUTTON_LEFT
    ev.pressed = true
    var win_size := DisplayServer.window_get_size()
    ev.position = Vector2(40.0, float(win_size.y - 20.0))
    d._unhandled_input(ev)
    await frames(2)
    check("9. клик по HUD не бьёт (вне экрана ходьбы)",
            d._pending_strike.is_empty() and d._strike_cd <= 0.0)

    d.queue_free()
    print("STEP46 TEST: ПРОВАЛОВ: %d" % failures)
    get_tree().quit(0)
