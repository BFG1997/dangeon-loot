## ШАГ 51 — съёмка ИЗО-дверей и лестниц в реальной игре (opengl3).
## Двери обеих ориентаций (ew/ns), запертая/обычная, открытие (кроссфейд
## в «открытую» текстуру), лестница вверх (изо-плиты) и вниз (дыра),
## поворот камеры (дверь остаётся в плоскости фасада при любом yaw).
## Запуск: godot --path . --rendering-driver opengl3 res://tests/shot_step51.tscn
extends Node

const SHOT_DIR := "/home/z/my-project/download"

func snap(path: String) -> void:
        await RenderingServer.frame_post_draw
        var img := get_viewport().get_texture().get_image()
        img.save_png(path)
        print("SHOT ", path)

func frames(n: int) -> void:
        for i in range(n):
                await get_tree().physics_frame

func load_dungeon(sd: int) -> Node2D:
        Game.new_run(1, "warrior")
        Game.dungeon_floor = 1
        Game.current_dungeon = "dungeon_1"
        seed(sd)
        var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
                        as PackedScene).instantiate()
        add_child(d)
        await get_tree().create_timer(1.0).timeout
        for f in d._foes:
                f["stun_until"] = Time.get_ticks_msec() + 1000000
                f["aggro"] = false
        return d

## Подойти: камера крупно на объект, герой рядом (для y-sort-видимости).
func focus(d, cam_zoom: float, world: Vector2, hero_off: Vector2) -> void:
        d.player.position = world + hero_off
        d.set_physics_process(false)   # камера не уползает за героем
        var cam: Camera2D = d._camera
        cam.zoom = Vector2(cam_zoom, cam_zoom)
        cam.position = world
        d._cam_anchor = world
        await frames(3)

func screen_px(d, world: Vector2) -> Vector2:
    return d._walk_view.get_canvas_transform() * world

func _ready() -> void:
        print("=== SHOT STEP51 (iso doors & stairs, opengl3) ===")
        var d: Node2D = await load_dungeon(4911)
        await frames(10)

        # --- находим двери обеих ориентаций
        var ew_rec := {}
        var ns_rec := {}
        var plain_rec := {}
        var locked_rec := {}
        for rec in d._doors:
                if String(rec.get("orient", "")) == "ew" and ew_rec.is_empty():
                        ew_rec = rec
                if String(rec.get("orient", "")) == "ns" and ns_rec.is_empty():
                        ns_rec = rec
                if bool(rec["locked"]) and locked_rec.is_empty():
                        locked_rec = rec
                if not bool(rec["locked"]) and plain_rec.is_empty():
                        plain_rec = rec
        print("doors: ew=", not ew_rec.is_empty(), " ns=", not ns_rec.is_empty(),
                        " locked=", not locked_rec.is_empty(),
                        " plain=", not plain_rec.is_empty())

        # 1. дверь EW (запертая) крупно
        if not ew_rec.is_empty():
                await focus(d, 3.0, ew_rec["pos"], Vector2(8, 4))
        # 2. дверь NS крупно
        if not ns_rec.is_empty():
                await focus(d, 3.0, ns_rec["pos"], Vector2(-8, 4))
                await snap(SHOT_DIR + "/step51_door_ns.png")
        # 3. открытие запертой ключом: кроссфейд в «открытую» изо-дверь
        if not locked_rec.is_empty():
                Game.add_key()
                Game.add_key()
                await focus(d, 3.0, locked_rec["pos"], Vector2(8, 4))
                d._try_open_door(locked_rec)
                await get_tree().create_timer(0.18).timeout
                await snap(SHOT_DIR + "/step51_door_opening.png")
                await get_tree().create_timer(0.5).timeout
                await snap(SHOT_DIR + "/step51_door_opened.png")
        # 4. открытая дверь издали (рама остаётся декорацией прохода)
        if not locked_rec.is_empty():
                await focus(d, 2.0, locked_rec["pos"], Vector2(8, 4))
                await snap(SHOT_DIR + "/step51_door_open_far.png")
        # 5. лестница вверх (изо-плиты) крупно
        var up_pos: Vector2 = d._stairs_up.get("pos", Vector2.INF)
        if up_pos.is_finite():
                await focus(d, 3.2, up_pos, Vector2(0, 12))
                await snap(SHOT_DIR + "/step51_stairs_up.png")
        # 6. лестница вниз (дыра) крупно
        var down_pos: Vector2 = d._stairs_down.get("pos", Vector2.INF)
        if down_pos.is_finite():
                await focus(d, 3.2, down_pos, Vector2(0, 12))
                await snap(SHOT_DIR + "/step51_stairs_down.png")
        # 7. поворот камеры: дверь EW при yaw ±45° — остаётся в плоскости фасада
        # (поворот — вращение канваса мира вокруг анкера, см. _update_camera_orbit)
        if not ew_rec.is_empty():
                await focus(d, 3.0, ew_rec["pos"], Vector2(8, 4))
                for yaw_deg in [45.0, -45.0]:
                        d._cam_yaw = deg_to_rad(yaw_deg)
                        d._cam_yaw_to = d._cam_yaw
                        d._world.rotation = d._cam_yaw
                        d._world.position = d._cam_anchor \
                                        - d._cam_anchor.rotated(d._cam_yaw)
                        await frames(6)
                        await snap(SHOT_DIR + "/step51_door_yaw%s.png" \
                                        % ("45" if yaw_deg > 0 else "-45"))

        d.queue_free()
        get_tree().quit(0)
