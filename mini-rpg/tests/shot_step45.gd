## ШАГ 45 — съёмка в РЕАЛЬНОЙ игре (opengl3): клик по полу, бег за
## курсором (удержание), клик по врагу (сближение и удар), Shift-удар на
## месте, фиксированная камера при событиях колесика, сундук издалека. События мыши — НАСТОЯЩИЕ
## (Input.parse_input_event; клик «зажат» ровно между двумя тиками,
## снимки — уже после отпускания), скриншоты — на ключевых кадрах.
## Запуск: godot --path . --rendering-driver opengl3 res://tests/shot_step45.tscn
extends Node

const SHOT_DIR := "/home/z/my-project/download"

## Физическое окно вмещает несколько «дизайн-канвасов» (content scale):
## parse_input_event принимает ФИЗИЧЕСКИЕ координаты окна — умножаем.
var _in_scale := 2.0

func snap(path: String) -> void:
        await RenderingServer.frame_post_draw
        var img := get_viewport().get_texture().get_image()
        img.save_png(path)
        print("SHOT ", path)

func window_of(d, world: Vector2) -> Vector2:
        return d._walk_view.get_canvas_transform() * world

func click(d, world: Vector2, shift := false) -> void:
        var ev := InputEventMouseButton.new()
        ev.button_index = MOUSE_BUTTON_LEFT
        ev.pressed = true
        ev.shift_pressed = shift
        ev.position = window_of(d, world) * _in_scale
        Input.parse_input_event(ev)

func release_lmb() -> void:
        var ev := InputEventMouseButton.new()
        ev.button_index = MOUSE_BUTTON_LEFT
        ev.pressed = false
        Input.parse_input_event(ev)

func press_shift(on: bool) -> void:
        var ev := InputEventKey.new()
        ev.physical_keycode = KEY_SHIFT
        ev.pressed = on
        Input.parse_input_event(ev)

func click_and_release(d, world: Vector2, shift := false) -> void:
        # короткий настоящий клик: нажали и ОТПУСТИЛИ ЗАДНИМ ЧИСЛОМ — оба
        # события в ОДНОЙ очереди ввода (один флеш) — при медленном софт-рендере
        # кадры тянутся секунды, и «настоящее» ожидание между событиями дало бы
        # ложное «долгое удержание»; в очереди интервал = 0 мс
        click(d, world, shift)
        release_lmb()

func mouse_to(d, world: Vector2) -> void:
        var ev := InputEventMouseMotion.new()
        ev.position = window_of(d, world) * _in_scale
        Input.parse_input_event(ev)

func floor_point(d, from: Vector2, min_d: float) -> Vector2:
        # БЛИЗКАЯ точка: видимая область мира ~±240x±112 px (зум камеры 2) —
        # клик вне экрана в игре невозможен, для съёмки берём видимые цели;
        # враги/интерактивы поблизости ЗАБИРАЮТ клик — для чистого «бега по полу» их исключаем
        for i in range(600):
                var p: Vector2 = from + Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized() \
                                * randf_range(min_d, min_d + 40.0)
                if not d._tile_is_solid(p) and FoeNav.clear_at(d, p, 5.0) \
                                and not FoeNav.find_path(d, from, p).is_empty() \
                                and not d._foe_click_at(p) and not d._interactive_click_at(p):
                        return p
        return from + Vector2(60, 30)

func frames(n: int) -> void:
        for i in range(n):
                await get_tree().physics_frame

func _ready() -> void:
        print("=== SHOT STEP45 (real input, opengl3) ===")
        Game.new_run(1, "warrior")
        Game.dungeon_floor = 1
        Game.current_dungeon = "dungeon_1"
        seed(4123)
        var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                        as PackedScene).instantiate()
        add_child(d)
        await get_tree().create_timer(1.2).timeout   # калибровка кукол/свет
        _in_scale = maxf(1.0, float(get_window().size.x)
                        / get_viewport().get_visible_rect().size.x)
        print("hero start: ", d.player.position, " input scale=", _in_scale)

        # ---------- 1. клик по полу: кольцо-отклик и бег ----------
        var t1: Vector2 = floor_point(d, d.player.position, 95.0)
        print("T1 target: ", t1, " dist from start=",
                        t1.distance_to(d.player.position))
        mouse_to(d, t1)
        await click_and_release(d, t1)
        print("T1 after click: mode=", d._cmd_mode, " goal=", d._cmd_goal,
                        " goal_dist=", (d._cmd_goal as Vector2).distance_to(t1),
                        " hold=", d._cmd_hold)
        await get_tree().create_timer(0.06).timeout
        await snap(SHOT_DIR + "/step45_click_marker.png")   # тающее кольцо
        await get_tree().create_timer(0.45).timeout
        print("T1 mid-run: mode=", d._cmd_mode, " hero=", d.player.position,
                        " path=", d._cmd_path.size())
        await snap(SHOT_DIR + "/step45_running.png")        # бег корпусом вперёд
        for i in range(500):
                await get_tree().physics_frame
                if d._cmd_mode == "":
                        break
        print("arrived: dist=", d.player.position.distance_to(t1),
                        " mode=", d._cmd_mode, " hero=", d.player.position)
        await snap(SHOT_DIR + "/step45_arrived.png")        # стоит на точке

        # ---------- 2. удержание ЛКМ: ведём курсором ----------
        var t2a: Vector2 = floor_point(d, d.player.position, 70.0)
        var t2b: Vector2 = floor_point(d, d.player.position, 90.0)
        mouse_to(d, t2a)
        click(d, t2a)   # нажать и НЕ отпускать
        await get_tree().create_timer(0.4).timeout
        mouse_to(d, t2b)   # курсор ушёл — герой следует
        await get_tree().create_timer(0.8).timeout
        await snap(SHOT_DIR + "/step45_hold_follow.png")
        release_lmb()
        await frames(3)
        print("hold-follow end: mode=", d._cmd_mode, " vel=", d.player.velocity)

        # ---------- 3. клик по врагу: сближение + удар (ближайший) ----------
        HeroNav.reset(d)
        var foe: Dictionary = {}
        var best_d := 1e9
        for f in d._foes:
                if bool(f.get("dead", false)) or bool(f.get("boss", false)):
                        continue
                var fd: float = (f["node"] as Node2D).position.distance_to(d.player.position)
                if fd < best_d:
                        best_d = fd
                        foe = f
        if not foe.is_empty():
                var fnode: Node2D = foe["node"]
                # герой рядом с врагом (съёмка боя; механика погони доказана тестами)
                d.player.position = FoeNav.free_spot_near(d,
                                fnode.position + Vector2(90, 30), 5.0)
                await get_tree().create_timer(0.6).timeout   # камера догнала
                var hp0 := int(foe["hp"])
                await click_and_release(d, fnode.position)
                var hit := false
                for i in range(900):
                        await get_tree().physics_frame
                        if int(foe["hp"]) < hp0:
                                hit = true
                                break
                await get_tree().create_timer(0.1).timeout
                await snap(SHOT_DIR + "/step45_foe_strike.png")
                print("foe chase: hit=", hit, " hp ", hp0, "->", int(foe["hp"]),
                                " dist=", d.player.position.distance_to(fnode.position))
                HeroNav.reset(d)

        # ---------- 4. Shift+ЛКМ: удар на месте (настоящая клавиша Shift) ----------
        HeroNav.reset(d)
        var before: Vector2 = d.player.position
        var aim4: Vector2 = d.player.position + Vector2(-40, -30)
        mouse_to(d, aim4)
        press_shift(true)
        await click_and_release(d, aim4)
        press_shift(false)
        await get_tree().create_timer(0.12).timeout
        await snap(SHOT_DIR + "/step45_shift_attack.png")
        print("shift attack: moved=", d.player.position.distance_to(before),
                        " cd=", d._strike_cd)

        # ---------- 5. колесико: фиксированная камера без команды движения ----------
        HeroNav.reset(d)
        var rot_before: Vector2 = d.player.position
        var mid := InputEventMouseButton.new()
        mid.button_index = MOUSE_BUTTON_MIDDLE
        mid.pressed = true
        mid.position = window_of(d, d.player.position) * _in_scale
        Input.parse_input_event(mid)
        for k in 14:
                var mot := InputEventMouseMotion.new()
                mot.position = mid.position + Vector2(k * 10.0, 0.0) * _in_scale
                mot.relative = Vector2(10.0, 0.0)
                mot.button_mask = MOUSE_BUTTON_MASK_MIDDLE
                Input.parse_input_event(mot)
                await get_tree().physics_frame
        var mid_up := InputEventMouseButton.new()
        mid_up.button_index = MOUSE_BUTTON_MIDDLE
        mid_up.pressed = false
        Input.parse_input_event(mid_up)
        await get_tree().create_timer(0.5).timeout
        await snap(SHOT_DIR + "/step45_camera_fixed.png")
        print("camera fixed: world rotation=", d._world.rotation, " hero moved=",
                        d.player.position.distance_to(rot_before),
                        " mode=", d._cmd_mode)
        HeroNav.reset(d)
        await get_tree().create_timer(0.8).timeout

        # ---------- 6. сундук издалека: подойти и открыть (ближайший) ----------
        var chest: Dictionary = {}
        best_d = 1e9
        for c in d._chests:
                if bool(c.get("opened", false)):
                        continue
                var cd: float = (c["pos"] as Vector2).distance_to(d.player.position)
                if cd < best_d:
                        best_d = cd
                        chest = c
        if not chest.is_empty():
                var cpos: Vector2 = chest["pos"]
                # герой в кадре рядом с сундуком (съёмка подхода/открытия)
                d.player.position = FoeNav.free_spot_near(d,
                                cpos + Vector2(80, 40), 5.0)
                await get_tree().create_timer(0.6).timeout
                await click_and_release(d, cpos)
                for i in range(900):
                        await get_tree().physics_frame
                        if bool(chest.get("opened", false)):
                                break
                await get_tree().create_timer(0.25).timeout
                await snap(SHOT_DIR + "/step45_chest_open.png")
                print("chest: opened=", bool(chest.get("opened", false)),
                                " dist=", d.player.position.distance_to(cpos))

        await get_tree().create_timer(0.3).timeout
        await snap(SHOT_DIR + "/step45_final.png")
        d.free()
        await get_tree().process_frame
        get_tree().quit(0)
