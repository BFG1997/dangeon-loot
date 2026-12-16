## ШАГ 52 — съёмка новых лестниц и дверей на видимых сторонах (opengl3).
##   1) лестница ВВЕРХ крупно (цельная изо-лестница);
##   2) лестница ВНИЗ крупно (колодец с кромкой и свечением);
##   3) дверь NS (южная сторона комнаты) из коридора;
##   4) дверь EW (восточная сторона комнаты) из коридора;
##   5) общий план: дверь и запертая комната снаружи.
## Запуск: xvfb-run godot --path . --rendering-driver opengl3 res://tests/shot_step52.tscn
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

func focus(d, cam_zoom: float, world: Vector2, hero_off: Vector2) -> void:
        d.player.position = world + hero_off
        d.set_physics_process(false)
        var cam: Camera2D = d._camera
        cam.zoom = Vector2(cam_zoom, cam_zoom)
        cam.position = world
        d._cam_anchor = world
        cam.reset_smoothing()
        await frames(3)

## герой СПРАВА/СНИЗУ от двери (со стороны коридора: юг/восток комнаты)
func _ready() -> void:
        print("=== SHOT STEP52 (stairs & visible-side doors) ===")
        var d: Node2D = await load_dungeon(7012)
        await frames(10)

        var ns_rec := {}
        var ew_rec := {}
        var locked_rec := {}
        for rec in d._doors:
                if String(rec.get("orient", "")) == "ns" and ns_rec.is_empty():
                        ns_rec = rec
                if String(rec.get("orient", "")) == "ew" and ew_rec.is_empty():
                        ew_rec = rec
                if bool(rec["locked"]) and locked_rec.is_empty():
                        locked_rec = rec
        print("doors: ns=", not ns_rec.is_empty(), " ew=", not ew_rec.is_empty(),
                        " locked=", not locked_rec.is_empty())

        # 1. лестница вверх крупно
        var up_pos: Vector2 = d._stairs_up.get("pos", Vector2.INF)
        if up_pos.is_finite():
                await focus(d, 3.0, up_pos, Vector2(-6, 16))
                await snap(SHOT_DIR + "/step52_stairs_up.png")

        # 2. лестница вниз крупно (герой отодвинут, не перекрывает колодец)
        var down_pos: Vector2 = d._stairs_down.get("pos", Vector2.INF)
        if down_pos.is_finite():
                await focus(d, 4.2, down_pos, Vector2(44, 66))
                await snap(SHOT_DIR + "/step52_stairs_down.png")

        # 3. дверь NS (южная сторона): герой в коридоре ЮЖЕЕ двери
        if not ns_rec.is_empty():
                await focus(d, 3.0, ns_rec["pos"], Vector2(-4, 20))
                await snap(SHOT_DIR + "/step52_door_ns.png")

        # 4. дверь EW (восточная сторона): герой в коридоре ВОСТОЧНЕЕ
        if not ew_rec.is_empty():
                await focus(d, 3.0, ew_rec["pos"], Vector2(20, 8))
                await snap(SHOT_DIR + "/step52_door_ew.png")

        # 5. общий план запертой комнаты: дверь снаружи, средний зум
        if not locked_rec.is_empty():
                await focus(d, 1.6, locked_rec["pos"], Vector2(-10, 22))
                await snap(SHOT_DIR + "/step52_room_outside.png")

        d.queue_free()
        get_tree().quit(0)
