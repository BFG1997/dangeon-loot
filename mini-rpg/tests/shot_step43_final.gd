## Шаг 43 — ФИНАЛЬНЫЕ контрольные кадры и проверка производительности:
##   1) герой ИДЁТ вдоль стены при 0° и при 180° (серия — лестница следует);
##   2) плавное вращение камеры 0..360 (серия кадров — без мерцания);
##   3) этажи 2/3/4 (другие темы) и другой сид — визуал без артефактов;
##   4) замер FPS в движении (рендер-прогон).
## Запуск: DISPLAY=:99 godot --path . --rendering-driver opengl3
##         res://tests/shot_step43_final.tscn
extends Node

const OUT := "/home/z/my-project/download/"

var failures := 0

func check(label: String, ok: bool) -> void:
    print("[OK] " if ok else "[FAIL] ", label)
    if not ok:
        failures += 1

func snap(path: String) -> void:
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png(path)
    print("SHOT ", path)

func load_dungeon(floor_num: int, hero := "warrior", sd := 771) -> Node2D:
    Game.new_run(1, hero)
    Game.dungeon_floor = floor_num
    Game.current_dungeon = "dungeon_1"
    seed(sd)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().create_timer(1.2).timeout
    return dungeon

func set_cam(dungeon, angle: float) -> void:
    dungeon._cam_yaw = angle
    dungeon._cam_yaw_to = angle
    dungeon._world.rotation = angle
    dungeon._world.position = dungeon._cam_anchor \
        - dungeon._cam_anchor.rotated(angle)

func walk_along(dungeon, from: Vector2, to: Vector2, steps: int) -> void:
    for i in range(steps):
        var t := float(i) / float(steps - 1)
        dungeon.player.position = from.lerp(to, t)
        dungeon._cam_anchor = dungeon.player.position
        await get_tree().create_timer(0.3).timeout

func _ready() -> void:
    var dungeon: Node2D = await load_dungeon(1, "warrior", 771)

    # ===== 1. движение вдоль стены при 0° и 180° =====================
    # позиция героя у стены (как в diag): wall_t (64,5) при сиде 771
    var base: Vector2 = dungeon.player.position
    set_cam(dungeon, 0.0)
    await get_tree().create_timer(0.4).timeout
    var n := 0
    for i in range(5):
        dungeon.player.position = base + Vector2(-22.0 * i, 0.0)
        dungeon._cam_anchor = dungeon.player.position
        await get_tree().create_timer(0.35).timeout
        n += 1
        await snap(OUT + "step43_move0_%d.png" % n)
    set_cam(dungeon, PI)
    await get_tree().create_timer(0.5).timeout
    n = 0
    for i in range(4):
        dungeon.player.position = base + Vector2(-22.0 * (i + 1), 0.0)
        dungeon._cam_anchor = dungeon.player.position
        await get_tree().create_timer(0.35).timeout
        n += 1
        await snap(OUT + "step43_move180_%d.png" % n)
    set_cam(dungeon, 0.0)

    # ===== 2. плавное вращение камеры (0 -> 360) =====================
    for i in range(8):
        var a := TAU * float(i) / 8.0
        set_cam(dungeon, a)
        await get_tree().create_timer(0.25).timeout
        await snap(OUT + "step43_rot_%d.png" % (i + 1))
    set_cam(dungeon, 0.0)

    # ===== 3. производительность: 6 секунд реального времени ==========
    var frames0: int = Engine.get_frames_drawn()
    var t0 := Time.get_ticks_msec()
    var pos := base
    for i in range(120):
        dungeon.player.position = base + Vector2(
            sin(float(i) * 0.3) * 40.0, cos(float(i) * 0.2) * 30.0)
        dungeon._cam_anchor = dungeon.player.position
        dungeon._cam_yaw = sin(float(i) * 0.05) * PI
        dungeon._cam_yaw_to = dungeon._cam_yaw
        dungeon._world.rotation = dungeon._cam_yaw
        dungeon._world.position = dungeon._cam_anchor \
            - dungeon._cam_anchor.rotated(dungeon._cam_yaw)
        await get_tree().physics_frame
    var dt := (Time.get_ticks_msec() - t0) / 1000.0
    var fps: float = float(Engine.get_frames_drawn() - frames0) / dt
    print("PERF: ~%0.0f FPS (кадров %d за %0.1f c)" % [fps,
        Engine.get_frames_drawn() - frames0, dt])
    check("производительность в норме (FPS >= 30 при 1920x1080)", fps >= 30.0)
    dungeon.queue_free()
    await get_tree().process_frame

    # ===== 4. другие этажи/темы и другой сид =========================
    for f in [2, 3, 4]:
        var d: Node2D = await load_dungeon(f, "warrior", 911)
        await get_tree().create_timer(0.4).timeout
        await snap(OUT + "step43_floor%d.png" % f)
        set_cam(d, PI)
        await get_tree().create_timer(0.4).timeout
        await snap(OUT + "step43_floor%d_180.png" % f)
        set_cam(d, 0.0)
        d.queue_free()
        await get_tree().process_frame

    print("FINAL FAILURES: ", failures)
    get_tree().quit(1 if failures > 0 else 0)
