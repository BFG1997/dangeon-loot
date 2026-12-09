## ШАГ 46 — съёмка ГИБРИДА в РЕАЛЬНОЙ игре (opengl3): WASD-бег во всех
## направлениях (настоящие клавиши через parse_input_event), прерывание
## клик-маршрута клавишей, приоритет клика при удерживаемом WASD, возврат
## управления по смене направления, рывок двойным тапом, фиксированная камера
## колесом при активном WASD, Shift-удар на месте в движении.
## Запуск: godot --path . --rendering-driver opengl3 res://tests/shot_step46.tscn
extends Node

const SHOT_DIR := "/home/z/my-project/download"

var _in_scale := 2.0

func snap(path: String) -> void:
        await RenderingServer.frame_post_draw
        var img := get_viewport().get_texture().get_image()
        img.save_png(path)
        print("SHOT ", path)

func window_of(d, world: Vector2) -> Vector2:
        # world -> координаты ходьбы-вью -> сцена (через holder) -> ФИЗИЧЕСКИЕ
        # пиксели окна (canvas_transform корневого окна = контент-скейл).
        # Прежняя формула «vp_pos * in_scale» работала только при holder в (0,0)
        # и совпадении масштабов — при ином окне клики улетали мимо экрана.
        var vp_pos: Vector2 = d._walk_view.get_canvas_transform() * world
        var holder: Control = d._walk_holder
        var vsize: Vector2 = d._walk_view.get_visible_rect().size
        var scale := holder.size / Vector2(maxf(vsize.x, 1.0), maxf(vsize.y, 1.0))
        var scene_pos: Vector2 = holder.global_position + vp_pos * scale
        return (get_window() as Viewport).get_canvas_transform() * scene_pos

func key(action_keycode: Key, on: bool) -> void:
        var ev := InputEventKey.new()
        ev.physical_keycode = action_keycode
        ev.pressed = on
        Input.parse_input_event(ev)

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

func mouse_to(d, world: Vector2) -> void:
        var ev := InputEventMouseMotion.new()
        ev.position = window_of(d, world) * _in_scale
        Input.parse_input_event(ev)

func click_and_release(d, world: Vector2, shift := false) -> void:
        click(d, world, shift)
        release_lmb()

func floor_point(d, from: Vector2, min_d: float) -> Vector2:
        for i in range(800):
                var p: Vector2 = from + Vector2(randf_range(-1, 1),
                                randf_range(-1, 1)).normalized() \
                                * randf_range(min_d, min_d + 40.0)
                if not d._tile_is_solid(p) and FoeNav.clear_at(d, p, 5.0) \
                                and not FoeNav.find_path(d, from, p).is_empty() \
                                and not d._foe_click_at(p) \
                                and not d._interactive_click_at(p) \
                                and far_from_interactive(d, p, 60.0):
                        return p
        return from + Vector2(60, 30)

func far_from_interactive(d, p: Vector2, r: float) -> bool:
        # клики «не соседствуют» с лестницами/сундуками/дверями/реквизитом:
        # округление координат окна не должно превратить бег в «подойти и
        # открыть» (иначе смена этажа ломает сценарий съёмки)
        for store in [d._stairs_up, d._stairs_down, d._stairs_exit]:
                var s: Dictionary = store
                if not s.is_empty() and (s["pos"] as Vector2).distance_to(p) < r:
                        return false
        for c in d._chests:
                if (c["pos"] as Vector2).distance_to(p) < r:
                        return false
        for rec in d._doors:
                if (rec["pos"] as Vector2).distance_to(p) < r:
                        return false
        for rec in d._interactives:
                if (rec["pos"] as Vector2).distance_to(p) < r:
                        return false
        return true

func calm_foes(d) -> void:
        for f in d._foes:
                f["stun_until"] = Time.get_ticks_msec() + 1000000
                f["aggro"] = false
                f["sees_now"] = false
                f["speed_override"] = 0.0

func frames(n: int) -> void:
        for i in range(n):
                await get_tree().physics_frame

func _ready() -> void:
        print("=== SHOT STEP46 (hybrid, real input, opengl3) ===")
        Game.new_run(1, "warrior")
        Game.dungeon_floor = 1
        Game.current_dungeon = "dungeon_1"
        seed(4123)
        var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                        as PackedScene).instantiate()
        add_child(d)
        await get_tree().create_timer(1.2).timeout
        calm_foes(d)   # враги не мешают съёмке (не бьют и не убивают героя)
        _in_scale = maxf(1.0, float(get_window().size.x)
                        / get_viewport().get_visible_rect().size.x)
        print("hero start: ", d.player.position, " scale=", _in_scale)
        var p0: Vector2 = d.player.position

        # ---------- 1. W: бег «вверх по экрану» ----------
        key(KEY_W, true)
        await frames(2)
        print("W: wasd_active=", d._wasd_active, " vel=", d.player.velocity)
        await frames(22)
        print("W displacement: ", (d.player.position - p0).length(), " px, vel=",
                d.player.velocity)
        await snap(SHOT_DIR + "/step46_wasd_w_run.png")
        key(KEY_W, false)
        await frames(12)
        print("W released: vel=", d.player.velocity, " wasd_active=", d._wasd_active)

        # ---------- 2. клик по полу затем W: клавиша прерывает маршрут ----------
        var t2: Vector2 = floor_point(d, d.player.position, 110.0)
        mouse_to(d, t2)
        await click_and_release(d, t2)
        var tries := 0
        while d._cmd_mode == "" and tries < 4:
                tries += 1
                t2 = floor_point(d, d.player.position, 100.0)
                mouse_to(d, t2)
                await click_and_release(d, t2)
        await frames(3)
        print("click: mode=", d._cmd_mode, " goal=", d._cmd_goal, " tries=", tries)
        key(KEY_W, true)
        await frames(4)
        print("W during route: mode=", d._cmd_mode, " (want empty) wasd=",
                d._wasd_active)
        await frames(18)
        await snap(SHOT_DIR + "/step46_wasd_interrupts_route.png")
        key(KEY_W, false)
        await frames(10)

        # ---------- 3. WASD удерживается + клик: клик приоритетнее ----------
        key(KEY_D, true)
        await frames(2)
        var t3: Vector2 = floor_point(d, d.player.position, 110.0)
        mouse_to(d, t3)
        await click_and_release(d, t3)
        await frames(4)
        print("click with D held: mode=", d._cmd_mode, " wasd_active=",
                d._wasd_active, " (want move/false)")
        await frames(20)
        await snap(SHOT_DIR + "/step46_click_priority_route.png")
        # смена направления возвращает клавиши
        var pos_before: Vector2 = d.player.position
        key(KEY_A, true)   # D+A — заметная смена направления
        await frames(5)
        print("A pressed during route: mode=", d._cmd_mode,
                " (want empty) wasd=", d._wasd_active)
        await frames(15)
        await snap(SHOT_DIR + "/step46_wasd_retakes.png")
        key(KEY_D, false)
        key(KEY_A, false)
        await frames(8)
        print("retake displacement: ", (d.player.position - pos_before).length())

        # ---------- 4. неизменная камера при событиях колесика и WASD ----------
        var evd := InputEventMouseButton.new()
        evd.button_index = MOUSE_BUTTON_MIDDLE
        evd.pressed = true
        evd.position = Vector2(400, 300) * _in_scale
        Input.parse_input_event(evd)
        var evm := InputEventMouseMotion.new()
        evm.relative = Vector2(180, 0)
        evm.position = Vector2(490, 300) * _in_scale
        Input.parse_input_event(evm)
        var evd2 := InputEventMouseButton.new()
        evd2.button_index = MOUSE_BUTTON_MIDDLE
        evd2.pressed = false
        evd2.position = Vector2(490, 300) * _in_scale
        Input.parse_input_event(evd2)
        await frames(3)
        print("fixed world rotation=", d._world.rotation)
        key(KEY_W, true)
        await frames(30)
        print("W with fixed cam: vel=", d.player.velocity,
                " (want screen up)")
        await snap(SHOT_DIR + "/step46_camera_fixed_wasd.png")
        # клик при фиксированной камере
        var t4: Vector2 = floor_point(d, d.player.position, 100.0)
        mouse_to(d, t4)
        await click_and_release(d, t4)
        await get_tree().create_timer(0.06).timeout
        await snap(SHOT_DIR + "/step46_click_fixed_cam.png")
        key(KEY_W, false)
        await frames(10)
        # вернуть камеру
        var evd3 := InputEventMouseButton.new()
        evd3.button_index = MOUSE_BUTTON_MIDDLE
        evd3.pressed = true
        evd3.position = Vector2(400, 300) * _in_scale
        Input.parse_input_event(evd3)
        var evm2 := InputEventMouseMotion.new()
        evm2.relative = Vector2(-180, 0)
        evm2.position = Vector2(220, 300) * _in_scale
        Input.parse_input_event(evm2)
        var evd4 := InputEventMouseButton.new()
        evd4.button_index = MOUSE_BUTTON_MIDDLE
        evd4.pressed = false
        evd4.position = Vector2(220, 300) * _in_scale
        Input.parse_input_event(evd4)
        await frames(5)

        # ---------- 5. Shift+ЛКМ: удар на месте во время WASD-бега ----------
        key(KEY_W, true)
        await frames(10)
        var shift_pos: Vector2 = d.player.position
        mouse_to(d, d.player.position + Vector2(0, 60))
        press_shift(true)
        await frames(3)
        await click_and_release(d, d.player.position + Vector2(0, 60), true)
        await frames(4)
        print("Shift+LMB strike: strike_cd=", d._strike_cd, " cmd=", d._cmd_mode)
        press_shift(false)
        await frames(2)
        await snap(SHOT_DIR + "/step46_shift_strike.png")
        key(KEY_W, false)
        await frames(30)
        print("final hero: ", d.player.position, " start was: ", p0)

        # ---------- 6. двойной тап W — рывок (кадр камеры) ----------
        key(KEY_W, true)
        await frames(3)
        key(KEY_W, false)
        await frames(2)
        key(KEY_W, true)
        await frames(3)
        print("double-tap W: dash_time=", d._dash_time, " dash_dir=", d._dash_dir)
        await snap(SHOT_DIR + "/step46_double_tap_dash.png")
        key(KEY_W, false)
        await frames(40)
        print("SHOTS DONE")
        get_tree().quit(0)
