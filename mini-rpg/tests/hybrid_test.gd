extends Node

var failures := 0
var d: Node2D

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func frames(n: int) -> void:
    for i in range(n):
        await get_tree().physics_frame

func click(pos: Vector2, pressed := true, shift := false) -> void:
    var ev := InputEventMouseButton.new()
    ev.button_index = MOUSE_BUTTON_LEFT
    ev.pressed = pressed
    ev.shift_pressed = shift
    ev.position = d._walk_view.get_canvas_transform() * (d._world.global_transform * pos)
    d._on_walk_click(ev)

func mouse_button(button: int, pressed: bool) -> void:
    var ev := InputEventMouseButton.new()
    ev.button_index = button
    ev.button_mask = MOUSE_BUTTON_MASK_MIDDLE if pressed and button == MOUSE_BUTTON_MIDDLE else 0
    ev.pressed = pressed
    d._input(ev)

func mouse_motion(relative: Vector2) -> void:
    var ev := InputEventMouseMotion.new()
    ev.relative = relative
    ev.button_mask = MOUSE_BUTTON_MASK_MIDDLE if d._cam_drag else 0
    d._input(ev)

func floor_target(min_dist := 70.0, max_dist := 220.0) -> Vector2:
    for i in range(1000):
        var p: Vector2 = d.player.position + Vector2.from_angle(randf() * TAU) * randf_range(min_dist, max_dist)
        if HeroNav.hero_clear(d, p) \
                and d._foe_click_at(p).is_empty() \
                and d._interactive_click_at(p).is_empty() \
                and not HeroNav.find_path(d, d.player.position, p).is_empty():
            return p
    return Vector2.INF

func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(7123)
    d = (load("res://scenes/dungeon/dungeon.tscn") as PackedScene).instantiate()
    add_child(d)
    await frames(3)
    for f in d._foes:
        f["stun_until"] = Time.get_ticks_msec() + 1000000
        f["aggro"] = false
        f["sees_now"] = false

    var target := floor_target()
    check("Найдена достижимая точка пола", target.is_finite())
    if target.is_finite():
        click(target)
        click(target, false)
        check("Короткий клик создаёт маршрут", d._cmd_mode == "move")
        var arrived := false
        var saw_walk := false
        for i in range(420):
            await frames(1)
            var hero_doll := d._player_sprite as CharDoll
            saw_walk = saw_walk or (hero_doll != null and hero_doll._anim == "walk")
            if d.player.position.distance_to(target) <= 8.0:
                arrived = true
                break
        if not arrived:
            print("DBG move target=", target, " hero=", d.player.position,
                " mode=", d._cmd_mode, " path=", d._cmd_path,
                " stuck=", d._cmd_stuck_cycles, " solid=", d._tile_is_solid(d.player.position))
            for i in range(d.player.get_slide_collision_count()):
                var collision: KinematicCollision2D = d.player.get_slide_collision(i)
                print("DBG collision=", collision.get_collider(), " at=", collision.get_position(), " normal=", collision.get_normal())
        check("Герой дошёл до точки клика", arrived)
        check("Click-to-move использует walk-анимацию", saw_walk)
        await frames(15)
        check("После прибытия герой остановился", d.player.velocity.length() < 0.1 and d._cmd_mode.is_empty())
        var idle_doll := d._player_sprite as CharDoll
        check("После остановки восстанавливается idle", idle_doll == null or idle_doll._anim == "idle")

    target = floor_target(100.0)
    if target.is_finite():
        click(target)
        click(target, false)
        await frames(2)
        Input.action_press("move_right")
        await frames(2)
        check("WASD немедленно отменяет маршрут", d._cmd_mode.is_empty() and d._wasd_active)
        var expected: Vector2 = d._screen_dir_to_world(Vector2.RIGHT)
        check("WASD направлен относительно камеры", d.player.velocity.normalized().dot(expected) > 0.99)
        Input.action_release("move_right")
        await frames(3)
        check("После WASD старый маршрут не восстанавливается", d._cmd_mode.is_empty() and d.player.velocity.length() < 0.1)
        click(target)
        click(target, false)
        check("Новый клик после WASD задаёт команду", d._cmd_mode == "move")
        HeroNav.reset(d)

    target = floor_target(80.0)
    if target.is_finite():
        click(target)
        await frames(30)
        click(target, false)
        var stop_pos: Vector2 = d.player.position
        await frames(12)
        check("Отпускание после удержания останавливает героя", d._cmd_mode.is_empty() and d.player.position.distance_to(stop_pos) < 2.0)

    var doll := d._player_sprite as CharDoll
    if doll != null:
        doll.set_aiming(false)
        var yaw: float = doll._yaw_to
        d._aim_override = d.player.position + Vector2(100, -60)
        d._aim_window = 0.0
        d._update_aim()
        check("В покое курсор не вращает героя", not doll._aiming and is_equal_approx(doll._yaw_to, yaw))
        d._aim_override = Vector2.INF

    target = floor_target(50.0, 100.0)
    if target.is_finite():
        d._strike_cd = 0.0
        click(target, true, true)
        click(target, false, true)
        check("Shift+ЛКМ атакует без команды движения", d._cmd_mode.is_empty() and d._strike_cd > 0.0)
        await frames(40)
        var attack_doll := d._player_sprite as CharDoll
        check("Атака не зависает в активном состоянии", attack_doll == null or attack_doll._anim != "attack")

    target = floor_target(80.0)
    if target.is_finite():
        click(target)
        click(target, false)
        d._inventory_ui.open()
        await frames(3)
        check("Открытие UI сбрасывает маршрут и скорость", d._cmd_mode.is_empty() and d.player.velocity.length() < 0.1)
        d._inventory_ui.close()
        await frames(2)

    var foe: Dictionary = {}
    for f in d._foes:
        if not bool(f.get("dead", false)) and not bool(f.get("boss", false)):
            foe = f
            break
    target = floor_target(100.0, 180.0)
    if not foe.is_empty() and target.is_finite():
        var fnode := foe["node"] as Node2D
        fnode.position = target
        foe["home"] = target
        var hp_before := int(foe["hp"])
        click(target)
        click(target, false)
        check("Клик по врагу запускает преследование", d._cmd_mode == "foe")
        for i in range(600):
            await frames(1)
            if int(foe["hp"]) < hp_before:
                break
        check("Герой подошёл и атаковал выбранного врага", int(foe["hp"]) < hp_before)
        HeroNav.reset(d)

    HeroNav.reset(d)
    d._aim_override = Vector2.INF
    await frames(3)
    var hero_before: Vector2 = d.player.position
    var yaw_before: float = d._cam_yaw
    var zoom_before: Vector2 = d._camera.zoom
    var doll_yaw_before := 0.0
    if doll != null:
        doll.set_aiming(false)
        doll._moving_t = 0.0
        doll_yaw_before = doll._yaw_to
    mouse_button(MOUSE_BUTTON_MIDDLE, true)
    mouse_motion(Vector2(0, 120))
    await frames(2)
    check("Вертикальный тяг колесика не меняет pitch/yaw/zoom",
        is_equal_approx(d._cam_yaw, yaw_before)
        and d._camera.rotation == 0.0 and d._world.skew == 0.0
        and d._camera.zoom == zoom_before)
    check("Средняя кнопка не создаёт игровую команду", d._cmd_mode.is_empty())
    mouse_motion(Vector2(75, 0))
    await frames(2)
    check("Горизонтальный тяг сразу вращает только азимут",
        is_equal_approx(d._cam_yaw, yaw_before + 75.0 * d.CAM_ROT_SENS)
        and is_equal_approx(d._cam_yaw_to, d._cam_yaw))
    check("Orbit не двигает героя и не вращает его модель",
        d.player.position.distance_to(hero_before) < 0.01
        and (doll == null or is_equal_approx(doll._yaw_to, doll_yaw_before)))
    mouse_button(MOUSE_BUTTON_MIDDLE, false)
    var yaw_released: float = d._cam_yaw
    mouse_motion(Vector2(100, 40))
    await frames(3)
    check("После отпускания колесика нет инерции и доворота",
        d._cam_drag == false and is_equal_approx(d._cam_yaw, yaw_released))
    mouse_button(MOUSE_BUTTON_MIDDLE, true)
    var full_start: float = d._cam_yaw
    var monotonic := true
    for i in range(20):
        var previous: float = d._cam_yaw
        mouse_motion(Vector2(75, 0))
        monotonic = monotonic and d._cam_yaw > previous
    await frames(2)
    check("Камера проходит полный оборот 360 без смены направления",
        monotonic and d._cam_yaw - full_start >= TAU)
    check("Полный оборот не наклоняет и не переворачивает изображение",
        d._camera.rotation == 0.0 and d._world.skew == 0.0
        and d._world.scale == Vector2.ONE)
    mouse_button(MOUSE_BUTTON_MIDDLE, false)
    d.notification(NOTIFICATION_WM_WINDOW_FOCUS_OUT)
    mouse_motion(Vector2(80, 0))
    check("Потеря фокуса сбрасывает зажатие колесика", not d._cam_drag)

    for yaw in [0.0, PI * 0.5, PI, -PI * 0.5]:
        d._cam_yaw = yaw
        d._cam_yaw_to = yaw
        await frames(2)
        var got: Vector2 = HeroNav._wasd_dir(d, Vector2.UP)
        check("W остаётся экранным вверх при yaw %.2f" % yaw,
            got.distance_to(Vector2.UP.rotated(-yaw)) < 0.001)
        var probe := hero_before + Vector2(37, 19)
        var screen: Vector2 = d._walk_view.get_canvas_transform() * (d._world.global_transform * probe)
        check("Экранные координаты курсора обратимы при yaw %.2f" % yaw,
            d._walk_pos_to_world(screen).distance_to(probe) < 0.01)
    target = floor_target(70.0)
    if target.is_finite():
        click(target)
        click(target, false)
        check("Клик по полу работает после нескольких поворотов", d._cmd_mode == "move")
        HeroNav.reset(d)
    if not foe.is_empty():
        await frames(8)
        click((foe["node"] as Node2D).position)
        click((foe["node"] as Node2D).position, false)
        check("Клик выбирает врага под повёрнутой камерой", d._cmd_mode == "foe")
        HeroNav.reset(d)
    var down_target: Vector2 = d._stairs_down.get("pos", Vector2.INF)
    if down_target.is_finite():
        var down_tile: Vector2i = d._level_info["down"]
        var approach := Vector2.INF
        for dy in range(-4, 5):
            for dx in range(-4, 5):
                var tile := down_tile + Vector2i(dx, dy)
                if not FoeNav.walkable(d, tile):
                    continue
                var p := FoeNav.tile_center(d, tile)
                if p.distance_to(down_target) > 36.0 \
                        and not HeroNav.find_path(d, p, down_target).is_empty():
                    approach = p
                    break
            if approach.is_finite():
                break
        check("У лестницы есть достижимая точка подхода", approach.is_finite())
        if approach.is_finite():
            d.player.position = approach
        await frames(8)
        click(down_target)
        click(down_target, false)
        check("Клик по лестнице работает под повёрнутой камерой",
            d._cmd_mode == "use" or d._floor_num > 1)
        HeroNav.reset(d)

    d.queue_free()
    await frames(2)
    print("HYBRID TEST: ПРОВАЛОВ: %d" % failures)
    get_tree().quit(1 if failures > 0 else 0)
