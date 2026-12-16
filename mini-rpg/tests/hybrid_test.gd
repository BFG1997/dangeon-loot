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
    ev.button_mask = MOUSE_BUTTON_MASK_MIDDLE
    d._input(ev)

func fixed_view_ok() -> bool:
    var stage_cam := d._doll_stage._cam as Camera3D
    return d._camera.rotation == 0.0 and d._world.position == Vector2.ZERO \
        and d._world.rotation == 0.0 and d._world.skew == 0.0 \
        and d._world.scale == Vector2.ONE \
        and stage_cam.projection == Camera3D.PROJECTION_ORTHOGONAL \
        and stage_cam.rotation == Vector3.ZERO \
        and is_equal_approx(d._doll_stage._tilt.rotation.x,
            deg_to_rad(90.0 - DollStage.TILT_DEG))

func wall_case(direction: Vector2i) -> Dictionary:
    for y in range(2, DungeonBestiary.MAP_H - 2):
        for x in range(2, DungeonBestiary.MAP_W - 2):
            var cell := Vector2i(x, y)
            if not FoeNav.walkable(d, cell) \
                    or FoeNav.walkable(d, cell + direction):
                continue
            var center: Vector2 = d.iso_pos(Vector2(cell))
            var toward: Vector2 = (d.iso_pos(Vector2(cell + direction)) - center).normalized()
            var perp := Vector2(-toward.y, toward.x)
            for distance in [12.0, 16.0, 20.0, 9.0]:
                for side in [0.0, 3.0, -3.0]:
                    var start: Vector2 = center - toward * distance + perp * side
                    if HeroNav.hero_clear(d, start):
                        return {"start": start, "wall": center + toward * 8.0,
                            "direction": direction}
    return {}

func wall_actions(direction: Vector2i) -> Array[String]:
    match direction:
        Vector2i(1, 0):
            return ["move_right", "move_down"]
        Vector2i(-1, 0):
            return ["move_left", "move_up"]
        Vector2i(0, 1):
            return ["move_left", "move_down"]
        _:
            return ["move_right", "move_up"]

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
    check("Начальный ракурс фиксирован, мир не повёрнут", fixed_view_ok())
    var hero_before: Vector2 = d.player.position
    var zoom_before: Vector2 = d._camera.zoom
    var doll_yaw_before := 0.0
    if doll != null:
        doll.set_aiming(false)
        doll._moving_t = 0.0
        doll_yaw_before = doll._yaw_to
    mouse_button(MOUSE_BUTTON_MIDDLE, true)
    mouse_motion(Vector2(75, 120))
    mouse_button(MOUSE_BUTTON_MIDDLE, false)
    mouse_motion(Vector2(100, 40))
    mouse_button(MOUSE_BUTTON_WHEEL_UP, true)
    mouse_button(MOUSE_BUTTON_WHEEL_DOWN, true)
    await frames(3)
    check("Средняя кнопка и колесо не меняют ракурс, мир и zoom",
        fixed_view_ok() and d._camera.zoom == zoom_before)
    check("Средняя кнопка не двигает героя и не создаёт команду",
        d._cmd_mode.is_empty() and d.player.position.distance_to(hero_before) < 0.01
        and (doll == null or is_equal_approx(doll._yaw_to, doll_yaw_before)))
    d.notification(NOTIFICATION_WM_WINDOW_FOCUS_OUT)
    mouse_motion(Vector2(80, 0))
    await frames(2)
    check("Потеря фокуса не меняет ракурс", fixed_view_ok())

    var directions := [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
    var axes_ok := true
    for direction in directions:
        var got: Vector2 = HeroNav._wasd_dir(d, direction)
        axes_ok = axes_ok and got.distance_to(direction) < 0.001
    check("WASD постоянно совпадает с четырьмя экранными осями", axes_ok)
    check("Диагональ WASD нормализована",
        absf(HeroNav._wasd_dir(d, Vector2.ONE).length() - 1.0) < 0.001)
    var probe := hero_before + Vector2(37, 19)
    var screen: Vector2 = d._walk_view.get_canvas_transform() \
        * (d._world.global_transform * probe)
    check("Преобразование экран->уровень обратимо",
        d._walk_pos_to_world(screen).distance_to(probe) < 0.01)

    for direction in [Vector2i(1, 0), Vector2i(-1, 0),
            Vector2i(0, 1), Vector2i(0, -1)]:
        var wall := wall_case(direction)
        check("Найдена стена направления %s" % direction, not wall.is_empty())
        if wall.is_empty():
            continue
        HeroNav.reset_all(d)
        d.player.position = wall["start"]
        d.player.velocity = Vector2.ZERO
        await frames(2)
        var actions: Array[String] = wall_actions(direction)
        for action in actions:
            Input.action_press(action)
        var body_on_floor := true
        var upright := true
        var contacted := false
        for i in range(60):
            await frames(1)
            var body_center: Vector2 = d.player.position + HeroNav.HERO_BODY_OFF
            body_on_floor = body_on_floor and not d._tile_is_solid(body_center)
            upright = upright and d.player.rotation == 0.0 \
                and (doll == null or (doll.rotation == 0.0 \
                and absf(doll._model.rotation.x) < 0.001 \
                and absf(doll._model.rotation.z) < 0.001))
            contacted = contacted or d.player.get_slide_collision_count() > 0
        for action in actions:
            Input.action_release(action)
        await frames(2)
        check("Стена %s: тело остаётся на полу, есть остановка/скольжение" % direction,
            body_on_floor and contacted)
        check("Стена %s: модель сохраняет вертикаль" % direction, upright)
        var accepted: bool = HeroNav.cmd_ground(d, wall["wall"])
        check("Клик по стене %s отклонён или ведёт на свободный пол" % direction,
            not accepted or (HeroNav.hero_clear(d, d._cmd_goal) \
            and not d._tile_is_solid(d._cmd_goal + HeroNav.HERO_BODY_OFF)))
        HeroNav.reset_all(d)

    target = floor_target(70.0)
    if target.is_finite():
        click(target)
        click(target, false)
        check("Клик по полу работает при фиксированном ракурсе", d._cmd_mode == "move")
        HeroNav.reset(d)
    if not foe.is_empty():
        await frames(8)
        click((foe["node"] as Node2D).position)
        click((foe["node"] as Node2D).position, false)
        check("Клик выбирает врага при фиксированном ракурсе", d._cmd_mode == "foe")
        HeroNav.reset(d)
    d._inventory_ui.open()
    await frames(2)
    check("Открытие UI не меняет ракурс", fixed_view_ok())
    d._inventory_ui.close()
    await frames(2)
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
        check("Клик по лестнице работает при фиксированном ракурсе",
            d._cmd_mode == "use" or d._floor_num > 1)
        HeroNav.reset(d)
    if d._floor_num == 1:
        d._goto_floor(2)
        await frames(3)
        check("Смена этажа сохраняет ракурс и не вращает новый уровень", fixed_view_ok())
    d._on_player_hp_changed(0, 100)
    await frames(3)
    check("Смерть героя не меняет ракурс", fixed_view_ok())

    d.queue_free()
    await frames(2)
    print("HYBRID TEST: ПРОВАЛОВ: %d" % failures)
    get_tree().quit(1 if failures > 0 else 0)
