## Диагностика п.2: враг крупным планом (зум) — видны ли в спрайте врага
## посторонние куски геометрии (двери/лестницы соседних слотов диорамы).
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

func _ready() -> void:
    Game.new_run(1, "warrior")
    Game.dungeon_floor = 1
    Game.current_dungeon = "dungeon_1"
    seed(4811)
    var d: Node2D = (load("res://scenes/dungeon/dungeon.tscn")
            as PackedScene).instantiate()
    add_child(d)
    await get_tree().physics_frame
    await get_tree().physics_frame
    for f in d._foes:
        f["stun_until"] = Time.get_ticks_msec() + 1000000
        f["aggro"] = false
        f["sees_now"] = false
    # зум на первого живого врага
    var foe := {}
    for f in d._foes:
        if not bool(f.get("dead", false)):
            foe = f
            break
    var pos: Vector2 = foe["node"].position
    d.player.position = pos + Vector2(0, 30)
    d._cam_anchor = pos
    d._camera.zoom = Vector2(5.0, 5.0)
    await frames(12)
    await snap(SHOT_DIR + "/dbg_p2_foe_zoom.png")
    # и второй кадр: та же точка без зума
    d._camera.zoom = Vector2(2.0, 2.0)
    await frames(6)
    await snap(SHOT_DIR + "/dbg_p2_foe_wide.png")
    # инфо о слотах диорамы: кто где стоит
    var stage = d._doll_stage
    var used := 0
    for i in range(stage._slots.size()):
        var s = stage._slots[i]
        if s["doll"] != null:
            var kind := str(s["doll"].get_class()) if s["doll"] is Object else "?"
            var name_txt: String = ""
            if s["doll"] is CharDoll:
                name_txt = "CharDoll"
            elif s["doll"].get_script() != null:
                name_txt = String(s["doll"].get_script().resource_path)
            print("SLOT ", i, " -> ", name_txt if name_txt != "" else kind)
            used += 1
    print("USED SLOTS: ", used, "/", stage._slots.size())
    print("PROBE_P2 DONE")
    get_tree().quit(0)
