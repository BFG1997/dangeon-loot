## Быстрый замер FPS (программный рендер Xvfb): сравнение до/после шага 43.
extends Node

func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(771)
    var dungeon: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
        as PackedScene).instantiate()
    add_child(dungeon)
    await get_tree().create_timer(1.2).timeout
    var base: Vector2 = dungeon.player.position
    var frames0: int = Engine.get_frames_drawn()
    var t0 := Time.get_ticks_msec()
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
    print("PERF_RESULT: %0.1f" % fps)
    get_tree().quit(0)
