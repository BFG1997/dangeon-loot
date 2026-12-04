## Диагностика: где на экране спрайт двери PropDoll (screen-rect спрайта).
extends Node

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
    await frames(12)
    for f in d._foes:
        f["stun_until"] = Time.get_ticks_msec() + 1000000
        f["aggro"] = false
        f["sees_now"] = false
    var door: Dictionary = {}
    for rec in d._doors:
        if not bool(rec["locked"]):
            door = rec
            break
    var pos: Vector2 = door["pos"]
    print("door world pos: ", pos)
    d._cam_anchor = pos
    d._camera.zoom = Vector2(4.5, 4.5)
    await frames(6)
    var prop: PropDoll = door.get("prop")
    print("prop: ", prop != null and is_instance_valid(prop))
    if prop != null and is_instance_valid(prop):
        var spr: Sprite2D = prop.sprite_node()
        print("sprite: ", spr != null and is_instance_valid(spr))
        if spr != null and is_instance_valid(spr):
            print("sprite pos: ", spr.global_position, " scale ", spr.scale,
                " region ", spr.region_rect, " visible ", spr.is_visible_in_tree())
            var gt = spr.get_global_transform()
            var tex: Texture2D = spr.texture
            print("tex size: ", tex.get_size() if tex != null else Vector2.INF)
            # прямоугольник спрайта в экранных координатах
            var half: Vector2 = (tex.get_size() if tex != null else Vector2(80, 80)) \
                    * Vector2(0.5, 0.5) if tex != null else Vector2(40, 40)
            var rect: Rect2 = Rect2(gt.get_origin() - half * 0.0, Vector2(1, 1))
            print("sprite origin screen: ", gt.get_origin())
    await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    img.save_png("/home/z/my-project/download/dbg_p1_door_zoom2.png")
    print("PROBE DONE")
    get_tree().quit(0)
