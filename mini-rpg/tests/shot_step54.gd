## ШАГ 56 — четыре кадра реального OpenGL-рендера при одном ракурсе:
## комнаты с дверями NS/EW, объёмный спуск и следующий этаж.
## Используется не более трёх seed; прежние углы orbit больше не снимаются.
## Запуск: godot --path . --rendering-driver opengl3 res://tests/shot_step54.tscn
extends Node

const SHOT_DIR := "res://test-screenshots"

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
        if d._player_sprite is CharDoll:
                (d._player_sprite as CharDoll).equip_weapon("spear",
                        Color(0.8, 0.8, 0.8), "gold")
                (d._player_sprite as CharDoll).equip_garment("plate",
                        Color(0.5, 0.5, 0.55), Color(0.8, 0.7, 0.4))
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

func _ready() -> void:
        print("=== SHOT STEP55 ===")
        var d: Node2D = null
        for sd in [7012, 7013, 7014]:
                if d != null:
                        d.queue_free()
                        await frames(2)
                d = await load_dungeon(sd)
                var has_ns := false
                var has_ew := false
                var has_lock := false
                for rec in d._doors:
                        if String(rec.get("orient", "")) == "ns":
                                has_ns = true
                        else:
                                has_ew = true
                        if bool(rec["locked"]):
                                has_lock = true
                if has_ns and has_ew and has_lock:
                        print("seed ", sd, ": ns+ew+locked ok, doors=",
                                d._doors.size())
                        break
                print("seed ", sd, ": пропускаем (ns=", has_ns,
                        " ew=", has_ew, " lock=", has_lock, ")")
        await frames(10)

        var ns_rec := {}
        var ew_rec := {}
        var locked_rec := {}
        for rec in d._doors:
                if String(rec.get("orient", "")) == "ns" and ns_rec.is_empty():
                        ns_rec = rec
                if String(rec.get("orient", "")) == "ew" and ew_rec.is_empty() \
                        and not bool(rec["locked"]):
                        ew_rec = rec
                if bool(rec["locked"]) and locked_rec.is_empty():
                        locked_rec = rec

        var overview_only := "--overview-only" in OS.get_cmdline_user_args()
        # 1. дверь NS крупно: герой в коридоре ЮЖНЕЕ двери
        if not overview_only and not ns_rec.is_empty():
                await focus(d, 3.0, ns_rec["pos"], Vector2(-4, 22))
                await snap(SHOT_DIR + "/step56_room_ns.png")
        # 2. дверь EW крупно: герой в коридоре ВОСТОЧНЕЕ
        if not overview_only and not ew_rec.is_empty():
                await focus(d, 3.0, ew_rec["pos"], Vector2(22, 10))
                await snap(SHOT_DIR + "/step56_room_ew.png")
        # 3. настоящий спуск при том же фиксированном ракурсе
        var down_pos: Vector2 = d._stairs_down.get("pos", Vector2.INF)
        if not overview_only and down_pos.is_finite():
                await focus(d, 4.0, down_pos, Vector2(28, 32))
                d._update_camera(0.0)
                d._update_wall_ghosts(true)
                await frames(3)
                await snap(SHOT_DIR + "/step56_stairs_down.png")
        # 4. другой этаж: новая геометрия не меняет ориентацию мира/камеры
        if not overview_only:
                d._goto_floor(2)
                await frames(10)
                await focus(d, 2.0, d.player.position, Vector2.ZERO)
                await snap(SHOT_DIR + "/step56_floor2.png")

        d.queue_free()
        get_tree().quit(0)
