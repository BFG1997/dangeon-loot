## Диагностика п.1 и п.2: целевые зум-кадры двери и врага.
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

func load_dungeon(hero := "warrior", sd := 4811) -> Node2D:
    Game.new_run(1, hero)
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(sd)
    var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
            as PackedScene).instantiate()
    add_child(d)
    await get_tree().physics_frame
    await get_tree().physics_frame
    for f in d._foes:
        f["stun_until"] = Time.get_ticks_msec() + 1000000
        f["aggro"] = false
        f["sees_now"] = false
    return d

func zoom_shot(d, pos: Vector2, zoom: float, path: String) -> void:
    d.player.position = pos + Vector2(0, 26)
    d._cam_anchor = pos
    d._camera.zoom = Vector2(zoom, zoom)
    await frames(14)
    await snap(path)

func _ready() -> void:
    var d := await load_dungeon("warrior", 4811)
    # --- дверь: зум 4.5 на первую обычную дверь ---
    var door: Dictionary = {}
    for rec in d._doors:
        if not bool(rec["locked"]):
            door = rec
            break
    if door.is_empty():
        for rec in d._doors:
            door = rec
            break
    print("DOORS: ", d._doors.size(), " first at ", door.get("pos", Vector2.INF))
    if not door.is_empty():
        await zoom_shot(d, door["pos"], 4.5, SHOT_DIR + "/dbg_p1_door_zoom.png")
    # --- лестницы: зум на вниз и вверх ---
    await zoom_shot(d, d._stairs_down.get("pos", d.player.position), 4.0,
        SHOT_DIR + "/dbg_p4_stairs_down_zoom.png")
    await zoom_shot(d, d._stairs_up.get("pos", d.player.position), 4.0,
        SHOT_DIR + "/dbg_p5_stairs_up_zoom.png")
    # --- враг: зум на первого врага 2-го ряда слотов (над пропом) ---
    var stage = d._doll_stage
    var foe := {}
    for f in d._foes:
        var spr = f.get("sprite")
        if spr != null and spr is CharDoll and (spr as CharDoll)._slot >= 16:
            foe = f
            break
    if foe.is_empty() and not d._foes.is_empty():
        for f in d._foes:
            if not bool(f.get("dead", false)):
                foe = f
                break
    print("FOE slot >16: ", not foe.is_empty())
    if not foe.is_empty():
        await zoom_shot(d, (foe["node"] as Node2D).position, 4.5,
            SHOT_DIR + "/dbg_p2_foe2_zoom.png")
    print("PROBE_P1 DONE")
    get_tree().quit(0)
